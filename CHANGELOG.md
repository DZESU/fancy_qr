## 0.2.0

* Add `QrEyeStyle` (`FancyQrStyle.eyeStyle`): square, rounded or circle
  shapes for the finder pattern frame and ball, with optional colors.

## 0.1.0

* Support Flutter 3.10+ (Dart 3.0+). Previously needed Dart 3.14.
* Depend on `qr` 3.x instead of 4.x.
* Add `FancyQrErrorLevel`. `errorCorrectLevel` now takes it instead of
  `package:qr`'s `QrErrorCorrectLevel`, so apps never import `qr`.

## 0.0.1

* Initial release: `FancyQrView` widget, `FancyQr.toImage` / `toPngBytes`
  export, `FancyQrPainter`, and `FancyQrMatrix` with module roles.
