#ifndef RUNNER_MASCOT_OVERLAY_H_
#define RUNNER_MASCOT_OVERLAY_H_

#include <windows.h>

#include <memory>
#include <string>

namespace Gdiplus {
class Bitmap;
}

// A click-through, per-pixel transparent companion window that follows the
// launcher and renders only the mascot image.
class MascotOverlay {
 public:
  MascotOverlay();
  ~MascotOverlay();

  MascotOverlay(const MascotOverlay&) = delete;
  MascotOverlay& operator=(const MascotOverlay&) = delete;

  bool Create(HWND owner);
  bool SetMascot(const std::wstring& folder);
  void SetVisible(bool visible);
  void SyncToOwner();

 private:
  bool LoadImage(const std::wstring& folder);
  bool Render(int width, int height);
  void Destroy();

  HWND owner_ = nullptr;
  HWND window_ = nullptr;
  ULONG_PTR gdiplus_token_ = 0;
  std::unique_ptr<Gdiplus::Bitmap> image_;
  std::wstring mascot_folder_;
  bool visible_ = true;
  HBITMAP rendered_bitmap_ = nullptr;
  int rendered_width_ = 0;
  int rendered_height_ = 0;
};

#endif  // RUNNER_MASCOT_OVERLAY_H_
