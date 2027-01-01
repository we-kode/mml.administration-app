#include "flutter_window.h"

#include <flutter/standard_method_codec.h>
#include <mmdeviceapi.h>

#include <optional>
#include <string>

#include "flutter/generated_plugin_registrant.h"

namespace {

// Returns the endpoint id of the default audio output of Windows or an empty
// string, if there is none.
std::string DefaultAudioOutput() {
  IMMDeviceEnumerator* enumerator = nullptr;
  if (FAILED(::CoCreateInstance(__uuidof(MMDeviceEnumerator), nullptr,
                                CLSCTX_ALL, IID_PPV_ARGS(&enumerator)))) {
    return std::string();
  }

  std::string result;
  IMMDevice* device = nullptr;
  if (SUCCEEDED(enumerator->GetDefaultAudioEndpoint(eRender, eConsole,
                                                    &device))) {
    LPWSTR id = nullptr;
    if (SUCCEEDED(device->GetId(&id))) {
      int size = ::WideCharToMultiByte(CP_UTF8, 0, id, -1, nullptr, 0,
                                       nullptr, nullptr);
      if (size > 1) {
        result.resize(size - 1);
        ::WideCharToMultiByte(CP_UTF8, 0, id, -1, result.data(), size,
                              nullptr, nullptr);
      }
      ::CoTaskMemFree(id);
    }
    device->Release();
  }
  enumerator->Release();
  return result;
}

}  // namespace

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  audio_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          flutter_controller_->engine()->messenger(), "mml_admin/audio",
          &flutter::StandardMethodCodec::GetInstance());
  audio_channel_->SetMethodCallHandler(
      [](const flutter::MethodCall<flutter::EncodableValue>& call,
         std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
             result) {
        if (call.method_name() == "defaultOutput") {
          result->Success(flutter::EncodableValue(DefaultAudioOutput()));
        } else {
          result->NotImplemented();
        }
      });
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  audio_channel_ = nullptr;
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

void FlutterWindow::RequestClose(HWND window) {
  const std::string request =
      R"({"method":"System.requestAppExit","args":{"type":"cancelable"}})";
  flutter_controller_->engine()->messenger()->Send(
      "flutter/platform", reinterpret_cast<const uint8_t*>(request.data()),
      request.size(), [this, window](const uint8_t* reply, size_t size) {
        const std::string response(reinterpret_cast<const char*>(reply), size);
        if (response.find("\"cancel\"") == std::string::npos) {
          close_confirmed_ = true;
          ::PostMessage(window, WM_CLOSE, 0, 0);
        }
      });
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  // Flutter only asks the app before closing the last window of the process,
  // but plugins create hidden windows of their own.
  if (message == WM_CLOSE && flutter_controller_) {
    if (close_confirmed_) {
      return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
    }
    RequestClose(hwnd);
    return 0;
  }

  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
