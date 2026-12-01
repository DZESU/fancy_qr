import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:qr/qr.dart';

import 'fancy_qr_matrix.dart';
import 'fancy_qr_painter.dart';
import 'fancy_qr_style.dart';

/// Off-screen rendering helpers: export a fancy QR code as an image or PNG.
abstract final class FancyQr {
  /// Renders a QR code for [data] into a square [ui.Image] of [size] pixels.
  ///
  /// [image] is the background picture; pass the result of [loadImage] to use
  /// an [ImageProvider] such as an asset or network image.
  static Future<ui.Image> toImage({
    required String data,
    ui.Image? image,
    FancyQrStyle style = const FancyQrStyle(),
    int size = 1024,
    QrErrorCorrectLevel errorCorrectLevel = QrErrorCorrectLevel.high,
    int minVersion = 1,
  }) {
    final matrix = FancyQrMatrix.fromData(
      data,
      errorCorrectLevel: errorCorrectLevel,
      minVersion: minVersion,
    );
    return matrixToImage(matrix, image: image, style: style, size: size);
  }

  /// Like [toImage], for an already-built [matrix].
  static Future<ui.Image> matrixToImage(
    FancyQrMatrix matrix, {
    ui.Image? image,
    FancyQrStyle style = const FancyQrStyle(),
    int size = 1024,
  }) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    FancyQrPainter.paintQr(
      canvas,
      Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble()),
      matrix: matrix,
      image: image,
      style: style,
    );
    final picture = recorder.endRecording();
    return picture.toImage(size, size).whenComplete(picture.dispose);
  }

  /// Renders a QR code for [data] and encodes it as PNG bytes.
  static Future<Uint8List> toPngBytes({
    required String data,
    ui.Image? image,
    FancyQrStyle style = const FancyQrStyle(),
    int size = 1024,
    QrErrorCorrectLevel errorCorrectLevel = QrErrorCorrectLevel.high,
    int minVersion = 1,
  }) async {
    final rendered = await toImage(
      data: data,
      image: image,
      style: style,
      size: size,
      errorCorrectLevel: errorCorrectLevel,
      minVersion: minVersion,
    );
    try {
      final bytes = await rendered.toByteData(format: ui.ImageByteFormat.png);
      return bytes!.buffer.asUint8List();
    } finally {
      rendered.dispose();
    }
  }

  /// Resolves an [ImageProvider] (asset, network, memory, file) to a
  /// [ui.Image] for use with [toImage].
  static Future<ui.Image> loadImage(
    ImageProvider provider, {
    ImageConfiguration configuration = ImageConfiguration.empty,
  }) {
    final completer = Completer<ui.Image>();
    final stream = provider.resolve(configuration);
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (info, _) {
        stream.removeListener(listener);
        completer.complete(info.image);
      },
      onError: (error, stackTrace) {
        stream.removeListener(listener);
        completer.completeError(error, stackTrace);
      },
    );
    stream.addListener(listener);
    return completer.future;
  }
}
