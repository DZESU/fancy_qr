import 'dart:typed_data';

import 'package:fancy_qr/fancy_qr.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

void main() => runApp(const FancyQrDemoApp());

class FancyQrDemoApp extends StatelessWidget {
  const FancyQrDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fancy QR',
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      home: const DemoPage(),
    );
  }
}

class DemoPage extends StatefulWidget {
  const DemoPage({super.key});

  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  static const _background = AssetImage('assets/placeholder.png');

  final _controller = TextEditingController(
    text: 'https://github.com/DZESU/fancy_qr',
  );
  bool _useImage = true;
  double _dotScale = 0.4;
  int _quietZone = 2;
  int _minVersion = 6;
  QrDotShape _shape = QrDotShape.square;
  QrEyeShape _eyeFrame = QrEyeShape.square;
  QrEyeShape _eyeBall = QrEyeShape.square;
  bool _shapedSeparator = false;
  Color _darkColor = Colors.black;

  FancyQrStyle get _style => FancyQrStyle(
        dotScale: _dotScale,
        dotShape: _shape,
        eyeStyle: QrEyeStyle(
          frameShape: _eyeFrame,
          ballShape: _eyeBall,
          shapedSeparator: _shapedSeparator,
        ),
        darkColor: _darkColor,
        quietZone: _quietZone,
      );

  Future<void> _export() async {
    final image = _useImage ? await FancyQr.loadImage(_background) : null;
    final Uint8List png = await FancyQr.toPngBytes(
      data: _controller.text,
      image: image,
      style: _style,
      size: 1024,
      minVersion: _minVersion,
    );
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Exported PNG (${(png.length / 1024).toStringAsFixed(1)} KB)',
        ),
        content: SizedBox(width: 300, child: Image.memory(png)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fancy QR')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: FancyQrView(
              data: _controller.text.isEmpty ? ' ' : _controller.text,
              image: _useImage ? _background : null,
              style: _style,
              minVersion: _minVersion,
              size: 300,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            decoration: const InputDecoration(
              labelText: 'Text or URL',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          SwitchListTile(
            title: const Text('Background image'),
            value: _useImage,
            onChanged: (v) => setState(() => _useImage = v),
          ),
          _SliderTile(
            label: 'Dot size',
            value: _dotScale,
            min: 0.2,
            max: 1,
            display: '${(_dotScale * 100).round()}%',
            onChanged: (v) => setState(() => _dotScale = v),
          ),
          _SliderTile(
            label: 'Quiet zone',
            value: _quietZone.toDouble(),
            min: 0,
            max: 6,
            divisions: 6,
            display: '$_quietZone modules',
            onChanged: (v) => setState(() => _quietZone = v.round()),
          ),
          _SliderTile(
            label: 'Min version',
            value: _minVersion.toDouble(),
            min: 1,
            max: 15,
            divisions: 14,
            display: '$_minVersion',
            onChanged: (v) => setState(() => _minVersion = v.round()),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SegmentedButton<QrDotShape>(
              segments: const [
                ButtonSegment(value: QrDotShape.square, label: Text('Square')),
                ButtonSegment(value: QrDotShape.circle, label: Text('Circle')),
              ],
              selected: {_shape},
              onSelectionChanged: (s) => setState(() => _shape = s.first),
            ),
          ),
          _EyeShapePicker(
            label: 'Eye frame',
            value: _eyeFrame,
            onChanged: (v) => setState(() => _eyeFrame = v),
          ),
          _EyeShapePicker(
            label: 'Eye ball',
            value: _eyeBall,
            onChanged: (v) => setState(() => _eyeBall = v),
          ),
          SwitchListTile(
            title: const Text('Gap follows eye shape'),
            value: _shapedSeparator,
            onChanged: (v) => setState(() => _shapedSeparator = v),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Wrap(
              spacing: 12,
              children: [
                for (final color in [
                  Colors.black,
                  const Color(0xFF102A43),
                  const Color(0xFF3B0A45),
                  const Color(0xFF1B4332),
                ])
                  GestureDetector(
                    onTap: () => setState(() => _darkColor = color),
                    child: CircleAvatar(
                      backgroundColor: color,
                      radius: 18,
                      child: _darkColor == color
                          ? const Icon(Icons.check, color: Colors.white)
                          : null,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _export,
            icon: const Icon(Icons.download),
            label: const Text('Export PNG'),
          ),
        ],
      ),
    );
  }
}

class _SliderTile extends StatelessWidget {
  const _SliderTile({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.display,
    required this.onChanged,
    this.divisions,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final String display;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text('$label: $display'),
      subtitle: Slider(
        value: value,
        min: min,
        max: max,
        divisions: divisions,
        onChanged: onChanged,
      ),
    );
  }
}

class _EyeShapePicker extends StatelessWidget {
  const _EyeShapePicker({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final QrEyeShape value;
  final ValueChanged<QrEyeShape> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          const SizedBox(height: 4),
          SegmentedButton<QrEyeShape>(
            segments: const [
              ButtonSegment(value: QrEyeShape.square, label: Text('Square')),
              ButtonSegment(value: QrEyeShape.rounded, label: Text('Rounded')),
              ButtonSegment(value: QrEyeShape.circle, label: Text('Circle')),
            ],
            selected: {value},
            onSelectionChanged: (s) => onChanged(s.first),
          ),
        ],
      ),
    );
  }
}
