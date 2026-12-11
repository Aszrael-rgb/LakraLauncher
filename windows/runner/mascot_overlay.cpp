#include "mascot_overlay.h"

#include <gdiplus.h>

#include <algorithm>
#include <string>

#pragma comment(lib, "gdiplus.lib")

namespace {

constexpr wchar_t kMascotWindowClass[] = L"LAKRA_MASCOT_OVERLAY";
constexpr int kMascotWidthDip = 180;
constexpr int kMascotHeightDip = 160;
constexpr double kCornerHorizontalAnchor = 0.12;
constexpr double kCornerVerticalOverhang = 0.42;

LRESULT CALLBACK MascotWindowProc(HWND window, UINT message, WPARAM wparam,
                                  LPARAM lparam) {
  switch (message) {
    case WM_NCHITTEST:
      return HTTRANSPARENT;
    case WM_MOUSEACTIVATE:
      return MA_NOACTIVATE;
    default:
      return DefWindowProcW(window, message, wparam, lparam);
  }
}

bool RegisterMascotWindowClass() {
  static bool registered = false;
  if (registered) return true;

  WNDCLASSEXW window_class{};
  window_class.cbSize = sizeof(window_class);
  window_class.hInstance = GetModuleHandleW(nullptr);
  window_class.lpfnWndProc = MascotWindowProc;
  window_class.lpszClassName = kMascotWindowClass;
  window_class.hCursor = LoadCursorW(nullptr, IDC_ARROW);
  registered = RegisterClassExW(&window_class) != 0 ||
               GetLastError() == ERROR_CLASS_ALREADY_EXISTS;
  return registered;
}

std::wstring MascotImagePath(const std::wstring& folder) {
  wchar_t executable[MAX_PATH]{};
  const DWORD length = GetModuleFileNameW(nullptr, executable, MAX_PATH);
  if (length == 0 || length >= MAX_PATH) return {};

  std::wstring path(executable, length);
  const size_t separator = path.find_last_of(L"\\/");
  if (separator == std::wstring::npos) return {};
  path.resize(separator + 1);
  path += L"data\\flutter_assets\\assets\\images\\mascots\\";
  path += folder;
  path += L"\\mascot.png";
  return path;
}

std::wstring FirstMascotPngPath(const std::wstring& folder) {
  wchar_t executable[MAX_PATH]{};
  const DWORD length = GetModuleFileNameW(nullptr, executable, MAX_PATH);
  if (length == 0 || length >= MAX_PATH) return {};

  std::wstring directory(executable, length);
  const size_t separator = directory.find_last_of(L"\\/");
  if (separator == std::wstring::npos) return {};
  directory.resize(separator + 1);
  directory += L"data\\flutter_assets\\assets\\images\\mascots\\";
  directory += folder;
  directory += L"\\";

  WIN32_FIND_DATAW file{};
  const std::wstring search_path = directory + L"*.png";
  const HANDLE search = FindFirstFileW(search_path.c_str(), &file);
  if (search == INVALID_HANDLE_VALUE) return {};

  std::wstring path;
  do {
    if ((file.dwFileAttributes & FILE_ATTRIBUTE_DIRECTORY) == 0) {
      path = directory + file.cFileName;
      break;
    }
  } while (FindNextFileW(search, &file));
  FindClose(search);
  return path;
}

std::wstring DefaultMascotImagePath() {
  wchar_t executable[MAX_PATH]{};
  const DWORD length = GetModuleFileNameW(nullptr, executable, MAX_PATH);
  if (length == 0 || length >= MAX_PATH) return {};

  std::wstring path(executable, length);
  const size_t separator = path.find_last_of(L"\\/");
  if (separator == std::wstring::npos) return {};
  path.resize(separator + 1);
  path +=
      L"data\\flutter_assets\\assets\\images\\mascots\\verde-nuclear\\mascot.png";
  return path;
}

bool IsValidMascotFolder(const std::wstring& folder) {
  return folder == L"verde-nuclear" || folder == L"8m" ||
         folder == L"rojo-puton" || folder == L"pastas-sonrientes" ||
         folder == L"peppa" || folder == L"doritos-blue" ||
         folder == L"polvito-magico";
}

int ScaleDip(int dip, UINT dpi) {
  return MulDiv(dip, static_cast<int>(dpi), USER_DEFAULT_SCREEN_DPI);
}

}  // namespace

MascotOverlay::MascotOverlay() = default;

MascotOverlay::~MascotOverlay() { Destroy(); }

bool MascotOverlay::Create(HWND owner) {
  if (owner == nullptr || !RegisterMascotWindowClass()) return false;

  Gdiplus::GdiplusStartupInput startup_input;
  if (Gdiplus::GdiplusStartup(&gdiplus_token_, &startup_input, nullptr) !=
      Gdiplus::Ok) {
    gdiplus_token_ = 0;
    return false;
  }

  if (!LoadImage(L"verde-nuclear")) {
    Destroy();
    return false;
  }

  owner_ = owner;
  window_ = CreateWindowExW(
      WS_EX_LAYERED | WS_EX_TOOLWINDOW | WS_EX_NOACTIVATE | WS_EX_TRANSPARENT,
      kMascotWindowClass, L"Lakra Mascot", WS_POPUP, 0, 0, 1, 1, owner,
      nullptr, GetModuleHandleW(nullptr), nullptr);
  if (window_ == nullptr) {
    Destroy();
    return false;
  }

  SyncToOwner();
  return true;
}

bool MascotOverlay::LoadImage(const std::wstring& folder) {
  if (!IsValidMascotFolder(folder)) return false;

  std::wstring path = MascotImagePath(folder);
  if (path.empty()) return false;
  auto image = std::make_unique<Gdiplus::Bitmap>(path.c_str(), FALSE);
  if (image->GetLastStatus() != Gdiplus::Ok) {
    path = FirstMascotPngPath(folder);
    if (!path.empty()) {
      image = std::make_unique<Gdiplus::Bitmap>(path.c_str(), FALSE);
    }
  }
  if (image->GetLastStatus() != Gdiplus::Ok) {
    path = DefaultMascotImagePath();
    if (path.empty()) return false;
    image = std::make_unique<Gdiplus::Bitmap>(path.c_str(), FALSE);
  }
  if (image->GetLastStatus() != Gdiplus::Ok) return false;

  // Remove transparent padding from the supplied artwork so its visible size
  // matches the composition preview and the window itself stays compact.
  const int image_width = static_cast<int>(image->GetWidth());
  const int image_height = static_cast<int>(image->GetHeight());
  Gdiplus::Rect image_rect(0, 0, image_width, image_height);
  Gdiplus::BitmapData pixels{};
  if (image->LockBits(&image_rect, Gdiplus::ImageLockModeRead,
                      PixelFormat32bppARGB, &pixels) == Gdiplus::Ok) {
    int left = image_width;
    int top = image_height;
    int right = -1;
    int bottom = -1;
    for (int y = 0; y < image_height; ++y) {
      const auto* row = static_cast<const unsigned char*>(pixels.Scan0) +
                        y * pixels.Stride;
      for (int x = 0; x < image_width; ++x) {
        if (row[x * 4 + 3] > 8) {
          left = std::min(left, x);
          top = std::min(top, y);
          right = std::max(right, x);
          bottom = std::max(bottom, y);
        }
      }
    }
    image->UnlockBits(&pixels);
    if (right >= left && bottom >= top) {
      Gdiplus::Bitmap* trimmed = image->Clone(
          left, top, right - left + 1, bottom - top + 1, PixelFormat32bppARGB);
      if (trimmed != nullptr && trimmed->GetLastStatus() == Gdiplus::Ok) {
        image.reset(trimmed);
      } else {
        delete trimmed;
      }
    }
  }

  image_ = std::move(image);
  mascot_folder_ = folder;
  if (rendered_bitmap_ != nullptr) {
    DeleteObject(rendered_bitmap_);
    rendered_bitmap_ = nullptr;
  }
  rendered_width_ = 0;
  rendered_height_ = 0;
  return true;
}

bool MascotOverlay::SetMascot(const std::wstring& folder) {
  if (folder == mascot_folder_) return true;
  if (!LoadImage(folder)) return false;
  SyncToOwner();
  return true;
}

void MascotOverlay::SetVisible(bool visible) {
  visible_ = visible;
  if (window_ == nullptr) return;
  if (visible_) {
    SyncToOwner();
  } else {
    ShowWindow(window_, SW_HIDE);
  }
}

void MascotOverlay::SyncToOwner() {
  if (owner_ == nullptr || window_ == nullptr || image_ == nullptr ||
      !IsWindow(owner_)) {
    return;
  }

  if (!visible_ || !IsWindowVisible(owner_)) {
    ShowWindow(window_, SW_HIDE);
    return;
  }

  RECT owner_bounds{};
  if (!GetWindowRect(owner_, &owner_bounds)) return;

  const UINT dpi = GetDpiForWindow(owner_);
  const int max_width = std::max(1, ScaleDip(kMascotWidthDip, dpi));
  const int max_height = std::max(1, ScaleDip(kMascotHeightDip, dpi));
  int width = max_width;
  int height = std::max(
      1, MulDiv(width, static_cast<int>(image_->GetHeight()),
                static_cast<int>(image_->GetWidth())));
  if (height > max_height) {
    height = max_height;
    width = std::max(
        1, MulDiv(height, static_cast<int>(image_->GetWidth()),
                  static_cast<int>(image_->GetHeight())));
  }
  const int perimeter = ScaleDip(18, dpi);
  int x = owner_bounds.right - perimeter -
          static_cast<int>(width * kCornerHorizontalAnchor);
  int y = owner_bounds.top + perimeter -
          static_cast<int>(height * kCornerVerticalOverhang);

  MONITORINFO monitor_info{};
  monitor_info.cbSize = sizeof(monitor_info);
  const HMONITOR monitor = MonitorFromWindow(owner_, MONITOR_DEFAULTTONEAREST);
  if (monitor != nullptr && GetMonitorInfoW(monitor, &monitor_info)) {
    const RECT& bounds = monitor_info.rcMonitor;
    x = std::clamp(x, static_cast<int>(bounds.left),
                   static_cast<int>(bounds.right) - width);
    y = std::clamp(y, static_cast<int>(bounds.top),
                   static_cast<int>(bounds.bottom) - height);
  }

  if (!Render(width, height)) return;

  SetWindowPos(window_, HWND_TOPMOST, x, y, width, height,
               SWP_NOACTIVATE | SWP_SHOWWINDOW);
}

bool MascotOverlay::Render(int width, int height) {
  if (rendered_bitmap_ != nullptr && rendered_width_ == width &&
      rendered_height_ == height) {
    return true;
  }

  if (rendered_bitmap_ != nullptr) {
    DeleteObject(rendered_bitmap_);
    rendered_bitmap_ = nullptr;
  }

  BITMAPINFO bitmap_info{};
  bitmap_info.bmiHeader.biSize = sizeof(BITMAPINFOHEADER);
  bitmap_info.bmiHeader.biWidth = width;
  bitmap_info.bmiHeader.biHeight = -height;
  bitmap_info.bmiHeader.biPlanes = 1;
  bitmap_info.bmiHeader.biBitCount = 32;
  bitmap_info.bmiHeader.biCompression = BI_RGB;

  void* pixels = nullptr;
  HDC screen_dc = GetDC(nullptr);
  HBITMAP bitmap = CreateDIBSection(screen_dc, &bitmap_info, DIB_RGB_COLORS,
                                    &pixels, nullptr, 0);
  if (screen_dc != nullptr) ReleaseDC(nullptr, screen_dc);
  if (bitmap == nullptr || pixels == nullptr) {
    if (bitmap != nullptr) DeleteObject(bitmap);
    return false;
  }

  HDC memory_dc = CreateCompatibleDC(nullptr);
  if (memory_dc == nullptr) {
    DeleteObject(bitmap);
    return false;
  }

  HGDIOBJ previous_bitmap = SelectObject(memory_dc, bitmap);
  Gdiplus::Graphics graphics(memory_dc);
  graphics.SetCompositingMode(Gdiplus::CompositingModeSourceCopy);
  graphics.SetInterpolationMode(Gdiplus::InterpolationModeHighQualityBicubic);
  graphics.Clear(Gdiplus::Color(0, 0, 0, 0));
  const Gdiplus::Status draw_status =
      graphics.DrawImage(image_.get(), 0, 0, width, height);
  SelectObject(memory_dc, previous_bitmap);
  DeleteDC(memory_dc);
  if (draw_status != Gdiplus::Ok) {
    DeleteObject(bitmap);
    return false;
  }

  // UpdateLayeredWindow expects premultiplied BGRA pixels.
  auto* bgra = static_cast<unsigned char*>(pixels);
  const size_t pixel_count = static_cast<size_t>(width) * height;
  for (size_t i = 0; i < pixel_count; ++i) {
    unsigned char* pixel = bgra + i * 4;
    const unsigned int alpha = pixel[3];
    pixel[0] = static_cast<unsigned char>(pixel[0] * alpha / 255);
    pixel[1] = static_cast<unsigned char>(pixel[1] * alpha / 255);
    pixel[2] = static_cast<unsigned char>(pixel[2] * alpha / 255);
  }

  rendered_bitmap_ = bitmap;
  rendered_width_ = width;
  rendered_height_ = height;

  HDC update_dc = CreateCompatibleDC(nullptr);
  if (update_dc == nullptr) return false;
  HGDIOBJ old_bitmap = SelectObject(update_dc, rendered_bitmap_);
  POINT destination{};
  RECT bounds{};
  GetWindowRect(window_, &bounds);
  destination.x = bounds.left;
  destination.y = bounds.top;
  SIZE size{width, height};
  POINT source{};
  BLENDFUNCTION blend{AC_SRC_OVER, 0, 255, AC_SRC_ALPHA};
  const BOOL updated = UpdateLayeredWindow(
      window_, nullptr, &destination, &size, update_dc, &source, 0, &blend,
      ULW_ALPHA);
  SelectObject(update_dc, old_bitmap);
  DeleteDC(update_dc);
  return updated != FALSE;
}

void MascotOverlay::Destroy() {
  if (window_ != nullptr) {
    DestroyWindow(window_);
    window_ = nullptr;
  }
  owner_ = nullptr;
  image_.reset();
  if (rendered_bitmap_ != nullptr) {
    DeleteObject(rendered_bitmap_);
    rendered_bitmap_ = nullptr;
  }
  rendered_width_ = 0;
  rendered_height_ = 0;
  if (gdiplus_token_ != 0) {
    Gdiplus::GdiplusShutdown(gdiplus_token_);
    gdiplus_token_ = 0;
  }
}
