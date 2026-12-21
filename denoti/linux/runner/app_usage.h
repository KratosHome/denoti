#ifndef RUNNER_APP_USAGE_H_
#define RUNNER_APP_USAGE_H_

#include <flutter_linux/flutter_linux.h>
#include <gtk/gtk.h>

void register_app_usage(FlBinaryMessenger* messenger, GtkWindow* window);

#endif  // RUNNER_APP_USAGE_H_
