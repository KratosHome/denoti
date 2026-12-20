#include "device_vault.h"

#include <windows.h>
#include <wincrypt.h>
#include <dpapi.h>
#include <shlobj.h>

#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>

#include <memory>
#include <string>
#include <vector>

namespace {
using Value = flutter::EncodableValue;
using Result = flutter::MethodResult<Value>;
constexpr DWORD kMaxBytes = 64 * 1024;
constexpr DWORD kMaxProtectedBytes = kMaxBytes + 16 * 1024;

struct DpapiBuffer {
  DATA_BLOB data{};
  ~DpapiBuffer() {
    if (data.pbData) {
      SecureZeroMemory(data.pbData, data.cbData);
      LocalFree(data.pbData);
    }
  }
};

bool ValidText(const std::string& value) {
  return !value.empty() && value.size() <= kMaxBytes &&
         value.find('\0') == std::string::npos &&
         MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, value.data(),
                             static_cast<int>(value.size()), nullptr, 0) > 0;
}

bool VaultPath(std::wstring& path) {
  PWSTR root = nullptr;
  const HRESULT status = SHGetKnownFolderPath(FOLDERID_LocalAppData, 0, nullptr,
                                               &root);
  if (SUCCEEDED(status)) path = std::wstring(root) + L"\\app.denoti.journal";
  CoTaskMemFree(root);
  if (FAILED(status)) return false;
  if (!CreateDirectoryW(path.c_str(), nullptr) &&
      GetLastError() != ERROR_ALREADY_EXISTS) {
    return false;
  }
  const DWORD attributes = GetFileAttributesW(path.c_str());
  if (attributes == INVALID_FILE_ATTRIBUTES ||
      !(attributes & FILE_ATTRIBUTE_DIRECTORY) ||
      (attributes & FILE_ATTRIBUTE_REPARSE_POINT)) {
    return false;
  }
  path += L"\\device-v1.dpapi";
  return true;
}

bool Write(const std::wstring& path, const std::string& value) {
  DATA_BLOB plain{static_cast<DWORD>(value.size()),
                  reinterpret_cast<BYTE*>(const_cast<char*>(value.data()))};
  DpapiBuffer sealed;
  // DPAPI defaults to the current Windows user. Never enable machine scope.
  if (!CryptProtectData(&plain, L"Denoti device", nullptr, nullptr, nullptr,
                        CRYPTPROTECT_UI_FORBIDDEN, &sealed.data) ||
      sealed.data.cbData > kMaxProtectedBytes) {
    return false;
  }
  GUID id{};
  wchar_t suffix[40]{};
  if (FAILED(CoCreateGuid(&id)) || !StringFromGUID2(id, suffix, 40)) {
    return false;
  }
  // A failed replacement must leave the previous session recoverable.
  const auto temporary = path + suffix;
  HANDLE file = CreateFileW(temporary.c_str(), GENERIC_WRITE, 0, nullptr,
                            CREATE_NEW, FILE_ATTRIBUTE_NORMAL, nullptr);
  if (file == INVALID_HANDLE_VALUE) return false;
  DWORD count = 0;
  const bool written =
      WriteFile(file, sealed.data.pbData, sealed.data.cbData, &count, nullptr) &&
      count == sealed.data.cbData && FlushFileBuffers(file);
  if (CloseHandle(file) && written &&
      MoveFileExW(temporary.c_str(), path.c_str(),
                  MOVEFILE_REPLACE_EXISTING | MOVEFILE_WRITE_THROUGH)) {
    return true;
  }
  DeleteFileW(temporary.c_str());
  return false;
}

void Read(const std::wstring& path, Result& result) {
  HANDLE file = CreateFileW(path.c_str(), GENERIC_READ, FILE_SHARE_READ,
                            nullptr, OPEN_EXISTING, FILE_FLAG_OPEN_REPARSE_POINT,
                            nullptr);
  if (file == INVALID_HANDLE_VALUE) {
    if (GetLastError() == ERROR_FILE_NOT_FOUND) return result.Success();
    return result.Error("unavailable");
  }
  std::vector<BYTE> bytes(kMaxProtectedBytes + 1);
  DWORD count = 0;
  const bool read =
      ReadFile(file, bytes.data(), static_cast<DWORD>(bytes.size()), &count,
               nullptr) != FALSE;
  CloseHandle(file);
  if (!read || !count || count > kMaxProtectedBytes) {
    return result.Error("unavailable");
  }
  DATA_BLOB sealed{count, bytes.data()};
  DpapiBuffer plain;
  if (!CryptUnprotectData(&sealed, nullptr, nullptr, nullptr, nullptr,
                          CRYPTPROTECT_UI_FORBIDDEN, &plain.data) ||
      !plain.data.cbData || plain.data.cbData > kMaxBytes) {
    return result.Error("unavailable");
  }
  Value output(std::string(reinterpret_cast<char*>(plain.data.pbData),
                           plain.data.cbData));
  auto& text = std::get<std::string>(output);
  if (ValidText(text)) {
    result.Success(output);
  } else {
    result.Error("unavailable");
  }
  SecureZeroMemory(text.data(), text.size());
}

void HandleVault(const flutter::MethodCall<Value>& call,
                 std::unique_ptr<Result> result) {
  const auto& name = call.method_name();
  if (name != "read" && name != "clear" && name != "write") {
    return result->NotImplemented();
  }
  std::wstring path;
  if (!VaultPath(path)) return result->Error("unavailable");
  if (name == "read") return Read(path, *result);
  if (name == "clear") {
    if (!DeleteFileW(path.c_str()) && GetLastError() != ERROR_FILE_NOT_FOUND) {
      return result->Error("unavailable");
    }
  } else {
    const auto* text = std::get_if<std::string>(call.arguments());
    if (!text || !ValidText(*text)) return result->Error("invalid");
    if (!Write(path, *text)) return result->Error("unavailable");
  }
  result->Success();
}
}  // namespace

void RegisterDeviceVault(flutter::BinaryMessenger* messenger) {
  flutter::MethodChannel<Value> channel(
      messenger, "app.denoti.journal/device_vault",
      &flutter::StandardMethodCodec::GetInstance());
  channel.SetMethodCallHandler(HandleVault);
}
