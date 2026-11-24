#include "flutter_window.h"

#include <optional>
#include <string>
#include <variant>

#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>

#include "flutter/generated_plugin_registrant.h"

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
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  // Sin barra de título nativa: la app dibuja la suya. Se conserva el marco
  // redimensionable, el menú del sistema y los botones de la barra de tareas.
  {
    HWND hwnd = GetHandle();
    LONG_PTR style = GetWindowLongPtr(hwnd, GWL_STYLE);
    SetWindowLongPtr(hwnd, GWL_STYLE, style & ~static_cast<LONG_PTR>(WS_CAPTION));
    SetWindowPos(hwnd, nullptr, 0, 0, 0, 0,
                 SWP_NOMOVE | SWP_NOSIZE | SWP_NOZORDER | SWP_NOACTIVATE |
                     SWP_FRAMECHANGED);
  }

  // La ventana se muestra desde Dart (window_manager) cuando está lista, como
  // una aplicación normal: no se oculta tras el primer frame.

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  if (message == kShowLauncherFromGamepadMessage && flutter_controller_) {
    flutter::MethodChannel<> gamepad_channel(
        flutter_controller_->engine()->messenger(),
        "lakra_launcher/gamepad",
        &flutter::StandardMethodCodec::GetInstance());
    gamepad_channel.InvokeMethod("showLauncher", nullptr);
    return 0;
  }
  if (message == kGamepadInputMessage && flutter_controller_) {
    static constexpr const char* actions[] = {
        "up", "down", "left", "right", "accept", "back", "leftShoulder",
        "rightShoulder", "keyboard", "bigPicture"};
    if (wparam > 9) return 0;
    flutter::MethodChannel<flutter::EncodableValue> gamepad_channel(
        flutter_controller_->engine()->messenger(), "lakra_launcher/gamepad",
        &flutter::StandardMethodCodec::GetInstance());
    gamepad_channel.InvokeMethod(
        "gamepadInput",
        std::make_unique<flutter::EncodableValue>(
            std::string(actions[wparam])));
    return 0;
  }

  // Give Flutter, including plugins, an opportunity to handle window messages.
  std::optional<LRESULT> result;
  if (flutter_controller_) {
    result = flutter_controller_->HandleTopLevelWindowProc(
        hwnd, message, wparam, lparam);
  }


  if (result) {
    return *result;
  }

  switch (message) {
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
