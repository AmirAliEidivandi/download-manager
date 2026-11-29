#include "flutter_window.h"

#include <optional>

#include <shellapi.h>

#include "flutter/generated_plugin_registrant.h"
#include "resource.h"

namespace {
constexpr UINT kTrayMessage = WM_APP + 1;
constexpr UINT kTrayShow = 1;
constexpr UINT kTrayQuit = 2;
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
  RegisterLifecycleChannel();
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
  RemoveTrayIcon();
  lifecycle_channel_ = nullptr;
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

void FlutterWindow::RegisterLifecycleChannel() {
  lifecycle_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          flutter_controller_->engine()->messenger(),
          "com.downloadmanager.app/window",
          &flutter::StandardMethodCodec::GetInstance());
  lifecycle_channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        if (call.method_name() == "setDownloadsActive") {
          if (const auto* active = std::get_if<bool>(call.arguments())) {
            downloads_active_ = *active;
          }
          result->Success();
          return;
        }
        result->NotImplemented();
      });
}

void FlutterWindow::AddTrayIcon() {
  if (tray_added_) {
    return;
  }
  tray_window_ = GetHandle();
  NOTIFYICONDATAW icon = {};
  icon.cbSize = sizeof(icon);
  icon.hWnd = tray_window_;
  icon.uID = 1;
  icon.uFlags = NIF_MESSAGE | NIF_ICON | NIF_TIP;
  icon.uCallbackMessage = kTrayMessage;
  icon.hIcon = LoadIcon(GetModuleHandle(nullptr), MAKEINTRESOURCE(IDI_APP_ICON));
  if (icon.hIcon == nullptr) {
    icon.hIcon = LoadIcon(nullptr, IDI_APPLICATION);
  }
  wcscpy_s(icon.szTip, L"\u0645\u062F\u06CC\u0631 \u062F\u0627\u0646\u0644\u0648\u062F");
  if (Shell_NotifyIconW(NIM_ADD, &icon)) {
    tray_added_ = true;
  }
}

void FlutterWindow::RemoveTrayIcon() {
  if (!tray_added_ || tray_window_ == nullptr) {
    return;
  }
  NOTIFYICONDATAW icon = {};
  icon.cbSize = sizeof(icon);
  icon.hWnd = tray_window_;
  icon.uID = 1;
  Shell_NotifyIconW(NIM_DELETE, &icon);
  tray_added_ = false;
}

void FlutterWindow::ShowFromTray() {
  HWND window = GetHandle();
  ShowWindow(window, SW_SHOW);
  SetForegroundWindow(window);
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  if (message == WM_CLOSE && downloads_active_) {
    ShowWindow(hwnd, SW_HIDE);
    AddTrayIcon();
    return 0;
  }

  if (message == kTrayMessage) {
    if (lparam == WM_LBUTTONUP || lparam == WM_LBUTTONDBLCLK) {
      ShowFromTray();
      return 0;
    }
    if (lparam == WM_RBUTTONUP) {
      POINT point;
      GetCursorPos(&point);
      HMENU menu = CreatePopupMenu();
      AppendMenuW(menu, MF_STRING, kTrayShow, L"\u0646\u0645\u0627\u06CC\u0634");
      AppendMenuW(menu, MF_STRING, kTrayQuit, L"\u062E\u0631\u0648\u062C");
      SetForegroundWindow(hwnd);
      const UINT command = TrackPopupMenu(
          menu, TPM_RETURNCMD | TPM_RIGHTALIGN | TPM_BOTTOMALIGN, point.x,
          point.y, 0, hwnd, nullptr);
      DestroyMenu(menu);
      if (command == kTrayShow) {
        ShowFromTray();
      } else if (command == kTrayQuit) {
        // quitting aborts active sockets and leaves .part files in place
        downloads_active_ = false;
        RemoveTrayIcon();
        Destroy();
      }
      return 0;
    }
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
