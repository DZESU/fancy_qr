import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// Shape used for the per-module dots.
enum QrDotShape { square, circle }

/// Shape of a QR "eye" part: the 7x7 outer frame or the 3x3 inner ball of
/// a finder pattern.
enum QrEyeShape {
  /// Sharp corners, like a standard QR code.
  square,

  /// Square with rounded corners. See [QrEyeStyle.cornerRadius].
  rounded,

  /// A circle (for the frame, a ring).
  circle,
}

/// How the three finder patterns ("eyes") are drawn.
///
/// Only applies while [FancyQrStyle.solidFinderPatterns] is true.
@immutable
class QrEyeStyle {
  const QrEyeStyle({
    this.frameShape = QrEyeShape.square,
    this.ballShape = QrEyeShape.square,
    this.frameColor,
    this.ballColor,
    this.cornerRadius = 0.3,
    this.shapedSeparator = false,
  }) : assert(cornerRadius >= 0 && cornerRadius <= 0.5);

  /// Shape of the 7x7 outer frame.
  final QrEyeShape frameShape;

  /// Shape of the 3x3 inner ball.
  final QrEyeShape ballShape;

  /// Frame color. Defaults to [FancyQrStyle.darkColor].
  final Color? frameColor;

  /// Ball color. Defaults to [FancyQrStyle.darkColor].
  final Color? ballColor;

  /// Corner radius for [QrEyeShape.rounded], as a fraction of the shape's
  /// width (0 to 0.5; 0.5 is fully round).
  final double cornerRadius;

  /// When true, the light gap around each eye (the 1-module "separator")
  /// follows [frameShape] instead of being a square, so the background image
  /// and dots fill the corners outside a rounded or circular eye.
  ///
  /// This bends the QR spec, which wants a square light separator, but
  /// scanners find eyes by scanning lines through their centers, which this
  /// keeps intact. Every shape combination is scan-tested with it on.
  /// Has no visible effect with a square frame.
  final bool shapedSeparator;

  QrEyeStyle copyWith({
    QrEyeShape? frameShape,
    QrEyeShape? ballShape,
    Color? frameColor,
    Color? ballColor,
    double? cornerRadius,
    bool? shapedSeparator,
  }) {
    return QrEyeStyle(
      frameShape: frameShape ?? this.frameShape,
      ballShape: ballShape ?? this.ballShape,
      frameColor: frameColor ?? this.frameColor,
      ballColor: ballColor ?? this.ballColor,
      cornerRadius: cornerRadius ?? this.cornerRadius,
      shapedSeparator: shapedSeparator ?? this.shapedSeparator,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is QrEyeStyle &&
      other.frameShape == frameShape &&
      other.ballShape == ballShape &&
      other.frameColor == frameColor &&
      other.ballColor == ballColor &&
      other.cornerRadius == cornerRadius &&
      other.shapedSeparator == shapedSeparator;

  @override
  int get hashCode => Object.hash(
        frameShape,
        ballShape,
        frameColor,
        ballColor,
        cornerRadius,
        shapedSeparator,
      );
}

/// Visual options for a fancy QR code.
@immutable
class FancyQrStyle {
  const FancyQrStyle({
    this.dotScale = 0.4,
    this.dotShape = QrDotShape.square,
    this.darkColor = const Color(0xFF000000),
    this.lightColor = const Color(0xFFFFFFFF),
    this.quietZone = 2,
    this.quietZoneColor = const Color(0xFFFFFFFF),
    this.backgroundColor = const Color(0xFFFFFFFF),
    this.imageFit = BoxFit.cover,
    this.imageColorFilter,
    this.solidFinderPatterns = true,
    this.eyeStyle = const QrEyeStyle(),
    this.solidAlignmentPatterns = true,
    this.solidTimingPatterns = false,
  })  : assert(dotScale > 0 && dotScale <= 1),
        assert(quietZone >= 0);

  /// Size of each dot as a fraction of the module size (0-1].
  ///
  /// Smaller dots show more of the image; larger dots scan more reliably.
  /// 0.3-0.45 is a good range for most images.
  final double dotScale;

  /// Shape of the per-module dots.
  final QrDotShape dotShape;

  /// Color of dark modules (dots and solid patterns).
  final Color darkColor;

  /// Color of light modules (dots and solid patterns).
  final Color lightColor;

  /// Width of the border around the code, in modules. The QR spec asks for 4;
  /// most phone scanners are fine with 1-2.
  final int quietZone;

  /// Color of the quiet zone border.
  final Color quietZoneColor;

  /// Fill behind the dots when no image is given (or while it loads).
  final Color backgroundColor;

  /// How the background image is fitted into the code area.
  final BoxFit imageFit;

  /// Optional filter for the background image, for example to wash out a
  /// very dark or busy picture so the dots stand out.
  final ColorFilter? imageColorFilter;

  /// Draw the three finder patterns as solid blocks (strongly recommended).
  final bool solidFinderPatterns;

  /// Shapes and colors of the three finder patterns ("eyes"). Used only
  /// when [solidFinderPatterns] is true.
  final QrEyeStyle eyeStyle;

  /// Draw alignment patterns as solid blocks.
  final bool solidAlignmentPatterns;

  /// Draw the timing patterns as solid modules instead of dots.
  final bool solidTimingPatterns;

  FancyQrStyle copyWith({
    double? dotScale,
    QrDotShape? dotShape,
    Color? darkColor,
    Color? lightColor,
    int? quietZone,
    Color? quietZoneColor,
    Color? backgroundColor,
    BoxFit? imageFit,
    ColorFilter? imageColorFilter,
    bool? solidFinderPatterns,
    QrEyeStyle? eyeStyle,
    bool? solidAlignmentPatterns,
    bool? solidTimingPatterns,
  }) {
    return FancyQrStyle(
      dotScale: dotScale ?? this.dotScale,
      dotShape: dotShape ?? this.dotShape,
      darkColor: darkColor ?? this.darkColor,
      lightColor: lightColor ?? this.lightColor,
      quietZone: quietZone ?? this.quietZone,
      quietZoneColor: quietZoneColor ?? this.quietZoneColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      imageFit: imageFit ?? this.imageFit,
      imageColorFilter: imageColorFilter ?? this.imageColorFilter,
      solidFinderPatterns: solidFinderPatterns ?? this.solidFinderPatterns,
      eyeStyle: eyeStyle ?? this.eyeStyle,
      solidAlignmentPatterns:
          solidAlignmentPatterns ?? this.solidAlignmentPatterns,
      solidTimingPatterns: solidTimingPatterns ?? this.solidTimingPatterns,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is FancyQrStyle &&
      other.dotScale == dotScale &&
      other.dotShape == dotShape &&
      other.darkColor == darkColor &&
      other.lightColor == lightColor &&
      other.quietZone == quietZone &&
      other.quietZoneColor == quietZoneColor &&
      other.backgroundColor == backgroundColor &&
      other.imageFit == imageFit &&
      other.imageColorFilter == imageColorFilter &&
      other.solidFinderPatterns == solidFinderPatterns &&
      other.eyeStyle == eyeStyle &&
      other.solidAlignmentPatterns == solidAlignmentPatterns &&
      other.solidTimingPatterns == solidTimingPatterns;

  @override
  int get hashCode => Object.hash(
        dotScale,
        dotShape,
        darkColor,
        lightColor,
        quietZone,
        quietZoneColor,
        backgroundColor,
        imageFit,
        imageColorFilter,
        solidFinderPatterns,
        eyeStyle,
        solidAlignmentPatterns,
        solidTimingPatterns,
      );
}
