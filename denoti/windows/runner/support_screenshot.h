#ifndef RUNNER_SUPPORT_SCREENSHOT_H_
#define RUNNER_SUPPORT_SCREENSHOT_H_

#include <windows.h>
#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>

#include <memory>

class SupportScreenshot {
 public:
  SupportScreenshot(HWND window, flutter::BinaryMessenger* messenger);
  ~SupportScreenshot();
  bool HandleMessage(UINT message);

 private:
  struct Job;
  flutter::MethodChannel<> channel_;
  std::unique_ptr<flutter::MethodResult<>> pending_;
  std::shared_ptr<Job> job_;
};

#endif  // RUNNER_SUPPORT_SCREENSHOT_H_
