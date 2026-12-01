/// Artistic "halftone" QR codes for Flutter.
///
/// A background image fills the code and every QR module is drawn as a small
/// dot at the module center, so the picture shows through while the code
/// still scans. Finder (and optionally alignment / timing) patterns are drawn
/// solid to keep scanners locked on.
library;

export 'src/fancy_qr_exporter.dart';
export 'src/fancy_qr_matrix.dart';
export 'src/fancy_qr_painter.dart';
export 'src/fancy_qr_style.dart';
export 'src/fancy_qr_view.dart';
