import 'dart:typed_data';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/shop_order.dart';


class PdfExportService {
  static const _accent = PdfColor(0.46, 0.22, 0.30);

  static Future<pw.Document> _document() async {
    final regular = pw.Font.ttf(await rootBundle.load('assets/DejaVuSans.ttf'));
    final bold = pw.Font.ttf(await rootBundle.load('assets/DejaVuSans-Bold.ttf'));
    return pw.Document(theme: pw.ThemeData.withFont(base: regular, bold: bold));
  }

  static pw.Widget _field(String label, String value) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 12),
    child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
      pw.Text(label, style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
      pw.SizedBox(height: 3),
      pw.Text(value, style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
    ]),
  );

  static pw.Widget _header(String subtitle) => pw.Container(
    padding: const pw.EdgeInsets.all(22),
    decoration: pw.BoxDecoration(color: _accent, borderRadius: pw.BorderRadius.circular(14)),
    child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
      pw.Text('LUNA MODE', style: pw.TextStyle(color: PdfColors.white,
        fontWeight: pw.FontWeight.bold, fontSize: 24)),
      pw.SizedBox(height: 7),
      pw.Text(subtitle, style: const pw.TextStyle(color: PdfColors.white, fontSize: 12)),
    ]),
  );

  static Future<bool> save(Uint8List bytes, String name) async {
    final safeName = name.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    if (kIsWeb) {
      await FileSaver.instance.saveFile(name: safeName, bytes: bytes,
        fileExtension: 'pdf', mimeType: MimeType.pdf);
      return true;
    }
    final path = await FileSaver.instance.saveAs(name: safeName, bytes: bytes,
      fileExtension: 'pdf', mimeType: MimeType.pdf);
    return path != null && path.isNotEmpty;
  }

  static Future<Uint8List> receipt(ShopOrder order) async {
    final doc = await _document();
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      footer: (context) => pw.Text('Student demo | Page ${context.pageNumber} of ${context.pagesCount}',
        style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
      build: (_) => [
        _header('ORDER RECEIPT / DEMO'),
        pw.SizedBox(height: 20),
        _field('ORDER NUMBER', order.id),
        _field('DATE', order.createdAt.toLocal().toString().split('.').first),
        _field('STATUS', order.status),
        pw.Divider(),
        pw.Text('ITEMS', style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 10),
        ...order.items.map((item) => pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 7),
          child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Expanded(child: pw.Text('${item.product.title} x ${item.quantity}'
              '${item.variant.isEmpty ? '' : ' / ${item.variant}'}')),
            pw.SizedBox(width: 12),
            pw.Text('USD ${item.total.toStringAsFixed(2)}'),
          ]))),
        pw.Divider(),
        _field('SUBTOTAL', 'USD ${order.subtotal.toStringAsFixed(2)}'),
        _field('DELIVERY', 'USD ${order.delivery.toStringAsFixed(2)}'),
        _field('TOTAL', 'USD ${order.total.toStringAsFixed(2)}'),
        pw.Divider(),
        _field('DELIVERY METHOD', order.method),
        _field('PAYMENT METHOD (DEMO)', order.payment),
        pw.SizedBox(height: 12),
        pw.Text('No real payment or shipment. Contact details are not included in this receipt.',
          style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
      ],
    ));
    return doc.save();
  }
}
