import 'package:url_launcher/url_launcher.dart';
class ContactService {
  static const phone = '77474980669';
  static const displayPhone = '+7 747 498 06 69';


  static Uri whatsappUri(String message) =>
    Uri.https('wa.me', '/$phone', {'text': message});

  static Future<bool> openWhatsApp(String message) =>
    launchUrl(whatsappUri(message), mode: LaunchMode.externalApplication);
}
