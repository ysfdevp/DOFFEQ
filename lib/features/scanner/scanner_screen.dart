import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/glass_button.dart';
import '../form/form_screen.dart';

class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  File? _scannedImage;
  bool _isProcessing = false;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    final XFile? picked = await _picker.pickImage(
      source: source,
      imageQuality: 100,
      preferredCameraDevice: CameraDevice.rear,
    );

    if (picked != null) {
      setState(() {
        _scannedImage = File(picked.path);
      });
    }
  }

  Future<void> _processImage() async {
    if (_scannedImage == null) return;
    setState(() => _isProcessing = true);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormScreen(imageFile: _scannedImage!),
      ),
    );

    setState(() => _isProcessing = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A1A),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [

              // Header
              const Text(
                'Scan Document',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),

              // Image preview area
              Expanded(
                child: GlassCard(
                  child: _scannedImage == null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.document_scanner,
                              color: Colors.white54,
                              size: 64,
                            )
                            // ── ICON ANIMATION ──────────────
                            .animate(
                              onPlay: (c) => c.repeat(reverse: true))
                            .scaleXY(
                              begin: 1.0,
                              end: 1.08,
                              duration: 1500.ms,
                              curve: Curves.easeInOut,
                            )
                            .then()
                            .shimmer(
                              duration: 1200.ms,
                              color: Colors.white24),
                            // ────────────────────────────────
                            const SizedBox(height: 16),
                            const Text(
                              'No document scanned yet',
                              style: TextStyle(color: Colors.white54),
                            ),
                          ],
                        ),
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.file(
                          _scannedImage!,
                          fit: BoxFit.contain,
                        ),
                      ),
                ),
              ),
              const SizedBox(height: 20),

              // ── CAMERA & GALLERY BUTTONS WITH ANIMATION ──
              Row(
                children: [
                  Expanded(
                    child: GlassButton(
                      label: 'Camera',
                      icon: Icons.camera_alt,
                      onTap: () => _pickImage(ImageSource.camera),
                    )
                    // ← ANIMATION GOES HERE
                    .animate()
                    .slideY(
                      begin: 0.3,
                      end: 0,
                      duration: 400.ms,
                      curve: Curves.easeOut,
                    )
                    .fadeIn(duration: 400.ms),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GlassButton(
                      label: 'Gallery',
                      icon: Icons.photo_library,
                      onTap: () => _pickImage(ImageSource.gallery),
                    )
                    // ← SAME ANIMATION WITH SLIGHT DELAY
                    .animate(delay: 100.ms)
                    .slideY(
                      begin: 0.3,
                      end: 0,
                      duration: 400.ms,
                      curve: Curves.easeOut,
                    )
                    .fadeIn(duration: 400.ms),
                  ),
                ],
              ),
              // ─────────────────────────────────────────────

              const SizedBox(height: 12),

              // Generate button — only shows after image is picked
              if (_scannedImage != null)
                SizedBox(
                  width: double.infinity,
                  child: GlassButton(
                    label: _isProcessing
                      ? 'Processing...'
                      : 'Generate Form',
                    icon: Icons.auto_awesome,
                    accentColor: const Color(0xFF34C759),
                    onTap: _isProcessing ? () {} : _processImage,
                  )
                  // ← GENERATE BUTTON ANIMATION
                  .animate(delay: 200.ms)
                  .slideY(
                    begin: 0.3,
                    end: 0,
                    duration: 400.ms,
                    curve: Curves.easeOut,
                  )
                  .fadeIn(duration: 400.ms),
                ),
            ],
          ),
        ),
      ),
    );
  }
}