import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class MlKitPage extends StatefulWidget {
  const MlKitPage({super.key, required this.image});
  final XFile image;
  @override
  State<MlKitPage> createState() => _MlKitPageState();
}

class _MlKitPageState extends State<MlKitPage> {
  String? extractedText;
  Future<String> extractText(XFile image) async {
    final inputImage = InputImage.fromFilePath(image.path);

    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);

    try {
      // We are doing something called "Inference"
      final result = await recognizer.processImage(inputImage);

      return result.text;
    } finally {
      await recognizer.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              extractedText ?? 'Start extract',
              style: Theme.of(context).textTheme.headlineMedium,
            ),

            FilledButton(
              onPressed: () async {
                final text = await extractText(widget.image);
                setState(() {
                  extractedText = text;
                });
              },
              child: Text("Extract Text"),
            ),
          ],
        ),
      ),
    );
  }
}
