#include "device_vault.h"

#include <libsecret/secret.h>
#include <cstring>

namespace {
constexpr gsize kMaxBytes = 64 * 1024;
const SecretSchema kSchema = {
    "app.denoti.journal.DeviceVault",
    SECRET_SCHEMA_NONE,
    {{"slot", SECRET_SCHEMA_ATTRIBUTE_STRING}},
};

// Only accessed from the main context. Never race a key rotation and logout.
bool busy = false;

enum class Action { Read, Write, Clear };

void fail(GTask* task) {
  g_task_return_new_error(task, G_IO_ERROR, G_IO_ERROR_FAILED,
                          "Device vault unavailable");
}

// Secret Service may need to prompt for an unlock, so run outside GTK's loop.
template <Action action>
void perform(GTask* task, gpointer, gpointer data, GCancellable* cancel) {
  g_autoptr(GError) error = nullptr;
  g_autoptr(GHashTable) attributes =
      secret_attributes_build(&kSchema, "slot", "device-v1", nullptr);
  auto flags = static_cast<SecretSearchFlags>(
      SECRET_SEARCH_ALL | SECRET_SEARCH_UNLOCK |
      (action == Action::Read ? SECRET_SEARCH_LOAD_SECRETS : 0));
  g_autolist(SecretItem) items = secret_service_search_sync(
      nullptr, &kSchema, attributes, flags, cancel, &error);
  if (error) return fail(task);

  // A locked or ambiguous record must not be treated as an empty vault.
  if (items && (items->next || secret_item_get_locked(SECRET_ITEM(items->data)))) {
    return fail(task);
  }
  auto* item = items ? SECRET_ITEM(items->data) : nullptr;
  if (action == Action::Read && item) {
    SecretValue* value = secret_item_get_secret(item);
    if (!value) return fail(task);
    return g_task_return_pointer(task, value, secret_value_unref);
  }
  if (action == Action::Write) {
    auto* value = static_cast<SecretValue*>(data);
    const bool stored = item
        ? secret_item_set_secret_sync(item, value, cancel, &error)
        : secret_service_store_sync(nullptr, &kSchema, attributes,
                                    SECRET_COLLECTION_DEFAULT, "Denoti device",
                                    value, cancel, &error);
    if (!stored) return fail(task);
  }
  if (action == Action::Clear && item &&
      !secret_item_delete_sync(item, cancel, &error)) {
    return fail(task);
  }
  g_task_return_pointer(task, nullptr, nullptr);
}

void complete(GObject* source, GAsyncResult* result, gpointer) {
  busy = false;
  FlMethodCall* call = FL_METHOD_CALL(source);
  g_autoptr(GError) error = nullptr;
  g_autoptr(SecretValue) value = static_cast<SecretValue*>(
      g_task_propagate_pointer(G_TASK(result), &error));
  g_autoptr(FlValue) output = nullptr;
  if (value) {
    gsize length = 0;
    const gchar* text = secret_value_get(value, &length);
    if (length && length <= kMaxBytes && g_utf8_validate(text, length, nullptr)) {
      output = fl_value_new_string_sized(text, length);
    }
  }
  if (error || (value && !output)) {
    fl_method_call_respond_error(call, "unavailable", nullptr, nullptr, nullptr);
  } else {
    fl_method_call_respond_success(call, output, nullptr);
  }
}

void handle_vault(FlMethodChannel*, FlMethodCall* call, gpointer) {
  const gchar* method = fl_method_call_get_name(call);
  if (busy) {
    fl_method_call_respond_error(call, "unavailable", nullptr, nullptr, nullptr);
    return;
  }
  GTaskThreadFunc worker = nullptr;
  g_autoptr(GTask) task = g_task_new(call, nullptr, complete, nullptr);
  if (g_str_equal(method, "read")) {
    worker = perform<Action::Read>;
  } else if (g_str_equal(method, "clear")) {
    worker = perform<Action::Clear>;
  } else if (g_str_equal(method, "write")) {
    FlValue* args = fl_method_call_get_args(call);
    const gchar* text = fl_value_get_type(args) == FL_VALUE_TYPE_STRING
                            ? fl_value_get_string(args)
                            : nullptr;
    if (!text || !*text || std::strlen(text) > kMaxBytes ||
        !g_utf8_validate(text, -1, nullptr)) {
      fl_method_call_respond_error(call, "invalid", nullptr, nullptr, nullptr);
      return;
    }
    g_task_set_task_data(task, secret_value_new(text, -1, "text/plain"),
                         secret_value_unref);
    worker = perform<Action::Write>;
  } else {
    fl_method_call_respond_not_implemented(call, nullptr);
    return;
  }
  busy = true;
  g_task_run_in_thread(task, worker);
}
}  // namespace

void register_device_vault(FlBinaryMessenger* messenger) {
  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  g_autoptr(FlMethodChannel) channel = fl_method_channel_new(
      messenger, "app.denoti.journal/device_vault", FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(channel, handle_vault, nullptr,
                                            nullptr);
}
