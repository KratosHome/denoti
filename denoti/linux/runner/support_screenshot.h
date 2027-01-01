#ifndef RUNNER_SUPPORT_SCREENSHOT_H_
#define RUNNER_SUPPORT_SCREENSHOT_H_

#include <flutter_linux/flutter_linux.h>
#include <gtk/gtk.h>

void register_support_screenshot(FlBinaryMessenger* messenger, GtkWindow* window);

#endif  // RUNNER_SUPPORT_SCREENSHOT_H_
