# fancy_qr

Artistic "halftone" QR codes for Flutter. A background image fills the code,
and every QR module is drawn as a small dot at its center (dark or light, from
the QR matrix), so the picture shows through around the dots. Finder and
alignment patterns stay solid, and high error correction is on by default so
the code keeps scanning.

<img src="doc/preview.png" width="320" alt="Square dots"> <img src="doc/preview_circle.png" width="320" alt="Circle dots">

Pure Dart, no platform channels, so it works on Android, iOS, web, and desktop.

## Usage

```dart
import 'package:fancy_qr/fancy_qr.dart';

FancyQrView(
  data: 'https://example.com',
  image: const AssetImage('assets/photo.png'), // any ImageProvider
  size: 280,
  style: const FancyQrStyle(
    dotScale: 0.4,             // dot size as a fraction of a module
    dotShape: QrDotShape.square,
    darkColor: Colors.black,
    lightColor: Colors.white,
    quietZone: 2,              // border, in modules
  ),
)
```

### Export to an image

```dart
final background = await FancyQr.loadImage(const AssetImage('assets/photo.png'));

// PNG bytes, ready to save or share.
final Uint8List png = await FancyQr.toPngBytes(
  data: 'https://example.com',
  image: background,
  size: 1024,
);

// Or a dart:ui Image.
final ui.Image image = await FancyQr.toImage(data: '...', image: background);
```

### Options

| `FancyQrStyle` field | Default | Notes |
| --- | --- | --- |
| `dotScale` | `0.4` | Smaller shows more image, larger scans more reliably. 0.3 to 0.5 works well. |
| `dotShape` | `square` | `square` or `circle`. |
| `darkColor` / `lightColor` | black / white | Colors of dots and solid patterns. Keep strong contrast. |
| `quietZone` | `2` | Border in modules. The spec asks for 4; most phone scanners are fine with 2. |
| `quietZoneColor` | white | |
| `backgroundColor` | white | Used when there is no image, or while it loads. |
| `imageFit` | `BoxFit.cover` | |
| `imageColorFilter` | none | Useful to wash out very dark or busy images. |
| `solidFinderPatterns` | `true` | Strongly recommended. |
| `solidAlignmentPatterns` | `true` | |
| `solidTimingPatterns` | `false` | |

`FancyQrView` and `FancyQr.toImage` also take `errorCorrectLevel` (default
`high`) and `minVersion`. Raising `minVersion` gives a denser grid with more,
smaller dots, which lets more of the picture through.

Lower level pieces are exported too: `FancyQrPainter` for use in your own
`CustomPaint`, and `FancyQrMatrix`, which exposes `isDark` and the role of each
module (finder, alignment, timing, data).

## Scannability

The tests render codes over the example image at several dot sizes and shapes
and decode them with ZXing. Low contrast images, or very small dots on a busy
picture, can still fail on some readers, so test your final design with a
phone.

## Example

See [`example/`](example) for a demo app with live controls and PNG export.
The background in the example is an original placeholder illustration.
