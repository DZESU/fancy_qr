import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import 'fancy_qr_matrix.dart';
import 'fancy_qr_style.dart';

/// Paints a [FancyQrMatrix] over an optional background [image].
///
/// Usable directly with [CustomPaint], and used by both `FancyQrView` and
/// `FancyQr.toImage`.
class FancyQrPainter extends CustomPainter {
  FancyQrPainter({required this.matrix, this.image, required this.style});

  final FancyQrMatrix matrix;
  final ui.Image? image;
  final FancyQrStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    paintQr(
      canvas,
      Offset.zero & size,
      matrix: matrix,
      image: image,
      style: style,
    );
  }

  /// Paints the QR code into the largest square that fits [bounds].
  static void paintQr(
    Canvas canvas,
    Rect bounds, {
    required FancyQrMatrix matrix,
    ui.Image? image,
    required FancyQrStyle style,
  }) {
    final n = matrix.size;
    final total = n + style.quietZone * 2;
    final side = bounds.shortestSide;
    final m = side / total;
    final origin = Offset(
      bounds.left + (bounds.width - side) / 2 + style.quietZone * m,
      bounds.top + (bounds.height - side) / 2 + style.quietZone * m,
    );
    final codeRect = origin & Size.square(n * m);

    // Quiet zone.
    canvas.drawRect(
      Rect.fromCenter(center: codeRect.center, width: side, height: side),
      Paint()..color = style.quietZoneColor,
    );

    // Background image (or flat color).
    canvas.drawRect(codeRect, Paint()..color = style.backgroundColor);
    if (image != null) {
      canvas.save();
      canvas.clipRect(codeRect);
      paintImage(
        canvas: canvas,
        rect: codeRect,
        image: image,
        fit: style.imageFit,
        colorFilter: style.imageColorFilter,
        filterQuality: FilterQuality.medium,
      );
      canvas.restore();
    }

    final dark = Paint()
      ..color = style.darkColor
      ..isAntiAlias = style.dotShape == QrDotShape.circle;
    final light = Paint()
      ..color = style.lightColor
      ..isAntiAlias = style.dotShape == QrDotShape.circle;
    final solidDark = Paint()
      ..color = style.darkColor
      ..isAntiAlias = false;
    final solidLight = Paint()
      ..color = style.lightColor
      ..isAntiAlias = false;

    final dot = m * style.dotScale;
    // Slight overlap avoids hairline seams between solid modules.
    const bleed = 0.5;

    for (var r = 0; r < n; r++) {
      for (var c = 0; c < n; c++) {
        final isDark = matrix.isDark(r, c);
        final left = origin.dx + c * m;
        final top = origin.dy + r * m;
        final role = matrix.roleOf(r, c);
        if (role == QrModuleRole.finder &&
            style.solidFinderPatterns &&
            style.eyeStyle.shapedSeparator) {
          // Inside the 7x7 eye the shapes cover everything that matters,
          // so leave the image showing in the corners the shape doesn't
          // reach. In the 1-module separator ring, draw normal (light) dots.
          if (_inEye(r, c, n)) continue;
        } else if (role == QrModuleRole.finder && style.solidFinderPatterns) {
          // Light backdrop; the eye shapes are drawn on top afterwards.
          canvas.drawRect(
            Rect.fromLTWH(left, top, m + bleed, m + bleed),
            solidLight,
          );
          continue;
        }
        if (_isSolid(role, style)) {
          canvas.drawRect(
            Rect.fromLTWH(left, top, m + bleed, m + bleed),
            isDark ? solidDark : solidLight,
          );
          continue;
        }
        final center = Offset(left + m / 2, top + m / 2);
        final paint = isDark ? dark : light;
        if (style.dotShape == QrDotShape.circle) {
          canvas.drawCircle(center, dot / 2, paint);
        } else {
          canvas.drawRect(
            Rect.fromCenter(center: center, width: dot, height: dot),
            paint,
          );
        }
      }
    }

    if (style.solidFinderPatterns) {
      for (final (row, col) in [(0, 0), (0, n - 7), (n - 7, 0)]) {
        _paintEye(
          canvas,
          Offset(origin.dx + col * m, origin.dy + row * m),
          m,
          style,
        );
      }
    }
  }

  static bool _inEye(int r, int c, int n) {
    bool inSpan(int v, int start) => v >= start && v < start + 7;
    return (inSpan(r, 0) && inSpan(c, 0)) ||
        (inSpan(r, 0) && inSpan(c, n - 7)) ||
        (inSpan(r, n - 7) && inSpan(c, 0));
  }

  static void _paintEye(
    Canvas canvas,
    Offset topLeft,
    double m,
    FancyQrStyle style,
  ) {
    final eye = style.eyeStyle;
    final outer = topLeft & Size.square(7 * m);
    final hole = outer.deflate(m);
    final ball = outer.deflate(2 * m);

    if (eye.shapedSeparator) {
      // Light separator that follows the frame shape, 1 module wide.
      final separator = outer.inflate(m);
      canvas.drawPath(
        _shapePath(
          eye.frameShape,
          separator,
          eye.frameShape == QrEyeShape.rounded
              ? (eye.cornerRadius * outer.width + m) / separator.width
              : eye.cornerRadius,
        ),
        Paint()..color = style.lightColor,
      );
    }

    final frame = Path()
      ..fillType = PathFillType.evenOdd
      ..addPath(
          _shapePath(eye.frameShape, outer, eye.cornerRadius), Offset.zero)
      ..addPath(
        _shapePath(
          eye.frameShape,
          hole,
          // Keep the ring an even 1 module thick around rounded corners.
          eye.frameShape == QrEyeShape.rounded
              ? ((eye.cornerRadius * outer.width - m) / hole.width)
                  .clamp(0.0, 0.5)
              : eye.cornerRadius,
        ),
        Offset.zero,
      );
    canvas.drawPath(
      frame,
      Paint()..color = eye.frameColor ?? style.darkColor,
    );
    canvas.drawPath(
      _shapePath(eye.ballShape, ball, eye.cornerRadius),
      Paint()..color = eye.ballColor ?? style.darkColor,
    );
  }

  static Path _shapePath(QrEyeShape shape, Rect rect, double radius) {
    switch (shape) {
      case QrEyeShape.square:
        return Path()..addRect(rect);
      case QrEyeShape.rounded:
        return Path()
          ..addRRect(
            RRect.fromRectAndRadius(rect, Radius.circular(radius * rect.width)),
          );
      case QrEyeShape.circle:
        return Path()..addOval(rect);
    }
  }

  static bool _isSolid(QrModuleRole role, FancyQrStyle style) {
    switch (role) {
      case QrModuleRole.finder:
        return style.solidFinderPatterns;
      case QrModuleRole.alignment:
        return style.solidAlignmentPatterns;
      case QrModuleRole.timing:
        return style.solidTimingPatterns;
      case QrModuleRole.data:
        return false;
    }
  }

  @override
  bool shouldRepaint(FancyQrPainter oldDelegate) =>
      oldDelegate.matrix != matrix ||
      oldDelegate.image != image ||
      oldDelegate.style != style;
}
