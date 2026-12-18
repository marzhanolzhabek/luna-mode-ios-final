import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luna_mode_final/services/contact_service.dart';
import 'package:luna_mode_final/services/pdf_export_service.dart';
import 'package:luna_mode_final/widgets/contact_footer.dart';
import 'package:luna_mode_final/models/cart_item.dart';
import 'package:luna_mode_final/models/product.dart';
import 'package:luna_mode_final/models/shop_order.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Export generates a real PDF document locally', () async {
    final product = Product.fromJson({'id': 1, 'title': 'Demo dress', 'price': 40, 'stock': 2});
    final order = ShopOrder(id: 'LM-123', createdAt: DateTime(2026, 12, 18),
      items: [CartItem(product, 2, variant: 'Size M')],
      details: const DeliveryDetails(name: 'Demo', phone: '000', city: 'Test', street: 'Test', house: '1'),
      method: 'Standard', payment: 'Demo', delivery: 5);
    final bytes = await PdfExportService.receipt(order);
    expect(bytes.length, greaterThan(1000));
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });

  test('WhatsApp URL is valid, with encoded message and configured number', () {
    final uri = ContactService.whatsappUri('Hello & help?');
    expect(uri.scheme, 'https');
    expect(uri.host, 'wa.me');
    expect(uri.path, '/${ContactService.phone}');
    expect(uri.queryParameters['text'], 'Hello & help?');
  });

  testWidgets('Contact footer and FAQ work on small and wide screens', (tester) async {
    addTearDown(() async { await tester.binding.setSurfaceSize(null); });
    for (final size in [const Size(320, 640), const Size(1280, 850)]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(const MaterialApp(home: Scaffold(
        body: SingleChildScrollView(padding: EdgeInsets.all(16), child: ContactFooter()),
      )));
      await tester.pumpAndSettle();
      expect(find.text('Write on WhatsApp'), findsOneWidget);
      await tester.ensureVisible(find.text('Help & FAQ'));
      await tester.tap(find.text('Help & FAQ'));
      await tester.pumpAndSettle();
      expect(find.text('Frequently asked questions'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
