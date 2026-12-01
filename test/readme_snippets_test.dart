// Keeps the snippets in README.md honest: each one is copied here verbatim
// (apart from the surrounding function) and must compile and run.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fancy_qr/fancy_qr.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _asset = 'assets/photo.png';

Widget widgetWithAsset() => const FancyQrView(
      data: 'https://example.com',
      image: AssetImage(_asset),
      size: 280,
    );

Widget customLook() => const FancyQrView(
      data: 'https://example.com',
      image: AssetImage(_asset),
      minVersion: 6,
      style: FancyQrStyle(
        dotScale: 0.45,
        dotShape: QrDotShape.circle,
        darkColor: Color(0xFF102A43),
        lightColor: Color(0xFFFFFBEA),
        quietZone: 3,
      ),
    );

Widget customEyes() => const FancyQrView(
      data: 'https://example.com',
      image: AssetImage(_asset),
      style: FancyQrStyle(
        eyeStyle: QrEyeStyle(
          frameShape: QrEyeShape.rounded,
          ballShape: QrEyeShape.circle,
          frameColor: Color(0xFF0B3D91),
        ),
      ),
    );

Future<Uint8List> exportQr(ImageProvider provider) async {
  final background = await FancyQr.loadImage(provider);
  return FancyQr.toPngBytes(
    data: 'https://example.com',
    image: background,
    size: 1024,
  );
}

Widget qrFromBytes(Uint8List photoBytes) {
  return FancyQrView(
    data: 'https://example.com',
    image: MemoryImage(photoBytes),
  );
}

const style = FancyQrStyle(
  imageColorFilter: ColorFilter.mode(Color(0x66FFFFFF), BlendMode.srcATop),
);

Future<Uint8List> _tinyPng() async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawRect(
    const ui.Rect.fromLTWH(0, 0, 4, 4),
    ui.Paint()..color = const ui.Color(0xFF3366CC),
  );
  final image = await recorder.endRecording().toImage(4, 4);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  return bytes!.buffer.asUint8List();
}

void main() {
  testWidgets('README snippets build and export', (tester) async {
    final png = (await tester.runAsync(_tinyPng))!;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            SizedBox(width: 120, height: 120, child: qrFromBytes(png)),
            const SizedBox(
              width: 120,
              height: 120,
              child: FancyQrView(data: 'x', style: style),
            ),
          ],
        ),
      ),
    );
    expect(find.byType(FancyQrView), findsNWidgets(2));
    expect(widgetWithAsset(), isA<FancyQrView>());
    expect(customLook(), isA<FancyQrView>());
    expect(customEyes(), isA<FancyQrView>());
    final out = await tester.runAsync(() => exportQr(MemoryImage(png)));
    expect(out!.sublist(1, 4), 'PNG'.codeUnits);
  });
}
