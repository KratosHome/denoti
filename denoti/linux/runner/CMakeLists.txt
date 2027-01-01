cmake_minimum_required(VERSION 3.13)
project(runner LANGUAGES CXX)

# Define the application target. To change its name, change BINARY_NAME in the
# top-level CMakeLists.txt, not the value here, or `flutter run` will no longer
# work.
#
# Any new source files that you add to the application should be added here.
add_executable(${BINARY_NAME}
  "app_usage.cc"
  "device_vault.cc"
  "main.cc"
  "my_application.cc"
  "support_screenshot.cc"
  "${FLUTTER_MANAGED_DIR}/generated_plugin_registrant.cc"
)

# Apply the standard set of build settings. This can be removed for applications
# that need different build settings.
apply_standard_settings(${BINARY_NAME})

# Add preprocessor definitions for the application ID.
add_definitions(-DAPPLICATION_ID="${APPLICATION_ID}")

# Add dependency libraries. Add any application-specific dependencies here.
target_link_libraries(${BINARY_NAME} PRIVATE flutter)
target_link_libraries(${BINARY_NAME} PRIVATE PkgConfig::GTK)
pkg_check_modules(LIBSECRET REQUIRED IMPORTED_TARGET libsecret-1)
target_link_libraries(${BINARY_NAME} PRIVATE PkgConfig::LIBSECRET)

# Wayland-only builds keep the manual timer and don't require X11 headers.
pkg_check_modules(X11_USAGE QUIET IMPORTED_TARGET gdk-x11-3.0 x11 xscrnsaver)
if(X11_USAGE_FOUND)
  target_compile_definitions(${BINARY_NAME} PRIVATE DENOTI_X11_USAGE=1)
  target_link_libraries(${BINARY_NAME} PRIVATE PkgConfig::X11_USAGE)
endif()

target_include_directories(${BINARY_NAME} PRIVATE "${CMAKE_SOURCE_DIR}")
