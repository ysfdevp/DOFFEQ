import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/discharge_form.dart';

class SearchService {
  // Total budget for all searches combined
  static const Duration _totalTimeout = Duration(seconds: 30);

  Future<DischargeForm> fillMissingFields(DischargeForm form) async {
    // Only run if something is actually missing
    final bool anyMissing = form.brand.isEmpty ||
        form.modelNumber.isEmpty ||
        form.serialNumber.isEmpty ||
        form.voltage.isEmpty;

    if (!anyMissing) return form;

    // Check internet first
    final bool hasInternet = await _checkConnectivity();
    if (!hasInternet) return form;

    // Build the best query we can from what we DO have
    final String query = _buildQuery(form);
    if (query.isEmpty) return form;

    try {
      // Hard 30 second deadline for everything
      return await _runWithTimeout(form, query);
    } catch (_) {
      // If anything fails or times out, return what we have
      return form;
    }
  }

  Future<DischargeForm> _runWithTimeout(
      DischargeForm form, String query) async {
    final completer = Completer<DischargeForm>();

    // Start the timer
    final timer = Timer(_totalTimeout, () {
      if (!completer.isCompleted) {
        completer.complete(form); // return whatever we have
      }
    });

    // Run the search
    _searchAndFill(form, query).then((result) {
      if (!completer.isCompleted) {
        completer.complete(result);
      }
    }).catchError((_) {
      if (!completer.isCompleted) {
        completer.complete(form);
      }
    }).whenComplete(() => timer.cancel());

    return completer.future;
  }

  Future<DischargeForm> _searchAndFill(
      DischargeForm form, String query) async {
    // Strategy 1 — DuckDuckGo Instant Answer API (free, no key)
    final ddgResult = await _searchDuckDuckGo(query);
    if (ddgResult.isNotEmpty) {
      form = _parseSearchResult(form, ddgResult);
    }

    // Strategy 2 — Open Product Data (if model known)
    if (form.modelNumber.isNotEmpty && form.brand.isEmpty) {
      final productResult = await _searchProductData(form.modelNumber);
      if (productResult.isNotEmpty) {
        form = _parseSearchResult(form, productResult);
      }
    }

    return form;
  }

  Future<String> _searchDuckDuckGo(String query) async {
    try {
      final uri = Uri.parse(
        'https://api.duckduckgo.com/?q=${Uri.encodeComponent(query)}'
        '+specifications+appliance&format=json&no_html=1&skip_disambig=1',
      );

      final response = await http.get(uri).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // Get abstract text which usually has specs
        final abstract = data['AbstractText'] as String? ?? '';
        final answer = data['Answer'] as String? ?? '';
        return '$abstract $answer'.trim();
      }
    } catch (_) {}
    return '';
  }

  Future<String> _searchProductData(String modelNumber) async {
    try {
      // Open product database search
      final uri = Uri.parse(
        'https://api.upcitemdb.com/prod/trial/search'
        '?s=${Uri.encodeComponent(modelNumber)}&type=product',
      );

      final response = await http.get(uri).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final items = data['items'] as List?;
        if (items != null && items.isNotEmpty) {
          final first = items.first;
          final brand = first['brand'] as String? ?? '';
          final description = first['description'] as String? ?? '';
          return '$brand $description'.trim();
        }
      }
    } catch (_) {}
    return '';
  }

  // Build the smartest query from available fields
  String _buildQuery(DischargeForm form) {
    final parts = <String>[];

    if (form.brand.isNotEmpty) parts.add(form.brand);
    if (form.modelNumber.isNotEmpty) parts.add(form.modelNumber);
    if (form.serialNumber.isNotEmpty && form.modelNumber.isEmpty) {
      parts.add(form.serialNumber);
    }

    if (parts.isEmpty) return '';
    return parts.join(' ');
  }

  // Try to extract missing fields from search result text
  DischargeForm _parseSearchResult(DischargeForm form, String text) {
    final lower = text.toLowerCase();

    // Fill brand if missing
    if (form.brand.isEmpty) {
      final knownBrands = [
        'Whirlpool', 'Samsung', 'LG', 'Bosch', 'Siemens',
        'Electrolux', 'Beko', 'Ariston', 'Indesit', 'Miele',
        'AEG', 'Zanussi', 'Hotpoint', 'Candy', 'Haier',
        'Panasonic', 'Sony', 'Philips', 'Hitachi', 'Sharp',
        'Toshiba', 'Fujitsu', 'Daikin', 'Mitsubishi',
      ];
      for (final brand in knownBrands) {
        if (lower.contains(brand.toLowerCase())) {
          form.brand = brand;
          break;
        }
      }
    }

    // Fill voltage if missing
    if (form.voltage.isEmpty) {
      final voltageMatch = RegExp(
        r'(\d{2,3}(?:\s*[-–]\s*\d{2,3})?\s*[Vv](?:\s*[~\-]\s*\d{2,3}\s*[Hh][Zz])?)',
      ).firstMatch(text);
      if (voltageMatch != null) {
        form.voltage = voltageMatch.group(1)?.trim() ?? '';
      }
    }

    // Fill model if missing
    if (form.modelNumber.isEmpty) {
      final modelMatch = RegExp(
        r'(?:model|mod)\s*[:\-]?\s*([A-Z0-9][\w\-]{2,15})',
        caseSensitive: false,
      ).firstMatch(text);
      if (modelMatch != null) {
        form.modelNumber = modelMatch.group(1)?.trim() ?? '';
      }
    }

    return form;
  }

  Future<bool> _checkConnectivity() async {
    try {
      final result = await http
          .get(Uri.parse('https://www.google.com'))
          .timeout(const Duration(seconds: 5));
      return result.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}