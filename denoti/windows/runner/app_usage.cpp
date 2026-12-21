#include "app_usage.h"

#include <shellapi.h>
#include <wincodec.h>
#include <wrl/client.h>
#include <wtsapi32.h>

#include <flutter/standard_method_codec.h>

#include "resource.h"
#include "utils.h"

namespace {
using Value = flutter::EncodableValue;
using Map = flutter::EncodableMap;
using Microsoft::WRL::ComPtr;
constexpr UINT kAlertMessage = WM_APP + 2611;

// The input desktop changes on lock and on the secure desktop. A disconnected
// Remote Desktop session can still have an input desktop of its own.
bool InteractiveSession() {
  HDESK desktop = OpenInputDesktop(0, FALSE, DESKTOP_READOBJECTS);
  if (!desktop) return false;
  wchar_t name[64]{};
  DWORD bytes = 0;
  const bool interactive =
      GetUserObjectInformationW(desktop, UOI_NAME, name, sizeof(name), &bytes) &&
      _wcsicmp(name, L"Default") == 0;
  CloseDesktop(desktop);
  if (!interactive) return false;
  LPWSTR state = nullptr;
  if (!WTSQuerySessionInformationW(WTS_CURRENT_SERVER_HANDLE, WTS_CURRENT_SESSION,
                                   WTSConnectState, &state, &bytes)) {
    DWORD session = 0;
    return ProcessIdToSessionId(GetCurrentProcessId(), &session) &&
           session == WTSGetActiveConsoleSessionId();
  }
  const bool active = bytes >= sizeof(WTS_CONNECTSTATE_CLASS) &&
      *reinterpret_cast<WTS_CONNECTSTATE_CLASS*>(state) == WTSActive;
  WTSFreeMemory(state);
  return active;
}

BOOL CALLBACK FindCoreWindow(HWND child, LPARAM data) {
  wchar_t type[64]{};
  GetClassNameW(child, type, _countof(type));
  if (wcscmp(type, L"Windows.UI.Core.CoreWindow") != 0) return TRUE;
  *reinterpret_cast<HWND*>(data) = child;
  return FALSE;
}

std::wstring ForegroundImage() {
  HWND window = GetForegroundWindow();
  if (!window || !IsWindowVisible(window) || window == GetShellWindow() ||
      window == GetDesktopWindow()) return {};
  wchar_t type[64]{};
  GetClassNameW(window, type, _countof(type));
  for (const auto* ignore : {L"Progman", L"WorkerW", L"Shell_TrayWnd",
                             L"Shell_SecondaryTrayWnd", L"#32768"}) {
    if (wcscmp(type, ignore) == 0) return {};
  }
  // Older packaged apps share ApplicationFrameHost. Attribute the actual
  // child process or skip the frame instead of merging unrelated apps.
  if (wcscmp(type, L"ApplicationFrameWindow") == 0) {
    HWND child = nullptr;
    EnumChildWindows(window, FindCoreWindow, reinterpret_cast<LPARAM>(&child));
    if (!child) return {};
    window = child;
  }
  DWORD pid = 0;
  GetWindowThreadProcessId(window, &pid);
  if (!pid) return {};
  HANDLE process = OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, FALSE, pid);
  if (!process) return {};
  std::wstring path(32768, L'\0');
  DWORD size = static_cast<DWORD>(path.size());
  const BOOL ok = QueryFullProcessImageNameW(process, 0, path.data(), &size);
  CloseHandle(process);
  if (!ok) return {};
  path.resize(size);
  return path;
}

std::string Description(const std::wstring& path) {
  DWORD ignored = 0;
  const DWORD size = GetFileVersionInfoSizeW(path.c_str(), &ignored);
  if (!size || size > 1024 * 1024) return {};
  std::vector<BYTE> info(size);
  if (!GetFileVersionInfoW(path.c_str(), 0, size, info.data())) return {};
  void* value = nullptr;
  UINT length = 0;
  if (!VerQueryValueW(info.data(), L"\\VarFileInfo\\Translation", &value,
                      &length) || length < 2 * sizeof(WORD)) return {};
  const auto* language = static_cast<WORD*>(value);
  wchar_t key[64]{};
  swprintf_s(key, L"\\StringFileInfo\\%04x%04x\\FileDescription",
             static_cast<unsigned>(language[0]),
             static_cast<unsigned>(language[1]));
  if (!VerQueryValueW(info.data(), key, &value, &length) || length < 2 ||
      length > 128) return {};
  const std::wstring description(static_cast<wchar_t*>(value), length);
  if (description.find_first_of(L"\\/\r\n") != std::wstring::npos) return {};
  return Utf8FromUtf16(description.c_str());
}

std::vector<uint8_t> IconPng(const std::wstring& path) {
  ComPtr<IWICImagingFactory> factory;
  if (FAILED(CoCreateInstance(CLSID_WICImagingFactory, nullptr,
                              CLSCTX_INPROC_SERVER,
                              IID_PPV_ARGS(factory.GetAddressOf())))) return {};
  HICON icon = nullptr;
  if (ExtractIconExW(path.c_str(), 0, &icon, nullptr, 1) != 1 || !icon) return {};
  ComPtr<IWICBitmap> bitmap;
  HRESULT status = factory->CreateBitmapFromHICON(icon, &bitmap);
  DestroyIcon(icon);
  if (FAILED(status)) return {};
  ComPtr<IStream> stream;
  ComPtr<IWICBitmapEncoder> encoder;
  ComPtr<IWICBitmapFrameEncode> frame;
  if (FAILED(CreateStreamOnHGlobal(nullptr, TRUE, &stream)) ||
      FAILED(factory->CreateEncoder(GUID_ContainerFormatPng, nullptr, &encoder)) ||
      FAILED(encoder->Initialize(stream.Get(), WICBitmapEncoderNoCache)) ||
      FAILED(encoder->CreateNewFrame(&frame, nullptr)) ||
      FAILED(frame->Initialize(nullptr)) ||
      FAILED(frame->WriteSource(bitmap.Get(), nullptr)) ||
      FAILED(frame->Commit()) || FAILED(encoder->Commit())) return {};
  STATSTG stat{};
  if (FAILED(stream->Stat(&stat, STATFLAG_NONAME)) ||
      stat.cbSize.QuadPart > 256 * 1024 ||
      FAILED(stream->Seek({}, STREAM_SEEK_SET, nullptr))) return {};
  std::vector<uint8_t> png(stat.cbSize.LowPart);
  ULONG count = 0;
  if (FAILED(stream->Read(png.data(), stat.cbSize.LowPart, &count)) ||
      count != png.size()) return {};
  return png;
}

template <size_t N>
bool AlertText(const Map& fields, const char* key, wchar_t (&out)[N]) {
  auto field = fields.find(Value(key));
  if (field == fields.end()) return false;
  const auto* text = std::get_if<std::string>(&field->second);
  if (!text || text->empty() || text->size() > 4096) return false;
  std::wstring wide(text->size(), L'\0');
  int n = MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, text->data(),
                              static_cast<int>(text->size()), wide.data(),
                              static_cast<int>(wide.size()));
  if (!n) return false;
  wcsncpy_s(out, wide.c_str(), _TRUNCATE);
  if (IS_HIGH_SURROGATE(out[N - 2])) out[N - 2] = 0;
  return out[0] != 0;
}
}  // namespace

AppUsage::AppUsage(HWND window, flutter::BinaryMessenger* messenger)
    : window_(window),
      channel_(messenger, "app.denoti.journal/app-time",
               &flutter::StandardMethodCodec::GetInstance()),
      navigation_(messenger, "app.denoti.journal/navigation",
                  &flutter::StandardMethodCodec::GetInstance()) {
  channel_.SetMethodCallHandler([this](const auto& call, auto result) {
    const auto& method = call.method_name();
    if (method == "desktopUsageStatus") return result->Success(Value("available"));
    if (method == "desktopUsageSample") return result->Success(Sample());
    if (method == "desktopAppIcon") {
      const auto* id = std::get_if<std::string>(call.arguments());
      auto app = id ? apps_.find(*id) : apps_.end();
      if (app == apps_.end() || app->second.icon.empty()) return result->Success();
      return result->Success(Value(app->second.icon));
    }
    if (method == "desktopAlertsAvailable") {
      return result->Success(Value(FindWindowW(L"Shell_TrayWnd", nullptr) != nullptr));
    }
    if (method == "desktopNotify") {
      const auto* fields = std::get_if<Map>(call.arguments());
      return result->Success(Value(fields && Notify(*fields)));
    }
    if (method == "desktopClear") {
      Dismiss();
      apps_.clear();
      pending_ = false;
      return result->Success(Value(true));
    }
    result->NotImplemented();
  });
  navigation_.SetMethodCallHandler([this](const auto& call, auto result) {
    if (call.method_name() != "takePending") return result->NotImplemented();
    result->Success(pending_ ? Value("apps") : Value());
    pending_ = false;
  });
}

AppUsage::~AppUsage() {
  channel_.SetMethodCallHandler(nullptr);
  navigation_.SetMethodCallHandler(nullptr);
  Dismiss();
}

Value AppUsage::Sample() {
  LASTINPUTINFO input{sizeof(LASTINPUTINFO), 0};
  if (!GetLastInputInfo(&input)) return Value();
  const DWORD idle = static_cast<DWORD>(GetTickCount64()) - input.dwTime;
  if (idle >= 300000 || !InteractiveSession()) return Value();
  const std::wstring path = ForegroundImage();
  if (path.empty()) return Value();
  auto file = path.substr(path.find_last_of(L"\\/") + 1);
  const auto fallback = Utf8FromUtf16(file.substr(0, file.find_last_of(L'.')).c_str());
  CharLowerBuffW(file.data(), static_cast<DWORD>(file.size()));
  const auto id = Utf8FromUtf16(file.c_str());
  if (id.empty() || id == "lockapp.exe" || id == "logonui.exe" ||
      id == "applicationframehost.exe" || id == "shellexperiencehost.exe" ||
      id == "startmenuexperiencehost.exe" || id == "searchhost.exe") {
    return Value();
  }
  // Only cache names and PNG bytes of observed apps. No image paths, window
  // captions or document names cross the channel.
  auto found = apps_.find(id);
  if (found == apps_.end()) {
    if (apps_.size() >= 256) apps_.erase(apps_.begin());
    App app;
    if (path.size() >= 3 && path[1] == L':' && path[2] == L'\\' &&
        GetDriveTypeW(path.substr(0, 3).c_str()) == DRIVE_FIXED) {
      app.name = Description(path);
      app.icon = IconPng(path);
    }
    if (app.name.empty()) app.name = fallback.empty() ? id : fallback;
    found = apps_.emplace(id, std::move(app)).first;
  }
  return Value(Map{{Value("id"), Value(id)},
                   {Value("name"), Value(found->second.name)},
                   {Value("idleMs"), Value(static_cast<int32_t>(idle))}});
}

bool AppUsage::Notify(const Map& fields) {
  NOTIFYICONDATAW data{};
  data.cbSize = sizeof(data);
  data.hWnd = window_;
  data.uID = 1;
  data.uFlags = NIF_ICON | NIF_INFO | NIF_MESSAGE | NIF_TIP;
  data.uCallbackMessage = kAlertMessage;
  data.hIcon = LoadIconW(GetModuleHandleW(nullptr), MAKEINTRESOURCEW(IDI_APP_ICON));
  data.dwInfoFlags = NIIF_INFO | NIIF_RESPECT_QUIET_TIME;
  wcscpy_s(data.szTip, L"Denoti");
  if (!AlertText(fields, "title", data.szInfoTitle) ||
      !AlertText(fields, "body", data.szInfo)) return false;
  if (notification_ && Shell_NotifyIconW(NIM_MODIFY, &data)) return true;
  notification_ = Shell_NotifyIconW(NIM_ADD, &data) ? data.uID : 0;
  return notification_ != 0;
}

void AppUsage::Dismiss() {
  if (!notification_) return;
  NOTIFYICONDATAW data{};
  data.cbSize = sizeof(data);
  data.hWnd = window_;
  data.uID = notification_;
  notification_ = 0;
  Shell_NotifyIconW(NIM_DELETE, &data);
}

bool AppUsage::HandleMessage(UINT message, WPARAM id, LPARAM event) {
  if (message != kAlertMessage || !notification_ || id != notification_) return false;
  if (event == NIN_BALLOONUSERCLICK || event == WM_LBUTTONUP) {
    Dismiss();
    pending_ = true;
    if (IsIconic(window_)) ShowWindow(window_, SW_RESTORE);
    SetForegroundWindow(window_);
    navigation_.InvokeMethod("pending", nullptr);
  } else if (event == NIN_BALLOONHIDE || event == NIN_BALLOONTIMEOUT) {
    Dismiss();
  }
  return true;
}
