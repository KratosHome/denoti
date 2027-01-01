#include "support_screenshot.h"

#include <ocidl.h>
#include <shobjidl.h>
#include <wincodec.h>
#include <wrl/client.h>

#include <flutter/standard_method_codec.h>

#include <algorithm>
#include <atomic>
#include <thread>
#include <vector>

namespace {
using Microsoft::WRL::ComPtr;
using Bytes = std::vector<uint8_t>;
constexpr UINT kScreenshotReady = WM_APP + 2612;

HRESULT PickFile(HWND window, std::wstring& path) {
  ComPtr<IFileOpenDialog> dialog;
  const COMDLG_FILTERSPEC images = {L"PNG, JPEG", L"*.png;*.jpg;*.jpeg"};
  FILEOPENDIALOGOPTIONS options = 0;
  if (FAILED(CoCreateInstance(CLSID_FileOpenDialog, nullptr, CLSCTX_INPROC_SERVER,
                              IID_PPV_ARGS(dialog.GetAddressOf()))) ||
      FAILED(dialog->GetOptions(&options)) ||
      FAILED(dialog->SetOptions(options | FOS_FORCEFILESYSTEM |
                                FOS_FILEMUSTEXIST | FOS_DONTADDTORECENT)) ||
      FAILED(dialog->SetFileTypes(1, &images))) return E_FAIL;
  HRESULT status = dialog->Show(window);
  if (FAILED(status)) return status;
  ComPtr<IShellItem> item;
  PWSTR name = nullptr;
  if (FAILED(dialog->GetResult(&item)) ||
      FAILED(item->GetDisplayName(SIGDN_FILESYSPATH, &name))) return E_FAIL;
  path = name;
  CoTaskMemFree(name);
  return S_OK;
}

WICBitmapTransformOptions Orientation(IWICBitmapFrameDecode* frame) {
  ComPtr<IWICMetadataQueryReader> reader;
  PROPVARIANT value{};
  if (FAILED(frame->GetMetadataQueryReader(&reader)) ||
      FAILED(reader->GetMetadataByName(L"/app1/ifd/{ushort=274}", &value))) {
    return WICBitmapTransformRotate0;
  }
  const int orientation = value.vt == VT_UI2 ? value.uiVal : 0;
  PropVariantClear(&value);
  switch (orientation) {
    case 2: return WICBitmapTransformFlipHorizontal;
    case 3: return WICBitmapTransformRotate180;
    case 4: return WICBitmapTransformFlipVertical;
    case 5: return static_cast<WICBitmapTransformOptions>(
        WICBitmapTransformRotate90 | WICBitmapTransformFlipHorizontal);
    case 6: return WICBitmapTransformRotate90;
    case 7: return static_cast<WICBitmapTransformOptions>(
        WICBitmapTransformRotate270 | WICBitmapTransformFlipHorizontal);
    case 8: return WICBitmapTransformRotate270;
    default: return WICBitmapTransformRotate0;
  }
}

Bytes Encode(IWICImagingFactory* factory, Bytes& pixels, UINT w, UINT h, bool& large) {
  for (float quality : {0.90f, 0.78f, 0.62f}) {
    ComPtr<IStream> stream;
    ComPtr<IWICBitmapEncoder> encoder;
    ComPtr<IWICBitmapFrameEncode> frame;
    ComPtr<IPropertyBag2> settings;
    PROPBAG2 key{};
    wchar_t name[] = L"ImageQuality";
    key.pstrName = name;
    VARIANT value{};
    value.vt = VT_R4;
    value.fltVal = quality;
    GUID pixel_format = GUID_WICPixelFormat24bppBGR;
    STATSTG stat{};
    if (FAILED(CreateStreamOnHGlobal(nullptr, TRUE, &stream)) ||
        FAILED(factory->CreateEncoder(GUID_ContainerFormatJpeg, nullptr, &encoder)) ||
        FAILED(encoder->Initialize(stream.Get(), WICBitmapEncoderNoCache)) ||
        FAILED(encoder->CreateNewFrame(&frame, &settings)) || !settings ||
        FAILED(settings->Write(1, &key, &value)) ||
        FAILED(frame->Initialize(settings.Get())) || FAILED(frame->SetSize(w, h)) ||
        FAILED(frame->SetPixelFormat(&pixel_format)) || pixel_format != GUID_WICPixelFormat24bppBGR ||
        FAILED(frame->WritePixels(h, 3 * w, 3 * w * h, pixels.data())) ||
        FAILED(frame->Commit()) || FAILED(encoder->Commit()) ||
        FAILED(stream->Stat(&stat, STATFLAG_NONAME))) return {};
    if (stat.cbSize.QuadPart > 2 * 1024 * 1024) continue;
    Bytes jpeg(stat.cbSize.LowPart);
    ULONG count = 0;
    if (FAILED(stream->Seek({}, STREAM_SEEK_SET, nullptr)) ||
        FAILED(stream->Read(jpeg.data(), stat.cbSize.LowPart, &count)) ||
        count != jpeg.size()) return {};
    return jpeg;
  }
  large = true;
  return {};
}

Bytes Prepare(const std::wstring& path, bool& large) {
  WIN32_FILE_ATTRIBUTE_DATA info{};
  if (!GetFileAttributesExW(path.c_str(), GetFileExInfoStandard, &info)) return {};
  if (info.nFileSizeHigh || info.nFileSizeLow > 32 * 1024 * 1024) {
    large = true;
    return {};
  }
  ComPtr<IWICImagingFactory> factory;
  ComPtr<IWICBitmapDecoder> decoder;
  ComPtr<IWICBitmapFrameDecode> input;
  GUID format{};
  UINT w = 0, h = 0;
  if (FAILED(CoCreateInstance(CLSID_WICImagingFactory, nullptr,
                              CLSCTX_INPROC_SERVER, IID_PPV_ARGS(factory.GetAddressOf()))) ||
      FAILED(factory->CreateDecoderFromFilename(path.c_str(), nullptr, GENERIC_READ,
                                               WICDecodeMetadataCacheOnDemand, &decoder)) ||
      FAILED(decoder->GetContainerFormat(&format)) ||
      (format != GUID_ContainerFormatJpeg && format != GUID_ContainerFormatPng) ||
      FAILED(decoder->GetFrame(0, &input)) || FAILED(input->GetSize(&w, &h)) ||
      !w || !h || std::max(w, h) > 20ULL * std::min(w, h)) return {};
  const UINT longest = std::max(w, h);
  if (longest > 32768 || 1ULL * w * h > 64000000) {
    large = true;
    return {};
  }
  ComPtr<IWICBitmapSource> image = input;
  if (longest > 2560) {
    ComPtr<IWICBitmapScaler> scaler;
    w = (w * 2560 + longest / 2) / longest;
    h = (h * 2560 + longest / 2) / longest;
    if (std::max(w, h) > 20 * std::min(w, h) ||
        FAILED(factory->CreateBitmapScaler(&scaler)) ||
        FAILED(scaler->Initialize(image.Get(), w, h, WICBitmapInterpolationModeFant))) return {};
    image = scaler;
  }
  const auto orientation = Orientation(input.Get());
  if (orientation != WICBitmapTransformRotate0) {
    ComPtr<IWICBitmapFlipRotator> rotator;
    if (FAILED(factory->CreateBitmapFlipRotator(&rotator)) ||
        FAILED(rotator->Initialize(image.Get(), orientation)) ||
        FAILED(rotator->GetSize(&w, &h))) return {};
    image = rotator;
  }

  // Composite premultiplied pixels on white. Never copy metadata into the JPEG.
  ComPtr<IWICBitmapSource> rgba;
  Bytes pixels(4 * w * h);
  if (FAILED(WICConvertBitmapSource(GUID_WICPixelFormat32bppPBGRA, image.Get(), &rgba)) ||
      FAILED(rgba->CopyPixels(nullptr, 4 * w, 4 * w * h, pixels.data()))) return {};
  for (UINT i = 0; i < w * h; ++i) {
    const int white = 255 - pixels[4 * i + 3];
    for (UINT c = 0; c < 3; ++c) {
      pixels[3 * i + c] = static_cast<uint8_t>(pixels[4 * i + c] + white);
    }
  }
  return Encode(factory.Get(), pixels, w, h, large);
}
}  // namespace

struct SupportScreenshot::Job {
  std::atomic<bool> ready{false};
  bool large = false;
  Bytes bytes;
};

SupportScreenshot::SupportScreenshot(HWND window, flutter::BinaryMessenger* messenger)
    : channel_(messenger, "app.denoti.journal/support_screenshot",
               &flutter::StandardMethodCodec::GetInstance()) {
  channel_.SetMethodCallHandler([this, window](const auto& call, auto reply) {
    if (call.method_name() != "pick") return reply->NotImplemented();
    if (pending_) return reply->Error("busy");
    pending_ = std::move(reply);
    std::wstring path;
    const HRESULT status = PickFile(window, path);
    if (FAILED(status)) {
      auto result = std::move(pending_);
      if (status == HRESULT_FROM_WIN32(ERROR_CANCELLED)) return result->Success();
      return result->Error("invalid");
    }
    // Only the window thread touches Flutter. A worker may outlive the window.
    job_ = std::make_shared<Job>();
    std::thread([window, path, job = job_] {
      if (SUCCEEDED(CoInitializeEx(nullptr, COINIT_MULTITHREADED))) {
        job->bytes = Prepare(path, job->large);
        CoUninitialize();
      }
      job->ready = true;
      PostMessageW(window, kScreenshotReady, 0, 0);
    }).detach();
  });
}

SupportScreenshot::~SupportScreenshot() {
  channel_.SetMethodCallHandler(nullptr);
  if (pending_) pending_->Success();
}

bool SupportScreenshot::HandleMessage(UINT message) {
  if (message != kScreenshotReady || !job_ || !job_->ready) return false;
  auto job = std::move(job_);
  auto reply = std::move(pending_);
  if (job->bytes.empty()) {
    reply->Error(job->large ? "tooLarge" : "invalid");
  } else {
    reply->Success(flutter::EncodableValue(std::move(job->bytes)));
  }
  return true;
}
