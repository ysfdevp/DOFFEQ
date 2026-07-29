import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/glass_button.dart';
import '../../core/services/ocr_service.dart';
import '../../core/services/pdf_service.dart';
import '../../models/discharge_form.dart';
import '../../core/services/search_service.dart';

class FormScreen extends StatefulWidget {
  final File imageFile;
  const FormScreen({super.key, required this.imageFile});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _ocr = OcrService();
  final _pdf = PdfService();
  late DischargeForm _form;
  bool _loading = true;
  bool _lowConfidence = false;
  String _loadingMessage = 'Processing image...';

  final _issuingController = TextEditingController();
  final _recipientController = TextEditingController();
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _serialController = TextEditingController();
  final _voltageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _form = DischargeForm();
    _runOcr();
  }

  @override
  void dispose() {
    _issuingController.dispose();
    _recipientController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _serialController.dispose();
    _voltageController.dispose();
    _ocr.dispose();
    super.dispose();
  }

  final _search = SearchService();

  Future<void> _runOcr() async {
    // Step 1 — OCR
    final result = await _ocr.extractText(widget.imageFile);
    DischargeForm parsed = DischargeForm.fromOcrText(result.rawText);
    parsed.ocrConfidence = result.confidence;
    // Step 2 — Check what's missing
    final bool anyMissing =
        parsed.brand.isEmpty ||
        parsed.modelNumber.isEmpty ||
        parsed.serialNumber.isEmpty ||
        parsed.voltage.isEmpty;

    // Step 3 — Online fill (only if something missing)
    if (anyMissing) {
      // Show a different loading message
      setState(() {
        _loadingMessage = 'Looking up missing fields online...';
      });

      // Search with 30s hard limit built in
      parsed = await _search.fillMissingFields(parsed);
    }

    setState(() {
      _form = parsed;
      _brandController.text = parsed.brand;
      _modelController.text = parsed.modelNumber;
      _serialController.text = parsed.serialNumber;
      _voltageController.text = parsed.voltage;
      _loading = false;
      _lowConfidence =
          result.needsReview ||
          result.detectedFields.values.any((found) => !found);
    });
  }

  Future<void> _exportPdf() async {
    _form.issuingDepartment = _issuingController.text;
    _form.recipient = _recipientController.text;
    _form.isVerified = true;

    final file = await _pdf.generateDischargeForm(_form);
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('PDF saved: ${file.path}')));
    }
  }

  // ── Auto-filled field (OCR result) ─────────────────────
  Widget _ocrField(
    String label,
    String value,
    TextEditingController controller,
  ) {
    final bool detected = value.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 12,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: detected
                    ? const Color.fromRGBO(52, 199, 89, 0.2)
                    : const Color.fromRGBO(255, 59, 48, 0.2),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                detected ? 'AUTO' : 'NOT FOUND',
                style: TextStyle(
                  color: detected
                      ? const Color(0xFF34C759)
                      : const Color(0xFFFF3B30),
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          borderRadius: 12,
          // Red tint if not detected, normal if detected
          tint: detected ? const Color(0x26FFFFFF) : const Color(0x26FF3B30),
          child: TextFormField(
            // ← NOW ACTUALLY EDITABLE
            controller: controller,
            style: const TextStyle(color: Colors.white, fontSize: 15),
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: detected
                  ? 'Detected — tap to correct'
                  : 'Not detected — tap to enter',
              hintStyle: const TextStyle(color: Colors.white30),
            ),
            // Update form when user edits
            onChanged: (newValue) {
              switch (label) {
                case 'Brand':
                  _form.brand = newValue;
                  break;
                case 'Model Number':
                  _form.modelNumber = newValue;
                  break;
                case 'Serial Number':
                  _form.serialNumber = newValue;
                  break;
                case 'Voltage':
                  _form.voltage = newValue;
                  break;
              }
            },
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  // ── Manual field (user types) ───────────────────────────
  Widget _manualField(
    String label,
    TextEditingController controller, {
    String hint = '',
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 12,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color.fromRGBO(0, 122, 255, 0.2),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'MANUAL',
                style: TextStyle(
                  color: Color(0xFF007AFF),
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          borderRadius: 12,
          child: TextFormField(
            controller: controller,
            style: const TextStyle(color: Colors.white, fontSize: 15),
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: hint,
              hintStyle: const TextStyle(color: Colors.white30),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A1A),
      body: _loading
          // ── STEP 3 — Animated loading state ──────────────
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                        Icons.document_scanner,
                        color: Color(0xFF007AFF),
                        size: 56,
                      )
                      .animate(onPlay: (c) => c.repeat())
                      .rotate(duration: 2000.ms, curve: Curves.linear)
                      .shimmer(duration: 1000.ms, color: Colors.white30),

                  const SizedBox(height: 20),

                  // ← ONLY THIS LINE CHANGED
                  Text(
                        _loadingMessage,
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 15,
                        ),
                      )
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .fadeIn(duration: 800.ms)
                      .then()
                      .fadeOut(duration: 800.ms),
                ],
              ),
            )
          // ─────────────────────────────────────────────────
          : SafeArea(
              child: Column(
                children: [
                  // Top bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Icon(
                            Icons.arrow_back_ios,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Discharge Form',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Low confidence warning
                  if (_lowConfidence)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: GlassCard(
                        tint: Color(0x26FF9500),
                        borderRadius: 12,
                        padding: EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              color: Color(0xFFFF9500),
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Low scan confidence — check fields carefully',
                                style: TextStyle(
                                  color: Color(0xFFFF9500),
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 8),

                  // ── STEP 2 — Animated form fields ─────────
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'SCANNED FROM LABEL',
                            style: TextStyle(
                              color: Colors.white38,
                              fontSize: 11,
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Each field slides in from the left
                          // with a staggered delay
                          _ocrField('Brand', _form.brand, _brandController)
                              .animate()
                              .slideX(begin: -0.2, end: 0, duration: 350.ms)
                              .fadeIn(duration: 350.ms),

                          _ocrField(
                                'Model Number',
                                _form.modelNumber,
                                _modelController,
                              )
                              .animate(delay: 80.ms)
                              .slideX(begin: -0.2, end: 0, duration: 350.ms)
                              .fadeIn(duration: 350.ms),

                          _ocrField(
                                'Serial Number',
                                _form.serialNumber,
                                _serialController,
                              )
                              .animate(delay: 160.ms)
                              .slideX(begin: -0.2, end: 0, duration: 350.ms)
                              .fadeIn(duration: 350.ms),

                          _ocrField(
                                'Voltage',
                                _form.voltage,
                                _voltageController,
                              )
                              .animate(delay: 240.ms)
                              .slideX(begin: -0.2, end: 0, duration: 350.ms)
                              .fadeIn(duration: 350.ms),

                          // ──────────────────────────────────
                          const SizedBox(height: 8),
                          const Text(
                            'FILL IN MANUALLY',
                            style: TextStyle(
                              color: Colors.white38,
                              fontSize: 11,
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Manual fields also slide in
                          // with continued delay
                          _manualField(
                                'Issuing Department',
                                _issuingController,
                                hint: 'e.g. Warehouse Dept',
                              )
                              .animate(delay: 320.ms)
                              .slideX(begin: -0.2, end: 0, duration: 350.ms)
                              .fadeIn(duration: 350.ms),

                          _manualField(
                                'Recipient',
                                _recipientController,
                                hint: 'e.g. Client name or ID',
                              )
                              .animate(delay: 400.ms)
                              .slideX(begin: -0.2, end: 0, duration: 350.ms)
                              .fadeIn(duration: 350.ms),
                        ],
                      ),
                    ),
                  ),

                  // ── STEP 4 — Animated export button ───────
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: SizedBox(
                      width: double.infinity,
                      child:
                          GlassButton(
                                label: 'Confirm & Export PDF',
                                icon: Icons.picture_as_pdf,
                                accentColor: const Color(0xFF34C759),
                                onTap: _exportPdf,
                              )
                              // Slides up from bottom after fields appear
                              .animate(delay: 400.ms)
                              .slideY(
                                begin: 1.0,
                                end: 0,
                                duration: 500.ms,
                                curve: Curves.easeOut,
                              )
                              .fadeIn(duration: 500.ms),
                    ),
                  ),

                  // ──────────────────────────────────────────
                ],
              ),
            ),
    );
  }
}
