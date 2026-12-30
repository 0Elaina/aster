#include "flutter_window.h"

#include <flutter/standard_method_codec.h>

#include <cstdint>
#include <cstring>
#include <optional>
#include <string>

#include "flutter/generated_plugin_registrant.h"

namespace {

constexpr char kClipboardChannelName[] = "io.github.elaina.aster/clipboard";
constexpr char kWriteSensitiveMethod[] = "writeSensitiveText";

bool SetClipboardDwordFormat(const wchar_t* format_name, uint32_t value) {
  const UINT format = ::RegisterClipboardFormatW(format_name);
  if (format == 0) {
    return false;
  }
  HGLOBAL h_mem = ::GlobalAlloc(GMEM_MOVEABLE, sizeof(uint32_t));
  if (h_mem == nullptr) {
    return false;
  }
  void* locked = ::GlobalLock(h_mem);
  if (locked == nullptr) {
    ::GlobalFree(h_mem);
    return false;
  }
  std::memcpy(locked, &value, sizeof(uint32_t));
  ::GlobalUnlock(h_mem);
  if (::SetClipboardData(format, h_mem) == nullptr) {
    ::GlobalFree(h_mem);
    return false;
  }
  return true;
}

bool WriteSensitiveTextToClipboard(HWND owner, const std::string& utf8_text) {
  bool opened = false;
  for (int attempt = 0; attempt < 5; ++attempt) {
    if (::OpenClipboard(owner)) {
      opened = true;
      break;
    }
    ::Sleep(10);
  }
  if (!opened) {
    return false;
  }

  bool success = false;
  if (::EmptyClipboard()) {
    // 按微软官方剪贴板格式规范, 先确认排除监视器/历史/云同步标记写入成功, 再写入明文
    if (SetClipboardDwordFormat(
            L"ExcludeClipboardContentFromMonitorProcessing", 0)) {
      int wide_len = 0;
      if (!utf8_text.empty()) {
        wide_len = ::MultiByteToWideChar(
            CP_UTF8, 0, utf8_text.data(), static_cast<int>(utf8_text.size()),
            nullptr, 0);
      }
      const size_t alloc_bytes =
          (static_cast<size_t>(wide_len) + 1) * sizeof(wchar_t);
      HGLOBAL h_text = ::GlobalAlloc(GMEM_MOVEABLE, alloc_bytes);
      if (h_text != nullptr) {
        auto* wide_buf = static_cast<wchar_t*>(::GlobalLock(h_text));
        if (wide_buf != nullptr) {
          if (wide_len > 0) {
            ::MultiByteToWideChar(
                CP_UTF8, 0, utf8_text.data(), static_cast<int>(utf8_text.size()),
                wide_buf, wide_len);
          }
          wide_buf[wide_len] = L'\0';
          ::GlobalUnlock(h_text);
          if (::SetClipboardData(CF_UNICODETEXT, h_text) != nullptr) {
            success = true;
          } else {
            ::GlobalFree(h_text);
            ::EmptyClipboard();
          }
        } else {
          ::GlobalFree(h_text);
          ::EmptyClipboard();
        }
      } else {
        ::EmptyClipboard();
      }
    } else {
      ::EmptyClipboard();
    }
  }

  ::CloseClipboard();
  return success;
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
  RegisterClipboardChannel();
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

void FlutterWindow::RegisterClipboardChannel() {
  clipboard_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          flutter_controller_->engine()->messenger(), kClipboardChannelName,
          &flutter::StandardMethodCodec::GetInstance());

  clipboard_channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        if (call.method_name() != kWriteSensitiveMethod) {
          result->NotImplemented();
          return;
        }
        const auto* args =
            std::get_if<flutter::EncodableMap>(call.arguments());
        if (args == nullptr) {
          result->Error("INVALID_ARGS", "Missing clipboard arguments");
          return;
        }
        const auto it = args->find(flutter::EncodableValue("text"));
        if (it == args->end() || !std::holds_alternative<std::string>(it->second)) {
          result->Error("INVALID_ARGS", "Missing text parameter");
          return;
        }
        const auto& text = std::get<std::string>(it->second);
        if (WriteSensitiveTextToClipboard(GetHandle(), text)) {
          result->Success();
        } else {
          result->Error("CLIPBOARD_BUSY", "Failed to open Windows clipboard");
        }
      });
}

void FlutterWindow::OnDestroy() {
  clipboard_channel_ = nullptr;
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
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
