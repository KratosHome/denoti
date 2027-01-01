#include "support_screenshot.h"

#include <algorithm>
#include <cmath>

namespace {
bool busy = false;

void size_prepared(GdkPixbufLoader* loader, gint w, gint h, gpointer data) {
  const int longest = std::max(w, h);
  if (std::min(w, h) < 1 || longest > 20LL * std::min(w, h) ||
      longest > 32768 || 1LL * w * h > 64000000) {
    *static_cast<bool*>(data) = true;
    gdk_pixbuf_loader_set_size(loader, 1, 1);
  } else if (longest > 2560) {
    gdk_pixbuf_loader_set_size(loader, std::lround(2560.0 * w / longest),
                               std::lround(2560.0 * h / longest));
  }
}

GBytes* prepare(GFile* file, bool& too_large) {
  if (g_file_query_file_type(file, G_FILE_QUERY_INFO_NONE, nullptr) !=
      G_FILE_TYPE_REGULAR) return nullptr;
  g_autoptr(GFileInputStream) stream = g_file_read(file, nullptr, nullptr);
  if (!stream) return nullptr;
  guchar buffer[65536];
  gsize count = 0;
  auto* input = G_INPUT_STREAM(stream);
  if (!g_input_stream_read_all(input, buffer, sizeof(buffer), &count, nullptr,
                               nullptr) || count < 8) return nullptr;
  const char* format = buffer[0] == 0xff && buffer[1] == 0xd8 ? "jpeg" : "png";
  g_autoptr(GdkPixbufLoader) loader =
      gdk_pixbuf_loader_new_with_type(format, nullptr);
  if (!loader) return nullptr;
  g_signal_connect(loader, "size-prepared", G_CALLBACK(size_prepared), &too_large);
  gsize total = 0;
  bool valid = true;
  while (valid && count) {
    total += count;
    if (total > 32 * 1024 * 1024) {
      too_large = true;
      break;
    }
    valid = gdk_pixbuf_loader_write(loader, buffer, count, nullptr) && !too_large &&
            g_input_stream_read_all(input, buffer, sizeof(buffer), &count,
                                    nullptr, nullptr);
  }
  if (!gdk_pixbuf_loader_close(loader, nullptr) || !valid || too_large) return nullptr;
  auto* pixels = gdk_pixbuf_loader_get_pixbuf(loader);
  if (!pixels) return nullptr;
  g_autoptr(GdkPixbuf) image = gdk_pixbuf_apply_embedded_orientation(pixels);
  if (!image) return nullptr;
  const int w = gdk_pixbuf_get_width(image), h = gdk_pixbuf_get_height(image);
  if (std::max(w, h) > 2560 || std::max(w, h) > 20 * std::min(w, h)) return nullptr;

  // Flatten transparency and copy only pixels, never the input metadata.
  g_autoptr(GdkPixbuf) rgb = gdk_pixbuf_new(GDK_COLORSPACE_RGB, FALSE, 8, w, h);
  if (!rgb) return nullptr;
  gdk_pixbuf_fill(rgb, 0xffffffff);
  gdk_pixbuf_composite(image, rgb, 0, 0, w, h, 0, 0, 1, 1, GDK_INTERP_NEAREST, 255);
  for (auto quality : {"90", "78", "62"}) {
    gchar* bytes = nullptr;
    gsize length = 0;
    if (!gdk_pixbuf_save_to_buffer(rgb, &bytes, &length, "jpeg", nullptr,
                                   "quality", quality, nullptr)) return nullptr;
    if (length <= 2 * 1024 * 1024) return g_bytes_new_take(bytes, length);
    g_free(bytes);
  }
  too_large = true;
  return nullptr;
}

void encode(GTask* task, gpointer, gpointer data, GCancellable*) {
  bool too_large = false;
  GBytes* bytes = prepare(G_FILE(data), too_large);
  if (bytes) {
    g_task_return_pointer(task, bytes, [](gpointer p) {
      g_bytes_unref(static_cast<GBytes*>(p));
    });
  } else {
    g_task_return_new_error(task, G_IO_ERROR, G_IO_ERROR_FAILED, "%s",
                            too_large ? "tooLarge" : "invalid");
  }
}

void complete(GObject* source, GAsyncResult* result, gpointer) {
  busy = false;
  auto* call = FL_METHOD_CALL(source);
  g_autoptr(GError) error = nullptr;
  g_autoptr(GBytes) bytes =
      static_cast<GBytes*>(g_task_propagate_pointer(G_TASK(result), &error));
  if (!bytes) {
    fl_method_call_respond_error(call, error->message, nullptr, nullptr, nullptr);
    return;
  }
  g_autoptr(FlValue) value = fl_value_new_uint8_list_from_bytes(bytes);
  fl_method_call_respond_success(call, value, nullptr);
}

void selected(GtkNativeDialog* dialog, gint response, gpointer data) {
  g_autoptr(FlMethodCall) call = FL_METHOD_CALL(data);
  GFile* file = response == GTK_RESPONSE_ACCEPT
                    ? gtk_file_chooser_get_file(GTK_FILE_CHOOSER(dialog))
                    : nullptr;
  g_object_unref(dialog);
  if (!file) {
    busy = false;
    fl_method_call_respond_success(call, nullptr, nullptr);
    return;
  }
  g_autoptr(GTask) task = g_task_new(call, nullptr, complete, nullptr);
  g_task_set_task_data(task, file, g_object_unref);
  g_task_run_in_thread(task, encode);
}

void pick(FlMethodChannel*, FlMethodCall* call, gpointer data) {
  if (!g_str_equal(fl_method_call_get_name(call), "pick")) {
    fl_method_call_respond_not_implemented(call, nullptr);
    return;
  }
  if (busy) {
    fl_method_call_respond_error(call, "busy", nullptr, nullptr, nullptr);
    return;
  }
  busy = true;
  auto* dialog = gtk_file_chooser_native_new(
      nullptr, GTK_WINDOW(data), GTK_FILE_CHOOSER_ACTION_OPEN, nullptr, nullptr);
  auto* filter = gtk_file_filter_new();
  gtk_file_filter_set_name(filter, "PNG, JPEG");
  gtk_file_filter_add_mime_type(filter, "image/png");
  gtk_file_filter_add_mime_type(filter, "image/jpeg");
  gtk_file_chooser_add_filter(GTK_FILE_CHOOSER(dialog), filter);
  gtk_native_dialog_set_modal(GTK_NATIVE_DIALOG(dialog), TRUE);
  g_signal_connect(dialog, "response", G_CALLBACK(selected), g_object_ref(call));
  gtk_native_dialog_show(GTK_NATIVE_DIALOG(dialog));
}
}  // namespace

void register_support_screenshot(FlBinaryMessenger* messenger, GtkWindow* window) {
  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  g_autoptr(FlMethodChannel) channel = fl_method_channel_new(
      messenger, "app.denoti.journal/support_screenshot", FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(channel, pick, window, nullptr);
}
