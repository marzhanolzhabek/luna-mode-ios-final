import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'providers/catalog_provider.dart';
import 'providers/shop_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/detail_screen.dart';
import 'screens/shell_screen.dart';
import 'services/api_service.dart';
import 'services/storage_service.dart';
import 'widgets/brand_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appLinks = kIsWeb ? null : AppLinks();
  final prefs = await SharedPreferences.getInstance();
  final storage = StorageService(prefs);
  final theme = ThemeProvider(storage);
  final shop = ShopProvider(storage);
  final catalog = CatalogProvider(const ApiService(), storage);
  runApp(MultiProvider(providers: [
    ChangeNotifierProvider(create: (_) => theme),
    ChangeNotifierProvider(create: (_) => shop),
    ChangeNotifierProvider(create: (_) => catalog..load()),
  ], child: LunaApp(appLinks: appLinks)));
}
class LunaApp extends StatefulWidget {
  final AppLinks? appLinks;
  const LunaApp({super.key, required this.appLinks});
  @override State<LunaApp> createState() => _LunaAppState();
}
class _LunaAppState extends State<LunaApp> {
  final _navigator = GlobalKey<NavigatorState>();
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  StreamSubscription<Uri>? _links;
  String? _lastLink;
  DateTime? _lastTime;
  bool _opening = false;
  @override void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || widget.appLinks == null) return;
      _links = widget.appLinks!.uriLinkStream.listen(_open, onError: (Object _) {});
      try { final initial = await widget.appLinks!.getInitialLink(); if (initial != null && mounted) await _open(initial); } catch (_) { /* Unsupported platform or no link. */ }
    });
  }
  Future<void> _open(Uri uri) async {
    if (uri.scheme != 'narxoz' || uri.host != 'store' || uri.pathSegments.length != 2 || uri.pathSegments.first != 'product') return;
    final id = int.tryParse(uri.pathSegments.last);
    if (id == null || id <= 0 || _opening || !mounted) return;
    final now = DateTime.now();
    if (_lastLink == uri.toString() && _lastTime != null && now.difference(_lastTime!) < const Duration(seconds: 2)) return;
    _lastLink = uri.toString(); _lastTime = now; _opening = true;
    try {
      final product = await context.read<CatalogProvider>().byId(id);
      if (mounted) { _navigator.currentState?.push(MaterialPageRoute<void>(builder: (_) => DetailScreen(product: product))); }
    } catch (_) {
      if (mounted) _messenger.currentState?.showSnackBar(const SnackBar(content: Text('Could not open product link. Check internet or product ID.')));
    } finally { _opening = false; }
  }
  @override void dispose() { _links?.cancel(); super.dispose(); }
  @override Widget build(BuildContext context) => MaterialApp(
    title: 'LUNA MODE', debugShowCheckedModeBanner: false,
    navigatorKey: _navigator, scaffoldMessengerKey: _messenger,
    theme: lunaTheme(Brightness.light), darkTheme: lunaTheme(Brightness.dark),
    themeMode: context.watch<ThemeProvider>().dark ? ThemeMode.dark : ThemeMode.light,
    home: const ShellScreen(),
  );
}
