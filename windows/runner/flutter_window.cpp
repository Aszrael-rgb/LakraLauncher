#include "flutter_window.h"

#include <optional>
#include <string>
#include <variant>

#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>

#include "flutter/generated_plugin_registrant.h"

namespace {

// Temporizador que oculta el popup cuando otra aplicación pasa al frente.
constexpr UINT_PTR kHideOnBlurTimer = 0x4C4D;
constexpr UINT kHideOnBlurDelayMs = 150;

// Los diálogos propios (selector de archivos, menú de la bandeja) pertenecen a
// este proceso y no deben ocultar el popup.
bool ForegroundBelongsToThisProcess() {
  DWORD process_id = 0;
  ::GetWindowThreadProcessId(::GetForegroundWindow(), &process_id);
  return process_id == ::GetCurrentProcessId();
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
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  // La mascota asoma por la esquina superior derecha del launcher. Dart elige
  // cuál (setMascot) y la oculta durante la intro o en Big Picture.
  mascot_overlay_ = std::make_unique<MascotOverlay>();
  if (!mascot_overlay_->Create(GetHandle())) {
    OutputDebugStringW(L"Lakra mascot overlay could not be initialized.\n");
    mascot_overlay_.reset();
  }
  flutter::MethodChannel<flutter::EncodableValue> mascot_channel(
      flutter_controller_->engine()->messenger(), "lakra_launcher/mascot",
      &flutter::StandardMethodCodec::GetInstance());
  mascot_channel.SetMethodCallHandler([this](const auto& call, auto result) {
    if (mascot_overlay_ == nullptr) {
      result->Error("mascot_unavailable", "Mascot overlay is unavailable.");
      return;
    }
    if (call.method_name() == "setMascotVisible") {
      const auto* visible = call.arguments() == nullptr
                                ? nullptr
                                : std::get_if<bool>(call.arguments());
      if (visible == nullptr) {
        result->Error("mascot_visibility_failed", "Invalid arguments.");
        return;
      }
      mascot_overlay_->SetVisible(*visible);
      result->Success();
      return;
    }
    if (call.method_name() == "setMascot") {
      const auto* folder = call.arguments() == nullptr
                               ? nullptr
                               : std::get_if<std::string>(call.arguments());
      if (folder == nullptr) {
        result->Error("mascot_update_failed", "Invalid arguments.");
        return;
      }
      const std::wstring wide_folder(folder->begin(), folder->end());
      if (!mascot_overlay_->SetMascot(wide_folder)) {
        result->Error("mascot_update_failed", "Could not load the mascot.");
        return;
      }
      result->Success();
      return;
    }
    result->NotImplemented();
  });

  // Popup sin barra de título ni botones de minimizar o maximizar. Como
  // ventana de herramienta no aparece en la barra de tareas ni en Alt+Tab.
  {
    HWND hwnd = GetHandle();
    LONG_PTR style = GetWindowLongPtr(hwnd, GWL_STYLE);
    SetWindowLongPtr(hwnd, GWL_STYLE,
                     style & ~static_cast<LONG_PTR>(WS_CAPTION | WS_SYSMENU |
                                                    WS_MINIMIZEBOX |
                                                    WS_MAXIMIZEBOX));
    LONG_PTR ex_style = GetWindowLongPtr(hwnd, GWL_EXSTYLE);
    SetWindowLongPtr(hwnd, GWL_EXSTYLE,
                     (ex_style | WS_EX_TOOLWINDOW) &
                         ~static_cast<LONG_PTR>(WS_EX_APPWINDOW));
    SetWindowPos(hwnd, nullptr, 0, 0, 0, 0,
                 SWP_NOMOVE | SWP_NOSIZE | SWP_NOZORDER | SWP_NOACTIVATE |
                     SWP_FRAMECHANGED);
  }

  // La ventana nace oculta: solo Dart (window_manager) la muestra.

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  mascot_overlay_.reset();
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  if (message == WM_SYSCOMMAND) {
    // Win+Abajo o Win+Arriba no deben minimizar ni maximizar el popup.
    const WPARAM command = wparam & 0xFFF0;
    if (command == SC_MINIMIZE) {
      ::ShowWindow(hwnd, SW_HIDE);
      return 0;
    }
    if (command == SC_MAXIMIZE) return 0;
  }
  if (message == WM_ACTIVATE && LOWORD(wparam) == WA_INACTIVE) {
    ::SetTimer(hwnd, kHideOnBlurTimer, kHideOnBlurDelayMs, nullptr);
  }
  if (message == WM_TIMER && wparam == kHideOnBlurTimer) {
    ::KillTimer(hwnd, kHideOnBlurTimer);
    // Con un diálogo modal abierto la ventana está deshabilitada: se conserva.
    if (::IsWindowEnabled(hwnd) && !ForegroundBelongsToThisProcess()) {
      ::ShowWindow(hwnd, SW_HIDE);
    }
    return 0;
  }
  if ((message == kShowLauncherFromGamepadMessage ||
       message == ShowLauncherMessage()) &&
      flutter_controller_) {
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

  if (mascot_overlay_ &&
      (message == WM_WINDOWPOSCHANGED || message == WM_SHOWWINDOW ||
       message == WM_SIZE || message == WM_DPICHANGED)) {
    mascot_overlay_->SyncToOwner();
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
