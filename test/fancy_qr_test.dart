// ignore_for_file: implementation_imports
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fancy_qr/fancy_qr.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:qr/src/util.dart' as qr_util;
import 'package:zxing2/qrcode.dart';

/// Decodes a QR code from RGBA pixels with ZXing, or returns null.
String? decode(Uint8List rgba, int width, int height) {
  final image = img.Image.fromBytes(
    width: width,
    height: height,
    bytes: rgba.buffer,
    numChannels: 4,
  );
  final source = RGBLuminanceSource(
    width,
    height,
    image.getBytes(order: img.ChannelOrder.abgr).buffer.asInt32List(),
  );
  for (final binarizer in [
    HybridBinarizer(source),
    GlobalHistogramBinarizer(source),
  ]) {
    try {
      return QRCodeReader().decode(BinaryBitmap(binarizer)).text;
    } on ReaderException {
      continue;
    }
  }
  return null;
}

Future<ui.Image> loadFixture() async {
  final bytes = File('test/fixtures/placeholder.png').readAsBytesSync();
  final codec = await ui.instantiateImageCodec(bytes);
  return (await codec.getNextFrame()).image;
}

Future<String?> renderAndDecode(
  String data, {
  ui.Image? background,
  FancyQrStyle style = const FancyQrStyle(),
  int size = 600,
  int minVersion = 1,
}) async {
  final out = await FancyQr.toImage(
    data: data,
    image: background,
    style: style,
    size: size,
    minVersion: minVersion,
  );
  final rgba = await out.toByteData(format: ui.ImageByteFormat.rawRgba);
  final text = decode(rgba!.buffer.asUint8List(), size, size);
  out.dispose();
  return text;
}

void main() {
  group('FancyQrMatrix', () {
    test('alignment centers match the QR spec table for all versions', () {
      for (var v = 1; v <= 40; v++) {
        expect(
          FancyQrMatrix.alignmentPatternCenters(v),
          qr_util.patternPosition(v),
          reason: 'version $v',
        );
      }
    });

    test('marks finder, alignment and timing modules', () {
      final m = FancyQrMatrix.fromData('hello', minVersion: 7);
      expect(m.version, 7);
      expect(m.size, 45);
      expect(m.roleOf(0, 0), QrModuleRole.finder);
      expect(m.roleOf(7, 7), QrModuleRole.finder); // separator corner
      expect(m.roleOf(0, m.size - 1), QrModuleRole.finder);
      expect(m.roleOf(m.size - 1, 0), QrModuleRole.finder);
      expect(m.roleOf(m.size - 1, m.size - 1), QrModuleRole.data);
      expect(m.roleOf(22, 22), QrModuleRole.alignment);
      expect(m.roleOf(6, 22), QrModuleRole.alignment);
      expect(m.roleOf(6, 12), QrModuleRole.timing);
      expect(m.roleOf(12, 6), QrModuleRole.timing);
      // Finder centers are dark, separators light.
      expect(m.isDark(3, 3), isTrue);
      expect(m.isDark(7, 3), isFalse);
    });

    test('defaults to high error correction', () {
      expect(FancyQrMatrix.fromData('x').errorCorrectLevel,
          FancyQrErrorLevel.high);
    });
  });

  group('rendering scans', () {
    const url = 'https://github.com/DZESU/fancy_qr';

    testWidgets('plain, no background image', (tester) async {
      final text = await tester.runAsync(() => renderAndDecode(url));
      expect(text, url);
    });

    for (final scale in [0.3, 0.4, 0.5]) {
      for (final shape in QrDotShape.values) {
        testWidgets('over an image, dotScale $scale, ${shape.name}', (
          tester,
        ) async {
          final text = await tester.runAsync(() async {
            final bg = await loadFixture();
            return renderAndDecode(
              url,
              background: bg,
              style: FancyQrStyle(dotScale: scale, dotShape: shape),
            );
          });
          expect(text, url);
        });
      }
    }

    for (final frame in QrEyeShape.values) {
      for (final ball in QrEyeShape.values) {
        testWidgets('eyes: ${frame.name} frame, ${ball.name} ball', (
          tester,
        ) async {
          final text = await tester.runAsync(() async {
            final bg = await loadFixture();
            return renderAndDecode(
              url,
              background: bg,
              style: FancyQrStyle(
                eyeStyle: QrEyeStyle(frameShape: frame, ballShape: ball),
              ),
            );
          });
          expect(text, url);
        });

        testWidgets(
          'eyes with shaped separator: ${frame.name} frame, ${ball.name} ball',
          (tester) async {
            final text = await tester.runAsync(() async {
              final bg = await loadFixture();
              return renderAndDecode(
                url,
                background: bg,
                style: FancyQrStyle(
                  eyeStyle: QrEyeStyle(
                    frameShape: frame,
                    ballShape: ball,
                    shapedSeparator: true,
                  ),
                ),
              );
            });
            expect(text, url);
          },
        );
      }
    }

    testWidgets('eyes with custom colors', (tester) async {
      final text = await tester.runAsync(() async {
        final bg = await loadFixture();
        return renderAndDecode(
          url,
          background: bg,
          style: const FancyQrStyle(
            eyeStyle: QrEyeStyle(
              frameShape: QrEyeShape.rounded,
              ballShape: QrEyeShape.circle,
              frameColor: Color(0xFF0B3D91),
              ballColor: Color(0xFF7A0019),
            ),
          ),
        );
      });
      expect(text, url);
    });

    testWidgets('dense grid with custom colors', (tester) async {
      final text = await tester.runAsync(() async {
        final bg = await loadFixture();
        return renderAndDecode(
          url,
          background: bg,
          minVersion: 10,
          size: 900,
          style: const FancyQrStyle(
            darkColor: Color(0xFF102030),
            lightColor: Color(0xFFFFFBEA),
            quietZone: 4,
          ),
        );
      });
      expect(text, url);
    });

    testWidgets('toPngBytes produces a PNG', (tester) async {
      final bytes = await tester.runAsync(
        () => FancyQr.toPngBytes(data: url, size: 256),
      );
      expect(bytes!.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);
      expect(img.decodePng(bytes)!.width, 256);
    });
  });

  test('QrEyeStyle value equality and copyWith', () {
    const a = QrEyeStyle(frameShape: QrEyeShape.circle);
    expect(a, const QrEyeStyle(frameShape: QrEyeShape.circle));
    expect(a.copyWith(ballShape: QrEyeShape.rounded).ballShape,
        QrEyeShape.rounded);
    expect(
      const FancyQrStyle(eyeStyle: a),
      const FancyQrStyle().copyWith(eyeStyle: a),
    );
  });

  testWidgets('FancyQrView lays out at the requested size', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: FancyQrView(data: 'hello', size: 200)),
      ),
    );
    expect(tester.getSize(find.byType(FancyQrView)), const Size(200, 200));
    expect(find.bySemanticsLabel('QR code'), findsOneWidget);
  });
}
