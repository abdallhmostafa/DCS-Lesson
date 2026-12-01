import 'dart:isolate';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

/// Heavy CPU work: loops over the image bytes to compute a 0..255 score.
/// Increase [passes] to simulate heavier work on low-res simulator images.
double calculateBrightness(Uint8List bytes, {int passes = 500}) {
  var total = 0;

  for (var p = 0; p < passes; p++) {
    total = 0;
    for (var i = 0; i < bytes.length; i++) {
      total += bytes[i];
    }
  }

  return bytes.isEmpty ? 0 : total / bytes.length;
}

/// Top-level wrapper so the closure only captures [bytes] and [passes],
/// never `this` (the State / widget tree).
Future<double> calculateBrightnessInIsolate(
  Uint8List bytes, {
  int passes = 500,
}) => Isolate.run(() => calculateBrightness(bytes, passes: passes));

class IsolateDemoPage extends StatefulWidget {
  const IsolateDemoPage({required this.image, super.key});

  final XFile image;

  @override
  State<IsolateDemoPage> createState() => _IsolateDemoPageState();
}

class _IsolateDemoPageState extends State<IsolateDemoPage> {
  String _text = 'No result yet';

  Future<void> _runOnMain() async {
    final bytes = await widget.image.readAsBytes();
    final sw = Stopwatch()..start();

    final result = calculateBrightness(bytes, passes: 100000);

    setState(
      () => _text =
          'Main: ${result.toStringAsFixed(1)} in ${sw.elapsedMilliseconds} ms',
    );
  }

  Future<void> _runInIsolate() async {
    final bytes = await widget.image.readAsBytes();
    final sw = Stopwatch()..start();

    final result = await calculateBrightnessInIsolate(bytes, passes: 100000);

    setState(
      () => _text =
          'Isolate: ${result.toStringAsFixed(1)} in ${sw.elapsedMilliseconds} ms',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Isolate Demo')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 20,
          children: [
            const CircularProgressIndicator(),
            Text(_text),
            ElevatedButton(
              onPressed: _runOnMain,
              child: const Text('Run on main'),
            ),
            ElevatedButton(
              onPressed: _runInIsolate,
              child: const Text('Run in isolate'),
            ),
          ],
        ),
      ),
    );
  }
}
