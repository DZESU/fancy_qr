# fancy_qr

Artistic "halftone" QR codes for Flutter. A background image fills the code,
and each QR module is drawn as a small square or circle at its center, dark or
light depending on the QR matrix, so the picture shows through around the
dots. Finder patterns (the three corner squares) and alignment patterns are
drawn solid. Error correction defaults to High (about 30%), so the image can
disturb some modules and the code still scans.

<img src="doc/preview.png" width="240" alt="Square dots"> <img src="doc/preview_circle.png" width="240" alt="Circle dots">
<img src="doc/eyes_rounded.png" width="240" alt="Rounded eyes"> <img src="doc/eyes_circle_shaped.png" width="240" alt="Circle eyes with shaped separator">

It's pure Dart with no platform channels, so it runs on Android, iOS, web and
desktop.

This README is the complete usage guide, written so that both people and
coding agents can use the package from it alone.

## Install

```yaml
dependencies:
  fancy_qr:
    git:
      url: https://github.com/DZESU/fancy_qr
```

```dart
import 'package:fancy_qr/fancy_qr.dart';
```

That one import exposes everything below, including `FancyQrErrorLevel`.
You never need to import `package:qr` yourself.

### Requirements

Flutter 3.10 or newer (Dart 3.0 or newer). The only runtime dependency is
`qr` 3.x, the same major version `qr_flutter` uses.

## Pick the right entry point

| Goal | Use |
| --- | --- |
| Show a QR code on screen | `FancyQrView` widget |
| Get PNG bytes to save, share or upload | `FancyQr.toPngBytes` |
| Get a `dart:ui` `Image` | `FancyQr.toImage` |
| Turn an `ImageProvider` into a `ui.Image` for export | `FancyQr.loadImage` |
| Draw inside your own `CustomPaint` | `FancyQrPainter` |
| Read the module grid or module roles | `FancyQrMatrix` |

## API reference

### `FancyQrView` (widget)

| Parameter | Type | Default | Notes |
| --- | --- | --- | --- |
| `data` | `String` | required | Text to encode. Must not be empty. |
| `image` | `ImageProvider?` | `null` | Any provider: `AssetImage`, `NetworkImage`, `MemoryImage`, `FileImage`. `null` uses `style.backgroundColor`. |
| `style` | `FancyQrStyle` | `FancyQrStyle()` | See below. |
| `size` | `double?` | `null` | Edge length. `null` fills the largest square the parent allows, so give it bounded constraints. |
| `errorCorrectLevel` | `FancyQrErrorLevel` | `.high` | Keep `.high` when using an image. |
| `minVersion` | `int` | `1` | QR version 1 to 40. Higher means a denser grid with more, smaller dots. |
| `semanticsLabel` | `String?` | `'QR code'` | Accessibility label. |

While the image loads, the code is drawn on `style.backgroundColor` and is
already scannable.

### `FancyQr` (static export helpers)

```text
Future<Uint8List> FancyQr.toPngBytes({required String data, ui.Image? image,
    FancyQrStyle style, int size = 1024,
    FancyQrErrorLevel errorCorrectLevel = .high, int minVersion = 1})
Future<ui.Image>  FancyQr.toImage(...same parameters...)
Future<ui.Image>  FancyQr.matrixToImage(FancyQrMatrix matrix,
    {ui.Image? image, FancyQrStyle style, int size = 1024})
Future<ui.Image>  FancyQr.loadImage(ImageProvider provider,
    {ImageConfiguration configuration = ImageConfiguration.empty})
```

`size` is the output width and height in pixels, quiet zone included. Export
needs the Flutter engine, so call it from app code or from a
`testWidgets(... tester.runAsync(...))` block. It does not work from a plain
`dart run` script. The caller owns the `ui.Image` that `toImage` returns and
should call `dispose()` on it.

### `FancyQrStyle`

| Field | Type | Default | Notes |
| --- | --- | --- | --- |
| `dotScale` | `double` | `0.4` | Dot size as a fraction of a module, greater than 0 and at most 1. |
| `dotShape` | `QrDotShape` | `.square` | `.square` or `.circle`. |
| `darkColor` | `Color` | black | Dark dots and dark parts of solid patterns. |
| `lightColor` | `Color` | white | Light dots and light parts of solid patterns. |
| `quietZone` | `int` | `2` | Border width in modules, 0 or more. |
| `quietZoneColor` | `Color` | white | |
| `backgroundColor` | `Color` | white | Fill when there is no image, or while it loads. |
| `imageFit` | `BoxFit` | `.cover` | |
| `imageColorFilter` | `ColorFilter?` | `null` | For example, lighten a dark photo. |
| `solidFinderPatterns` | `bool` | `true` | Keep `true`. |
| `eyeStyle` | `QrEyeStyle` | `QrEyeStyle()` | Shape and color of the three corner eyes. Used only while `solidFinderPatterns` is `true`. |
| `solidAlignmentPatterns` | `bool` | `true` | |
| `solidTimingPatterns` | `bool` | `false` | |

`FancyQrStyle` is immutable, has value equality, and has `copyWith`.

### `QrEyeStyle` (finder pattern "eyes")

Each eye has a 7x7 outer frame and a 3x3 inner ball. They are styled
separately.

| Field | Type | Default | Notes |
| --- | --- | --- | --- |
| `frameShape` | `QrEyeShape` | `.square` | `.square`, `.rounded` or `.circle` (a ring). |
| `ballShape` | `QrEyeShape` | `.square` | `.square`, `.rounded` or `.circle`. |
| `frameColor` | `Color?` | `null` | `null` uses `FancyQrStyle.darkColor`. |
| `ballColor` | `Color?` | `null` | `null` uses `FancyQrStyle.darkColor`. |
| `cornerRadius` | `double` | `0.3` | For `.rounded`, a fraction of the shape's width, from 0 to 0.5. |
| `shapedSeparator` | `bool` | `false` | When `true`, the light gap around each eye follows `frameShape`, so the image and dots fill the corners outside a rounded or circle eye. No effect with a square frame. |

`QrEyeStyle` is immutable, has value equality, and has `copyWith`. Every
frame and ball combination is covered by the scan tests, with
`shapedSeparator` both off and on.

About `shapedSeparator`: the QR spec wants a square light ring (the
"separator") around each eye. Scanners find eyes by scanning lines through
their centers and checking the dark/light ratio, and a shaped separator keeps
those lines intact, so in practice it scans. It is off by default because it
is not strictly spec compliant.

### `FancyQrMatrix`

`FancyQrMatrix.fromData(data, {errorCorrectLevel, minVersion})` gives
`version`, `size` (modules per side, no quiet zone), `isDark(row, col)` and
`roleOf(row, col)`, which returns a `QrModuleRole`: `finder` (includes the
light separator), `alignment`, `timing` or `data`.

## Recipes

### Widget with an asset image

Declare the asset in the app's `pubspec.yaml` under `flutter: assets:`.

```dart
const FancyQrView(
  data: 'https://example.com',
  image: AssetImage('assets/photo.png'),
  size: 280,
)
```

### Custom look

```dart
const FancyQrView(
  data: 'https://example.com',
  image: AssetImage('assets/photo.png'),
  minVersion: 6,
  style: FancyQrStyle(
    dotScale: 0.45,
    dotShape: QrDotShape.circle,
    darkColor: Color(0xFF102A43),
    lightColor: Color(0xFFFFFBEA),
    quietZone: 3,
  ),
)
```

### Custom eye shapes

```dart
const FancyQrView(
  data: 'https://example.com',
  image: AssetImage('assets/photo.png'),
  style: FancyQrStyle(
    eyeStyle: QrEyeStyle(
      frameShape: QrEyeShape.rounded,
      ballShape: QrEyeShape.circle,
      frameColor: Color(0xFF0B3D91),
      shapedSeparator: true, // light gap follows the rounded frame
    ),
  ),
)
```

### Export a PNG

```dart
Future<Uint8List> exportQr() async {
  final background = await FancyQr.loadImage(
    const AssetImage('assets/photo.png'),
  );
  return FancyQr.toPngBytes(
    data: 'https://example.com',
    image: background,
    size: 1024,
  );
}
```

Write the bytes with `File(path).writeAsBytes(bytes)` on mobile or desktop, or
pass them to a share or download package. `fancy_qr` has no file or share
dependency of its own.

### Background from bytes (picker, network download)

```dart
Widget qrFromBytes(Uint8List photoBytes) {
  return FancyQrView(
    data: 'https://example.com',
    image: MemoryImage(photoBytes),
  );
}
```

### Wash out a dark or busy photo

```dart
const style = FancyQrStyle(
  imageColorFilter: ColorFilter.mode(Color(0x66FFFFFF), BlendMode.srcATop),
);
```

## Keep it scannable

Follow these rules unless the user explicitly asks otherwise:

1. Keep `errorCorrectLevel` at `FancyQrErrorLevel.high` whenever there is an
   image.
2. Keep `solidFinderPatterns: true`. Any `eyeStyle` shape is fine, but keep
   eye colors dark against the light backdrop.
3. Keep `dotScale` between 0.3 and 0.5. Below 0.3, readers start to miss dots
   on busy images.
4. Keep `darkColor` dark and `lightColor` light. Do not swap them. Inverted
   codes fail on many readers.
5. Keep `quietZone` at 2 or more, and make `quietZoneColor` light.
6. Export at 512 px or more. Each module should be at least about 6 px.
7. Long data means a higher version and smaller modules. Shorten URLs when you
   can.

To verify a result in a test, decode it with the `zxing2` package. See
`renderAndDecode` in `test/fancy_qr_test.dart`.

## Example app

See [`example/`](example) for a demo app with live controls and PNG export.
Its background is an original placeholder illustration.

## Working on this package

- `lib/src/fancy_qr_matrix.dart`: encoding and module roles.
- `lib/src/fancy_qr_painter.dart`: all drawing. Widget and export both call
  `FancyQrPainter.paintQr`.
- `lib/src/fancy_qr_view.dart`: widget and image resolution.
- `lib/src/fancy_qr_exporter.dart`: off-screen rendering.
- `lib/src/fancy_qr_style.dart`: options. A new field must also go in
  `copyWith`, `==` and `hashCode`.
- `example/`: demo app with live controls.

Checks to run before pushing:

```sh
dart format --set-exit-if-changed lib test example/lib example/test
flutter analyze
flutter test
(cd example && flutter analyze && flutter test)
```

The rendering tests decode real output with ZXing. The snippets in this README
are compiled and run by `test/readme_snippets_test.dart`, so update both when
the API changes. If a style change makes one
fail, the change hurt scannability. Fix the rendering, and do not loosen the
test.
