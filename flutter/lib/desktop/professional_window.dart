import 'dart:math' as math;
import 'dart:ui';

const professionalWindow = bool.fromEnvironment('DIAN_PROFESSIONAL') &&
    !bool.fromEnvironment('DIAN_QUICK_SUPPORT');

/// RustDesk saves physical pixels on Windows. The Quick Support frame in
/// earlier Professional builds was 400 x 700 logical pixels at the saved DPI.
bool needsProfessionalFrame(double? width, double? height, bool maximized) {
  if (maximized) return false;
  if (width == null || height == null || width <= 0 || height <= 0) return true;
  return width >= 399 && (height - width * 1.75).abs() <= 2;
}

Size professionalFrame(Size physicalArea, double scale) {
  final dpi = scale.isFinite && scale > 0 ? scale : 1.0;
  return Size(math.min(1280.0, physicalArea.width / dpi),
      math.min(853.0, physicalArea.height / dpi));
}
