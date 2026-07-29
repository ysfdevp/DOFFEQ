import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import '../../models/discharge_form.dart';

class PdfService {
  Future<File> generateDischargeForm(DischargeForm form) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [

              // Header
              pw.Center(
                child: pw.Text('EQUIPMENT DISCHARGE FORM',
                  style: const pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  )),
              ),
              pw.SizedBox(height: 4),
              pw.Center(
                child: pw.Text(
                  'Date: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                  style: const pw.TextStyle(
                    fontSize: 11,
                    color: PdfColors.grey600,
                  )),
              ),
              pw.SizedBox(height: 24),
              pw.Divider(),
              pw.SizedBox(height: 20),

              // Scanned fields section
              pw.Text('ITEM DETAILS',
                style: const pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.grey700,
                )),
              pw.SizedBox(height: 12),
              _row('Brand',         form.brand),
              _row('Model Number',  form.modelNumber),
              _row('Serial Number', form.serialNumber),
              _row('Voltage',       form.voltage),

              pw.SizedBox(height: 24),
              pw.Divider(),
              pw.SizedBox(height: 20),

              // Manual fields section
              pw.Text('TRANSFER DETAILS',
                style: const pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.grey700,
                )),
              pw.SizedBox(height: 12),
              _row('Issuing Department', form.issuingDepartment),
              _row('Recipient',          form.recipient),

              pw.SizedBox(height: 60),
              pw.Divider(),
              pw.SizedBox(height: 24),

              // Signatures
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  _signatureBlock('Released By'),
                  _signatureBlock('Received By'),
                ],
              ),
            ],
          );
        },
      ),
    );

    final dir = await getApplicationDocumentsDirectory();
    final fileName =
      'discharge_${form.serialNumber.isNotEmpty ? form.serialNumber : DateTime.now().millisecondsSinceEpoch}.pdf';
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  pw.Widget _row(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 5),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 160,
            child: pw.Text(label,
              style: const pw.TextStyle(color: PdfColors.grey700)),
          ),
          pw.Text(': '),
          pw.Expanded(
            child: pw.Text(
              value.isEmpty ? '—' : value,
              style: const pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _signatureBlock(String title) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(title,
          style: const pw.TextStyle(
            fontSize: 11, color: PdfColors.grey600)),
        pw.SizedBox(height: 40),
        pw.Container(width: 180, height: 1, color: PdfColors.grey400),
        pw.SizedBox(height: 4),
        pw.Text('Name & Signature',
          style: const pw.TextStyle(
            fontSize: 10, color: PdfColors.grey500)),
      ],
    );
  }
}