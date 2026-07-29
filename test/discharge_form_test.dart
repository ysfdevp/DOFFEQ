import 'package:doffeq1/models/discharge_form.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('extracts Whirlpool label values without merging adjacent fields', () {
    final form = DischargeForm.fromOcrText('''
Whirlpool Europe s.r.l.
MOD AZB 8220
N° 8575 020 29020
230 V ~ 50 Hz 2700 W MAX 16 A
''');

    expect(form.brand, 'Whirlpool');
    expect(form.modelNumber, 'AZB 8220');
    expect(form.serialNumber, '8575 020 29020');
    expect(form.voltage, '230 V ~ 50 Hz');
  });

  test('prefers the labelled serial over a neighbouring barcode value', () {
    final form = DischargeForm.fromOcrText('''
MOD AZB 8220 N 8575 O20 29020 230 V ~ 50 Hz
8575 020 29021 07 1429 005117
''');

    expect(form.serialNumber, '8575 020 29020');
  });
}
