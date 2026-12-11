#ifndef RUNNER_FLUTTER_WINDOW_H_
#define RUNNER_FLUTTER_WINDOW_H_

#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>

#include <memory>

#include "mascot_overlay.h"
#include "win32_window.h"

// Mensaje con el que una segunda instancia pide a la primera que se muestre.
inline UINT ShowLauncherMessage() {
  static const UINT message = ::RegisterWindowMessageW(L"LakraLauncherShow");
  return message;
}

// A window that does nothing but host a Flutter view.
class FlutterWindow : public Win32Window {
 public:
  // Creates a new FlutterWindow hosting a Flutter view running |project|.
  explicit FlutterWindow(const flutter::DartProject& project);
  virtual ~FlutterWindow();

 protected:
  // Win32Window:
  bool OnCreate() override;
  void OnDestroy() override;
  LRESULT MessageHandler(HWND window, UINT const message, WPARAM const wparam,
                         LPARAM const lparam) noexcept override;

 private:
  // The project to run.
  flutter::DartProject project_;

  // The Flutter instance hosted by this window.
  std::unique_ptr<flutter::FlutterViewController> flutter_controller_;

  // La mascota del color elegido, en su propia ventana junto al launcher.
  std::unique_ptr<MascotOverlay> mascot_overlay_;
};

#endif  // RUNNER_FLUTTER_WINDOW_H_
