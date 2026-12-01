import 'package:qr/qr.dart';

/// What a module is used for in the QR symbol.
enum QrModuleRole {
  /// One of the three 7x7 finder patterns, including its 1-module light
  /// separator.
  finder,

  /// A 5x5 alignment pattern (QR versions 2 and up).
  alignment,

  /// Row 6 / column 6 timing patterns.
  timing,

  /// Everything else: data, error correction, format and version info.
  data,
}

/// The module grid of a QR code, plus the structural role of each module.
class FancyQrMatrix {
  FancyQrMatrix._(this.data, this.errorCorrectLevel, this.version, this._dark)
    : size = version * 4 + 17 {
    _roles = List<QrModuleRole>.filled(size * size, QrModuleRole.data);
    _markRoles();
  }

  /// Encodes [data] into a QR matrix.
  ///
  /// The default [errorCorrectLevel] is [QrErrorCorrectLevel.high] (~30%
  /// recovery), which leaves room for the image to disturb some modules.
  /// Use [minVersion] (1-40) to force a denser grid, which gives the
  /// background image more dots to show through.
  factory FancyQrMatrix.fromData(
    String data, {
    QrErrorCorrectLevel errorCorrectLevel = QrErrorCorrectLevel.high,
    int minVersion = 1,
  }) {
    final qrCode = QrCode(
      payload: QrPayload.fromString(data),
      errorCorrectLevel: errorCorrectLevel,
      minTypeNumber: minVersion,
    );
    final image = QrImage(qrCode);
    final n = image.moduleCount;
    final dark = List<bool>.generate(n * n, (i) => image.isDark(i ~/ n, i % n));
    return FancyQrMatrix._(data, errorCorrectLevel, qrCode.typeNumber, dark);
  }

  /// The encoded text.
  final String data;

  /// The error correction level used.
  final QrErrorCorrectLevel errorCorrectLevel;

  /// QR version (1-40).
  final int version;

  /// Number of modules per side, not counting the quiet zone.
  final int size;

  final List<bool> _dark;
  late final List<QrModuleRole> _roles;

  /// Whether the module at [row], [col] is dark.
  bool isDark(int row, int col) => _dark[row * size + col];

  /// The structural role of the module at [row], [col].
  QrModuleRole roleOf(int row, int col) => _roles[row * size + col];

  /// Centers of the alignment patterns for [version], as row/column indices
  /// (ISO/IEC 18004 Annex E). Empty for version 1.
  static List<int> alignmentPatternCenters(int version) {
    if (version == 1) return const [];
    final count = version ~/ 7 + 2;
    final step = version == 32
        ? 26
        : (version * 4 + count * 2 + 1) ~/ (count * 2 - 2) * 2;
    final result = <int>[6];
    for (var pos = version * 4 + 10; result.length < count; pos -= step) {
      result.insert(1, pos);
    }
    return result;
  }

  void _set(int row, int col, QrModuleRole role) {
    if (row < 0 || col < 0 || row >= size || col >= size) return;
    _roles[row * size + col] = role;
  }

  void _markRoles() {
    for (var i = 8; i < size - 8; i++) {
      _set(6, i, QrModuleRole.timing);
      _set(i, 6, QrModuleRole.timing);
    }

    final centers = alignmentPatternCenters(version);
    for (final r in centers) {
      for (final c in centers) {
        // Skip the three positions that collide with finder patterns.
        final nearTop = r == 6;
        final nearLeft = c == 6;
        final nearBottom = r == centers.last;
        final nearRight = c == centers.last;
        if ((nearTop && nearLeft) ||
            (nearTop && nearRight) ||
            (nearBottom && nearLeft)) {
          continue;
        }
        for (var dr = -2; dr <= 2; dr++) {
          for (var dc = -2; dc <= 2; dc++) {
            _set(r + dr, c + dc, QrModuleRole.alignment);
          }
        }
      }
    }

    // Finders last so their separators win over anything else.
    for (final (r0, c0) in [(0, 0), (0, size - 7), (size - 7, 0)]) {
      for (var dr = -1; dr <= 7; dr++) {
        for (var dc = -1; dc <= 7; dc++) {
          _set(r0 + dr, c0 + dc, QrModuleRole.finder);
        }
      }
    }
  }
}
