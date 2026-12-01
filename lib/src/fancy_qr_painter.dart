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
        if (_isSolid(matrix.roleOf(r, c), style)) {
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
