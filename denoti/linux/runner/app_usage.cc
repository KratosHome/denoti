#include "app_usage.h"

#include <cstring>
#include <set>

#ifdef DENOTI_X11_USAGE
#include <gdk/gdkx.h>
#include <X11/Xatom.h>
#include <X11/extensions/scrnsaver.h>
#endif

namespace {
const char* status() {
  // An XWayland connection only sees a subset of the desktop.
  const char* wayland = g_getenv("WAYLAND_DISPLAY");
  if (g_strcmp0(g_getenv("XDG_SESSION_TYPE"), "wayland") == 0 ||
      (wayland && *wayland)) {
    return "wayland";
  }
#ifdef DENOTI_X11_USAGE
  GdkDisplay* display = gdk_display_get_default();
  if (GDK_IS_X11_DISPLAY(display)) {
    int event, error;
    if (XScreenSaverQueryExtension(gdk_x11_display_get_xdisplay(display),
                                   &event, &error) &&
        gdk_x11_screen_supports_net_wm_hint(
            gdk_display_get_default_screen(display),
            gdk_atom_intern_static_string("_NET_ACTIVE_WINDOW"))) {
      return "available";
    }
  } else if (display) {
    return "wayland";
  }
#endif
  return "unavailable";
}

#ifdef DENOTI_X11_USAGE
// WM_CLASS contains two strings. Use the application class only, never
// the instance name (which may refer to a document) or the window title.
bool valid_class(const char* name) {
  if (!name || !g_ascii_isalnum(*name) || std::strlen(name) > 128) return false;
  for (const char* c = name; *c; ++c) {
    if (!g_ascii_isalnum(*c) && !std::strchr("._-+ ", *c)) return false;
  }
  return true;
}

FlValue* foreground(GdkDisplay* display) {
  Display* x = gdk_x11_display_get_xdisplay(display);
  Window root = DefaultRootWindow(x);
  XScreenSaverInfo screen{};
  if (!XScreenSaverQueryInfo(x, root, &screen) ||
      screen.state == ScreenSaverOn || screen.idle >= 300000) {
    return nullptr;
  }

  Atom active = gdk_x11_get_xatom_by_name_for_display(display, "_NET_ACTIVE_WINDOW");
  Atom type;
  int format;
  unsigned long count, remaining;
  unsigned char* data = nullptr;
  Window window = None;
  if (XGetWindowProperty(x, root, active, 0, 1, False, XA_WINDOW, &type,
                         &format, &count, &remaining, &data) == Success &&
      type == XA_WINDOW && format == 32 && count == 1 && data) {
    window = *reinterpret_cast<Window*>(data);
  }
  if (data) XFree(data);
  if (window == None || window == root) return nullptr;

  data = nullptr;
  FlValue* result = nullptr;
  if (XGetWindowProperty(x, window, XA_WM_CLASS, 0, 128, False, XA_STRING,
                         &type, &format, &count, &remaining, &data) == Success &&
      type == XA_STRING && format == 8 && !remaining && data) {
    const char* bytes = reinterpret_cast<const char*>(data);
    const char* separator = static_cast<const char*>(std::memchr(bytes, 0, count));
    // XGetWindowProperty guarantees a trailing zero byte.
    if (separator && valid_class(separator + 1)) {
      g_autofree gchar* id = g_ascii_strdown(separator + 1, -1);
      result = fl_value_new_map();
      fl_value_set_string_take(result, "id", fl_value_new_string(id));
      fl_value_set_string_take(result, "name", fl_value_new_string(separator + 1));
      fl_value_set_string_take(result, "idleMs", fl_value_new_int(screen.idle));
    }
  }
  if (data) XFree(data);
  return result;
}

FlValue* sample(GtkWindow* window) {
  if (!window || !g_str_equal(status(), "available")) return nullptr;
  GtkApplication* app = gtk_window_get_application(window);
  if (!app) return nullptr;
  gboolean locked = FALSE;
  if (gtk_check_version(3, 24, 0) == nullptr) {
    g_object_get(app, "screensaver-active", &locked, nullptr);
  }
  if (locked) return nullptr;

  GdkDisplay* display = gtk_widget_get_display(GTK_WIDGET(window));
  // A window can close between the active-window and class queries.
  gdk_x11_display_error_trap_push(display);
  FlValue* result = foreground(display);
  if (gdk_x11_display_error_trap_pop(display) != 0) {
    if (result) fl_value_unref(result);
    return nullptr;
  }
  return result;
}

FlValue* icon(FlValue* args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_STRING) return nullptr;
  const gchar* id = fl_value_get_string(args);
  if (!valid_class(id)) return nullptr;
  g_autoptr(GdkPixbuf) image = gtk_icon_theme_load_icon(
      gtk_icon_theme_get_default(), id, 96, GTK_ICON_LOOKUP_FORCE_SIZE, nullptr);
  if (!image) return nullptr;
  g_autofree gchar* bytes = nullptr;
  gsize size = 0;
  if (!gdk_pixbuf_save_to_buffer(image, &bytes, &size, "png", nullptr, nullptr)) {
    return nullptr;
  }
  return fl_value_new_uint8_list(reinterpret_cast<const uint8_t*>(bytes), size);
}
#endif

constexpr char kNotifications[] = "org.freedesktop.Notifications";
constexpr char kPath[] = "/org/freedesktop/Notifications";

struct Usage {
  GtkWindow* window;
  FlMethodChannel* navigation;
  GDBusConnection* bus = nullptr;
  guint subscription = 0;
  guint generation = 0;
  std::set<guint32> alerts;
  bool pending = false;

  void close(guint32 id) {
    g_dbus_connection_call(bus, kNotifications, kPath, kNotifications,
                           "CloseNotification", g_variant_new("(u)", id),
                           nullptr, G_DBUS_CALL_FLAGS_NO_AUTO_START, 1500,
                           nullptr, nullptr, nullptr);
  }

  void clear() {
    ++generation;
    pending = false;
    if (subscription) {
      g_dbus_connection_signal_unsubscribe(bus, subscription);
      subscription = 0;
    }
    for (guint32 id : alerts) close(id);
    alerts.clear();
  }

  ~Usage() {
    clear();
    if (window) g_object_remove_weak_pointer(G_OBJECT(window),
                                             reinterpret_cast<gpointer*>(&window));
    fl_method_channel_set_method_call_handler(navigation, nullptr, nullptr, nullptr);
    g_object_unref(navigation);
    g_clear_object(&bus);
  }
};

void notification_signal(GDBusConnection*, const gchar*, const gchar*,
                         const gchar*, const gchar* signal, GVariant* params,
                         gpointer data) {
  auto* usage = static_cast<Usage*>(data);
  guint32 id;
  if (g_str_equal(signal, "NotificationClosed") &&
      g_variant_is_of_type(params, G_VARIANT_TYPE("(uu)"))) {
    g_variant_get_child(params, 0, "u", &id);
    usage->alerts.erase(id);
  } else if (g_str_equal(signal, "ActionInvoked") &&
             g_variant_is_of_type(params, G_VARIANT_TYPE("(us)"))) {
    const gchar* action;
    g_variant_get(params, "(u&s)", &id, &action);
    if (!usage->window || !g_str_equal(action, "default") ||
        !usage->alerts.erase(id)) return;
    usage->pending = true;
    gtk_window_present(usage->window);
    fl_method_channel_invoke_method(usage->navigation, "pending", nullptr,
                                    nullptr, nullptr, nullptr);
  }
}

struct Request {
  FlMethodCall* call;
  Usage* usage;
  guint generation;
};

void notification_done(GObject* source, GAsyncResult* result, gpointer data) {
  auto* request = static_cast<Request*>(data);
  g_autoptr(GVariant) response = g_dbus_connection_call_finish(
      G_DBUS_CONNECTION(source), result, nullptr);
  auto* usage = request->usage;
  bool ok = response && usage->window && request->generation == usage->generation;
  if (response && g_variant_is_of_type(response, G_VARIANT_TYPE("(u)"))) {
    guint32 id;
    g_variant_get(response, "(u)", &id);
    if (ok) usage->alerts.insert(id);
    else usage->close(id);
  }
  g_autoptr(FlValue) value = fl_value_new_bool(ok);
  fl_method_call_respond_success(request->call, value, nullptr);
  g_object_unref(request->call);
  delete request;
}

GVariant* notification_args(FlValue* args) {
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) return nullptr;
  FlValue* title = fl_value_lookup_string(args, "title");
  FlValue* body = fl_value_lookup_string(args, "body");
  if (!title || !body || fl_value_get_type(title) != FL_VALUE_TYPE_STRING ||
      fl_value_get_type(body) != FL_VALUE_TYPE_STRING) return nullptr;
  g_autofree gchar* text = g_markup_escape_text(fl_value_get_string(body), -1);
  const gchar* actions[] = {"default", "Denoti", nullptr};
  return g_variant_new("(susss^asa{sv}i)", "Denoti", 0u, APPLICATION_ID,
                       fl_value_get_string(title), text, actions, nullptr, -1);
}

bool start_notification_request(Usage* usage, FlMethodCall* call, bool notify) {
  if (!usage->bus) return false;
  GVariant* args = notify ? notification_args(fl_method_call_get_args(call)) : nullptr;
  if (notify && !args) return false;
  if (notify && !usage->subscription) {
    usage->subscription = g_dbus_connection_signal_subscribe(
        usage->bus, kNotifications, kNotifications, nullptr, kPath, nullptr,
        G_DBUS_SIGNAL_FLAGS_NONE, notification_signal, usage, nullptr);
  }
  // The retained method call also owns the channel and its Usage data.
  auto* request = new Request{FL_METHOD_CALL(g_object_ref(call)), usage,
                              usage->generation};
  g_dbus_connection_call(usage->bus, kNotifications, kPath, kNotifications,
                         notify ? "Notify" : "GetCapabilities", args,
                         notify ? G_VARIANT_TYPE("(u)") : G_VARIANT_TYPE("(as)"),
                         G_DBUS_CALL_FLAGS_NONE, 1500, nullptr,
                         notification_done, request);
  return true;
}

void handle_usage(FlMethodChannel*, FlMethodCall* call, gpointer data) {
  auto* usage = static_cast<Usage*>(data);
  const gchar* method = fl_method_call_get_name(call);
  g_autoptr(FlValue) value = nullptr;
  if (g_str_equal(method, "desktopUsageStatus")) {
    value = fl_value_new_string(status());
  } else if (g_str_equal(method, "desktopUsageSample")) {
#ifdef DENOTI_X11_USAGE
    value = sample(usage->window);
#endif
  } else if (g_str_equal(method, "desktopAppIcon")) {
#ifdef DENOTI_X11_USAGE
    value = icon(fl_method_call_get_args(call));
#endif
  } else if (g_str_equal(method, "desktopClear")) {
    usage->clear();
    value = fl_value_new_bool(true);
  } else if (g_str_equal(method, "desktopNotify") ||
             g_str_equal(method, "desktopAlertsAvailable")) {
    const bool notify = g_str_equal(method, "desktopNotify");
    if (start_notification_request(usage, call, notify)) return;
    value = fl_value_new_bool(false);
  } else {
    fl_method_call_respond_not_implemented(call, nullptr);
    return;
  }
  fl_method_call_respond_success(call, value, nullptr);
}

void take_pending(FlMethodChannel*, FlMethodCall* call, gpointer data) {
  if (!g_str_equal(fl_method_call_get_name(call), "takePending")) {
    fl_method_call_respond_not_implemented(call, nullptr);
    return;
  }
  auto* usage = static_cast<Usage*>(data);
  g_autoptr(FlValue) value = usage->pending ? fl_value_new_string("apps") : nullptr;
  usage->pending = false;
  fl_method_call_respond_success(call, value, nullptr);
}
}  // namespace

void register_app_usage(FlBinaryMessenger* messenger, GtkWindow* window) {
  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  g_autoptr(FlMethodChannel) channel = fl_method_channel_new(
      messenger, "app.denoti.journal/app-time", FL_METHOD_CODEC(codec));
  auto* usage = new Usage{};
  usage->window = window;
  g_object_add_weak_pointer(G_OBJECT(window), reinterpret_cast<gpointer*>(&usage->window));
  usage->navigation = fl_method_channel_new(
      messenger, "app.denoti.journal/navigation", FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(usage->navigation, take_pending, usage, nullptr);
  auto* app = G_APPLICATION(gtk_window_get_application(window));
  if (auto* bus = g_application_get_dbus_connection(app)) {
    usage->bus = G_DBUS_CONNECTION(g_object_ref(bus));
  }
  g_object_set_data_full(G_OBJECT(channel), "usage", usage,
                         [](gpointer data) { delete static_cast<Usage*>(data); });
  fl_method_channel_set_method_call_handler(channel, handle_usage, usage, nullptr);
}
