// lib/models/discharge_form.dart

class DischargeForm {
  // ── Scanned from label (auto-filled by OCR) ────────────
  String brand;
  String modelNumber;
  String serialNumber;
  String voltage;

  // ── Filled manually by user ────────────────────────────
  String issuingDepartment;
  String recipient;

  // ── Internal ───────────────────────────────────────────
  double ocrConfidence;
  bool isVerified;

  DischargeForm({
    this.brand = '',
    this.modelNumber = '',
    this.serialNumber = '',
    this.voltage = '',
    this.issuingDepartment = '',
    this.recipient = '',
    this.ocrConfidence = 0.0,
    this.isVerified = false,
  });

  Map<String, dynamic> toJson() => {
    'brand': brand,
    'modelNumber': modelNumber,
    'serialNumber': serialNumber,
    'voltage': voltage,
    'issuingDepartment': issuingDepartment,
    'recipient': recipient,
  };

  bool get hasRequiredFields =>
      brand.isNotEmpty &&
      modelNumber.isNotEmpty &&
      serialNumber.isNotEmpty &&
      voltage.isNotEmpty;

  factory DischargeForm.fromOcrText(String rawText) {
    final form = DischargeForm();

    // Clean and split the text
    final lines = rawText
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    // Join full text for regex searches
    final fullText = lines.join(' ');

    // ── BRAND ──────────────────────────────────────────────
    // Strategy 1: explicit label
    final brandLabel = RegExp(
      r'(?:brand|make|fabricant|marque|marca)\s*[:\-]?\s*([A-Za-z][\w\s]{1,20})',
      caseSensitive: false,
    ).firstMatch(fullText);
    if (brandLabel != null) {
      form.brand = brandLabel.group(1)?.trim() ?? '';
    }

    // Strategy 2: known brand names anywhere in text
    final knownBrands = [
      'Whirlpool',
      'Samsung',
      'LG',
      'Bosch',
      'Siemens',
      'Electrolux',
      'Beko',
      'Ariston',
      'Indesit',
      'Miele',
      'AEG',
      'Zanussi',
      'Hotpoint',
      'Candy',
      'Haier',
      'Panasonic',
      'Sony',
      'Philips',
      'Hitachi',
      'Sharp',
      'Toshiba',
      'Fujitsu',
      'Daikin',
      'Mitsubishi',
      'Carrier',
      'Hisense',
      'TCL',
      'Frigidaire',
      'Maytag',
      'Kenmore',
      'Dyson',
      'Dell',
      'HP',
      'Lenovo',
      'Asus',
      'Acer',
      'Apple',
      'Schneider',
      'ABB',
    ];
    if (form.brand.isEmpty) {
      for (final brand in knownBrands) {
        if (fullText.toLowerCase().contains(brand.toLowerCase())) {
          form.brand = brand;
          break;
        }
      }
    }

    // ── MODEL NUMBER ────────────────────────────────────────
    // Matches: MOD: AZB 8220 / Model No. X200 / Modèle: etc.
    final modelMatch = RegExp(
      r'(?:mod(?:el)?(?:\s*no\.?)?|modèle|modello|modelo)\s*[:\-]?\s*([A-Z0-9][\w\-\s]{1,20})',
      caseSensitive: false,
    ).firstMatch(fullText);
    if (modelMatch != null) {
      form.modelNumber = modelMatch.group(1)?.trim() ?? '';
    }

    // Fallback: look for alphanumeric code pattern on its own line
    // e.g. "AZB 8220" or "WM14T590GB"
    if (form.modelNumber.isEmpty) {
      for (final line in lines) {
        if (RegExp(
          r'^[A-Z]{2,4}[\s\-]?\d{3,6}[A-Z0-9]*$',
        ).hasMatch(line.trim())) {
          form.modelNumber = line.trim();
          break;
        }
      }
    }

    // ── SERIAL NUMBER ───────────────────────────────────────
    // Matches: S/N, Serial, No., Nr., Num., Service No.
    final serialMatch = RegExp(
      r'(?:s\/n|serial\s*(?:no\.?|number)?|service\s*no\.?|nr\.?|num\.?)\s*[:\-]?\s*([\w\s\-]{4,25})',
      caseSensitive: false,
    ).firstMatch(fullText);
    if (serialMatch != null) {
      form.serialNumber = serialMatch.group(1)?.trim() ?? '';
    }

    // Fallback: long numeric sequence (8+ digits = likely serial)
    if (form.serialNumber.isEmpty) {
      final numericMatch = RegExp(r'\b(\d{8,20})\b').firstMatch(fullText);
      if (numericMatch != null) {
        form.serialNumber = numericMatch.group(1) ?? '';
      }
    }

    // ── VOLTAGE ─────────────────────────────────────────────
    // Matches: 230V~50Hz / 220-240V / 110V 60Hz etc.
    final voltageMatch = RegExp(
      r'(\d{2,3}(?:\s*[-–]\s*\d{2,3})?\s*[Vv](?:\s*[~\-]\s*\d{2,3}\s*[Hh][Zz])?(?:\s*[|\/]\s*\d+\s*[Aa])?(?:\s*[|\/]\s*\d+\s*[Ww](?:\s*[Mm][Aa][Xx])?)?)',
    ).firstMatch(fullText);
    if (voltageMatch != null) {
      form.voltage = voltageMatch.group(1)?.trim() ?? '';
    }

    // Prefer values found together on one physical label line. OCR commonly joins
    // neighbouring lines, which previously made "MOD AZB 8220" absorb the serial.
    for (final line in lines) {
      final model = RegExp(
        r'\b(?:mod(?:el)?|model\s*(?:no\.?|number)?)\s*[:#=\-]?\s*([A-Z0-9]+(?:[ \-][A-Z0-9]+){0,2})(?=\s+(?:n[°ºo]|s\/?n|serial)\b|$)',
        caseSensitive: false,
      ).firstMatch(line);
      if (model != null) {
        form.modelNumber = model.group(1)?.trim() ?? form.modelNumber;
      }

      final serial = RegExp(
        r'\b(?:n[°ºo]?|s\/?n|serial(?:\s*(?:no\.?|number))?)\s*[:#=\-]?\s*((?:[A-Z0-9]{2,6}[ \-]?){2,6})',
        caseSensitive: false,
      ).firstMatch(line);
      if (serial != null) {
        form.serialNumber =
            serial.group(1)?.replaceAll(RegExp(r'\s+'), ' ').trim() ??
            form.serialNumber;
      }

      final voltage = RegExp(
        r'\b(\d{2,3}(?:\s*[-–]\s*\d{2,3})?\s*[Vv](?:\s*(?:AC|DC))?(?:\s*[~∿⌁]?\s*\d{2,3}\s*[Hh][Zz])?)',
      ).firstMatch(line);
      if (voltage != null) {
        form.voltage =
            voltage.group(1)?.replaceAll(RegExp(r'\s+'), ' ').trim() ??
            form.voltage;
      }
    }

    // A serial explicitly introduced by N°, No, S/N, or Serial is more reliable
    // than a value read from a barcode. Limit it to the first 2–4 digit groups so
    // a following voltage (for example, 230 V) cannot become part of the serial.
    final labelledSerial = RegExp(
      r'(?:\bserial(?:\s*(?:no\.?|number))?|\bs\s*[/\\]?\s*n\.?|\bn\s*(?:[°ºo0.]|o)?)\s*[:#=\-]?\s*([0-9OIl]{3,6}(?:[ \-]+[0-9OIl]{2,6}){1,3}?)(?=\s*(?:\d{2,3}\s*[Vv]|$))',
      caseSensitive: false,
    ).firstMatch(rawText);
    if (labelledSerial != null) {
      form.serialNumber = _normaliseSerial(labelledSerial.group(1)!);
    }

    return form;
  }

  static String _normaliseSerial(String value) {
    // OCR often reads 0 as O and 1 as I/l on appliance labels. These substitutions
    // are only made for a serial captured after an explicit serial-number label.
    return value
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll('O', '0')
        .replaceAll('o', '0')
        .replaceAll('I', '1')
        .replaceAll('l', '1')
        .trim();
  }

  // Returns true if the line contains any of the keywords
  static bool lineContainsKeywords(String line, List<String> keywords) {
    return keywords.any((k) => line.contains(k));
  }

  // Returns everything after the first colon or dash on a line
  static String extractValue(String line) {
    // Try colon first
    final colon = line.indexOf(':');
    if (colon != -1 && colon < line.length - 1) {
      return line.substring(colon + 1).trim();
    }
    // Try dash
    final dash = line.indexOf('-');
    if (dash != -1 && dash < line.length - 1) {
      return line.substring(dash + 1).trim();
    }
    return line.trim();
  }
}
