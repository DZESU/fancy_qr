import 'package:flutter/widgets.dart';
import 'package:qr/qr.dart';

import 'fancy_qr_matrix.dart';
import 'fancy_qr_painter.dart';
import 'fancy_qr_style.dart';

/// A widget that shows [data] as a halftone QR code over [image].
///
/// ```dart
/// FancyQrView(
///   data: 'https://example.com',
///   image: const AssetImage('assets/photo.png'),
///   size: 280,
/// )
/// ```
class FancyQrView extends StatefulWidget {
  const FancyQrView({
    super.key,
    required this.data,
    this.image,
    this.style = const FancyQrStyle(),
    this.size,
    this.errorCorrectLevel = QrErrorCorrectLevel.high,
    this.minVersion = 1,
    this.semanticsLabel,
  });

  /// Text to encode.
  final String data;

  /// Background picture. Any [ImageProvider] works (asset, network, memory).
  final ImageProvider? image;

  /// Visual options.
  final FancyQrStyle style;

  /// Edge length. When null, the code fills the largest square available.
  final double? size;

  /// Error correction level; keep [QrErrorCorrectLevel.high] for images.
  final QrErrorCorrectLevel errorCorrectLevel;

  /// Minimum QR version (1-40). Higher versions mean more, smaller dots.
  final int minVersion;

  /// Accessibility label. Defaults to "QR code".
  final String? semanticsLabel;

  @override
  State<FancyQrView> createState() => _FancyQrViewState();
}

class _FancyQrViewState extends State<FancyQrView> {
  late FancyQrMatrix _matrix;
  ImageStream? _stream;
  ImageInfo? _imageInfo;
  late final ImageStreamListener _listener = ImageStreamListener(
    _onImage,
    onError: (_, _) => _setImage(null),
  );

  @override
  void initState() {
    super.initState();
    _matrix = _buildMatrix();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolveImage();
  }

  @override
  void didUpdateWidget(FancyQrView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data ||
        oldWidget.errorCorrectLevel != widget.errorCorrectLevel ||
        oldWidget.minVersion != widget.minVersion) {
      _matrix = _buildMatrix();
    }
    if (oldWidget.image != widget.image) _resolveImage();
  }

  FancyQrMatrix _buildMatrix() => FancyQrMatrix.fromData(
    widget.data,
    errorCorrectLevel: widget.errorCorrectLevel,
    minVersion: widget.minVersion,
  );

  void _resolveImage() {
    final provider = widget.image;
    final newStream = provider?.resolve(createLocalImageConfiguration(context));
    if (newStream?.key == _stream?.key && newStream != null) return;
    _stream?.removeListener(_listener);
    _stream = newStream;
    if (newStream == null) {
      _setImage(null);
    } else {
      newStream.addListener(_listener);
    }
  }

  void _onImage(ImageInfo info, bool _) => _setImage(info);

  void _setImage(ImageInfo? info) {
    if (!mounted) {
      info?.dispose();
      return;
    }
    setState(() {
      _imageInfo?.dispose();
      _imageInfo = info;
    });
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    _imageInfo?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget child = AspectRatio(
      aspectRatio: 1,
      child: CustomPaint(
        painter: FancyQrPainter(
          matrix: _matrix,
          image: _imageInfo?.image,
          style: widget.style,
        ),
      ),
    );
    if (widget.size != null) {
      child = SizedBox.square(dimension: widget.size, child: child);
    }
    return Semantics(
      label: widget.semanticsLabel ?? 'QR code',
      image: true,
      child: child,
    );
  }
}
