#ifndef RUNNER_APP_USAGE_H_
#define RUNNER_APP_USAGE_H_

#include <windows.h>

#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>

#include <map>
#include <string>
#include <vector>

class AppUsage {
 public:
  AppUsage(HWND window, flutter::BinaryMessenger* messenger);
  ~AppUsage();
  bool HandleMessage(UINT message, WPARAM id, LPARAM event);

 private:
  struct App {
    std::string name;
    std::vector<uint8_t> icon;
  };

  flutter::EncodableValue Sample();
  bool Notify(const flutter::EncodableMap& fields);
  void Dismiss();

  HWND window_;
  flutter::MethodChannel<> channel_;
  flutter::MethodChannel<> navigation_;
  std::map<std::string, App> apps_;
  UINT notification_ = 0;
  bool pending_ = false;
};

#endif  // RUNNER_APP_USAGE_H_
