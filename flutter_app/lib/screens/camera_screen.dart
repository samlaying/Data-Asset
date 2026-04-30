import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class CameraScreen extends StatefulWidget {
  final void Function(String, {dynamic params}) onNavigate;

  const CameraScreen({super.key, required this.onNavigate});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  bool _isAnalyzing = false;
  File? _capturedImage;

  Future<void> _captureAndAnalyze() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 640,
      maxHeight: 480,
      imageQuality: 80,
    );

    if (pickedFile == null) return;

    setState(() {
      _capturedImage = File(pickedFile.path);
      _isAnalyzing = true;
    });

    try {
      final bytes = await File(pickedFile.path).readAsBytes();
      final base64Image = base64Encode(bytes);

      // TODO: Replace with your Gemini API key
      const apiKey = String.fromEnvironment('GEMINI_API_KEY');
      final model = GenerativeModel(
        model: 'gemini-2.0-flash',
        apiKey: apiKey,
      );

      final prompt = TextPart(
        'Identify the item in this image. Return JSON format with: name, category, sub_category, estimated_price (number), note (brief description). Categories should be one of: 衣橱, 办公用品, 厨具, 电子设备, 书籍, 其他.',
      );
      final imagePart = DataPart('image/jpeg', bytes);

      final response = await model.generateContent([
        Content.multi([prompt, imagePart]),
      ]);

      final text = response.text ?? '{}';
      // Try to extract JSON from response
      final jsonStr = text.replaceAll(RegExp(r'```json\s*'), '').replaceAll(RegExp(r'```\s*'), '').trim();
      final result = jsonDecode(jsonStr) as Map<String, dynamic>;

      widget.onNavigate(
        'result',
        params: {
          ...result,
          'image_url': pickedFile.path,
        },
      );
    } catch (e) {
      debugPrint('AI Analysis failed: $e');
      widget.onNavigate(
        'result',
        params: {
          'name': 'Unknown Item',
          'category': '其他',
          'image_url': pickedFile.path,
        },
      );
    } finally {
      if (mounted) setState(() => _isAnalyzing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera preview or captured image
          if (_capturedImage != null)
            Positioned.fill(
              child: Image.file(_capturedImage!, fit: BoxFit.cover),
            )
          else
            const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.camera_alt, size: 64, color: Colors.white54),
                  SizedBox(height: 16),
                  Text(
                    '点击下方按钮拍照识别',
                    style: TextStyle(color: Colors.white54, fontSize: 16),
                  ),
                ],
              ),
            ),

          // Top bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Container(
                height: 56,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => widget.onNavigate('home'),
                      child: const Icon(Icons.close, color: Colors.white),
                    ),
                    const Text(
                      'Camera',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 24),
                  ],
                ),
              ),
            ),
          ),

          // Bottom capture button
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 160,
              color: Colors.black.withOpacity(0.4),
              child: Center(
                child: _isAnalyzing
                    ? const SizedBox(
                        width: 32,
                        height: 32,
                        child: CircularProgressIndicator(
                          color: Color(0xFFFFB778),
                          strokeWidth: 3,
                        ),
                      )
                    : GestureDetector(
                        onTap: _captureAndAnalyze,
                        child: Container(
                          width: 72,
                          height: 72,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 4),
                          ),
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
