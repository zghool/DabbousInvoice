import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/invoice.dart';
import '../utils/formatters.dart';

class PdfService {
  static Future<Uint8List> build(Invoice invoice) async {
    final pdf = pw.Document();
    pw.ImageProvider? logo;
    try {
      final data = await rootBundle.load('assets/logo.png');
      logo = pw.MemoryImage(data.buffer.asUint8List());
    } catch (_) {
      // A text wordmark is used when the optional logo has not been added.
    }
    const blue = PdfColor.fromInt(0xFF0D47A1);
    final invoiceNo = invoice.id == null
        ? 'DRAFT'
        : 'INV-${invoice.invoiceDateTime.year}-${invoice.id!.toString().padLeft(4, '0')}';
    
    // Using Times Bold Italic as a built-in "script-like" font for the branding
    final scriptFont = pw.Font.timesBoldItalic();

    pdf.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      footer: (context) => pw.Container(
        padding: const pw.EdgeInsets.only(top: 12),
        alignment: pw.Alignment.center,
        child: pw.Text('Store contact: ____________________  •  Thank you for your business', style: const pw.TextStyle(color: PdfColors.grey600, fontSize: 9)),
      ),
      build: (context) => [
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 22, vertical: 20),
          decoration: const pw.BoxDecoration(color: blue),
          child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
            logo == null 
                ? pw.Text('Dabbous Repair Store', style: pw.TextStyle(color: PdfColors.white, fontSize: 24, font: scriptFont)) 
                : pw.Image(logo, width: 112, height: 42, fit: pw.BoxFit.contain),
            pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
              pw.Text('INVOICE', style: pw.TextStyle(color: PdfColors.white, fontSize: 21, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 5),
              pw.Text(invoiceNo, style: const pw.TextStyle(color: PdfColors.white, fontSize: 11)),
              pw.Text(DateFormat('dd MMM yyyy').format(invoice.invoiceDateTime), style: const pw.TextStyle(color: PdfColors.white, fontSize: 10)),
            ]),
          ]),
        ),
        pw.SizedBox(height: 24),
        pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Expanded(child: _infoBlock('BILL TO', [invoice.clientName, invoice.customerPhone, invoice.clientEmail])),
          pw.SizedBox(width: 20),
          pw.Expanded(child: _infoBlock('VEHICLE', [invoice.carType, '${invoice.carModel} • ${invoice.carYear}', 'Plate: ${invoice.plateNumber}'])),
        ]),
        pw.SizedBox(height: 22),
        pw.Text('PARTS & SERVICES', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: blue)),
        pw.SizedBox(height: 8),
        pw.Table(
          border: const pw.TableBorder(horizontalInside: pw.BorderSide(color: PdfColors.grey300, width: .5), bottom: pw.BorderSide(color: PdfColors.grey300, width: .5)),
          columnWidths: {0: const pw.FixedColumnWidth(35), 1: const pw.FlexColumnWidth(4), 2: const pw.FlexColumnWidth(1.3)},
          children: [
            pw.TableRow(decoration: const pw.BoxDecoration(color: blue), children: [
              _cell('#', white: true, bold: true), _cell('Part name', white: true, bold: true), _cell('Price', white: true, bold: true, align: pw.TextAlign.right),
            ]),
            ...invoice.parts.asMap().entries.map((entry) => pw.TableRow(
              decoration: pw.BoxDecoration(color: entry.key.isEven ? PdfColors.white : const PdfColor.fromInt(0xFFF3F6FA)),
              children: [_cell('${entry.key + 1}'), _cell(entry.value.name.isEmpty ? 'Part' : entry.value.name), _cell(money(entry.value.price), align: pw.TextAlign.right)],
            )),
            pw.TableRow(children: [pw.SizedBox(), _cell('Parts total', bold: true), _cell(money(invoice.partsTotal), bold: true, align: pw.TextAlign.right)]),
          ],
        ),
        pw.SizedBox(height: 18),
        pw.Align(alignment: pw.Alignment.centerRight, child: pw.Container(width: 245, child: pw.Column(children: [
          _total('Subtotal (parts)', invoice.partsTotal),
          _total('Labor', invoice.laborPrice),
          _total('Tax (${invoice.taxPercent}%)', invoice.taxAmount),
          pw.Container(margin: const pw.EdgeInsets.only(top: 6), padding: const pw.EdgeInsets.symmetric(vertical: 9, horizontal: 10), color: const PdfColor.fromInt(0xFFE7EFFA), child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text('GRAND TOTAL', style: pw.TextStyle(color: blue, fontWeight: pw.FontWeight.bold, fontSize: 12)), pw.Text(money(invoice.grandTotal), style: pw.TextStyle(color: blue, fontWeight: pw.FontWeight.bold, fontSize: 15))])),
        ]))),
        pw.SizedBox(height: 28),
        pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
          pw.Expanded(child: _signature('Authorized Signature', 'Dabbous Repair Store')),
          pw.SizedBox(width: 35),
          pw.Expanded(child: _signature('Customer Signature', '')),
        ]),
      ],
    ));
    return pdf.save();
  }

  static pw.Widget _infoBlock(String title, List<String> lines) => pw.Container(
        padding: const pw.EdgeInsets.all(13),
        decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey300), borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4))),
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Text(title, style: pw.TextStyle(color: const PdfColor.fromInt(0xFF0D47A1), fontWeight: pw.FontWeight.bold, fontSize: 10)),
          pw.SizedBox(height: 8),
          ...lines.map((line) => pw.Padding(padding: const pw.EdgeInsets.only(bottom: 4), child: pw.Text(line, style: const pw.TextStyle(fontSize: 10)))),
        ]),
      );

  static pw.Widget _cell(String text, {bool white = false, bool bold = false, pw.TextAlign align = pw.TextAlign.left}) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: pw.Text(text, textAlign: align, style: pw.TextStyle(color: white ? PdfColors.white : PdfColors.grey900, fontSize: 9, fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
      );

  static pw.Widget _total(String title, double value) => pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 4), child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text(title, style: const pw.TextStyle(fontSize: 10)), pw.Text(money(value), style: const pw.TextStyle(fontSize: 10))]));

  static pw.Widget _signature(String title, String caption) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.SizedBox(height: 35),
        pw.Container(height: 1, color: PdfColors.grey700),
        pw.SizedBox(height: 6),
        pw.Text(title, style: const pw.TextStyle(fontSize: 9)),
        if (caption.isNotEmpty) pw.Text(caption, style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600)),
      ]);
}
