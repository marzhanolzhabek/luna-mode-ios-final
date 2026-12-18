# LUNA MODE · 3-minute defense (simple English)

Hello. My project is LUNA MODE, a fashion shopping app built with Flutter. The user can explore fashion products from DummyJSON, search and filter them, and open product details. The app shows Loading, Success and Error with a Retry action.

I open a product. I can swipe the photos, choose a demo size, add it to the bag and save it in the wishlist. The badge updates automatically because ShopProvider extends ChangeNotifier and calls notifyListeners(). All screens use the same global state.

Next, I open the shopping bag. I can change the quantity, see the subtotal and continue to checkout. I enter a fictional name, phone number and delivery address. I select Standard or Express delivery and a demo payment method. The application validates required fields, calculates the total and saves the order. No real payment or delivery takes place.

In My space, I can open order history, view the receipt, and simulate delivery status changes. The bag and orders are saved together as JSON. I also save the wishlist, theme and cached catalog. I will now close the app completely and reopen it to check persistence.

The app includes responsive layouts, Hero animation, PageView, Pull-to-Refresh, debounce, deep links, custom icon/splash and encrypted private notes.

## Code defense
- `main.dart`: initialize Flutter, load SharedPreferences, create global providers, runApp.
- `models/product.dart`: num.toDouble accepts integer and decimal API prices; optional data uses default values.
- `models/cart_item.dart`: size variant and quantity; toJson/fromJson.
- `models/shop_order.dart`: model for demo order, address, shipping cost and status.
- `providers/shop_provider.dart`: notifyListeners(), unmodifiable getters, stock guard, checkout saves bag/order snapshot, status updates.
- `screens/detail_screen.dart` and `screens/shell_screen.dart`: read in click handlers, watch in build.
- `services/api_service.dart` + `providers/catalog_provider.dart`: async GET, 15-second timeout, non-200 throws, provider catches error, Retry calls load again.
- `services/storage_service.dart`: JSON checkout snapshot, preferences theme and catalog; why no real personal or card data should be entered.
- `screens/checkout_screen.dart`: Form + validators, demo shipping/payment, order confirmation.
- `screens/orders_screen.dart`: persisted receipt and simulated tracking.

## Likely questions
- Why Provider? It shares data across screens and updates listeners.
- Why immutability? New lists and unmodifiable getters stop external changes that bypass notification.
- Why read, not watch? read calls the provider without subscribing; watch rebuilds UI when state changes.
- What happens when internet is off? Error and Retry; cached metadata remains, images may need internet.
- Why SharedPreferences? Small data and settings. Encode JSON to store structured objects.
- Why not real payment? This is a student demo with no payment backend.
- What is Style Match? Rule-based category, budget and rating matching.
- How is delivery calculated? Standard is $5, free at $100; Express is $12.
- Why load theme before runApp? The first screen opens immediately with the saved theme.
- What is debounce? Timer waits 350 ms after typing pauses before filtering locally.
- What is a deep link? A URL that opens a specific product.
- Where are private notes stored? Native Keychain/KeyStore-backed secure storage, not ordinary preferences.

Show real device results, screenshots and test results, not unverified claims.


## V4 additional questions

**How do you export a document?** The PDF service creates a typed document from the saved model using the pdf package, bundled fonts and no network request. file_saver starts a browser download or the native save picker. The button shows progress and handles errors.

**How does the WhatsApp button work?** contact_service.dart safely builds an HTTPS wa.me URI with an encoded message. url_launcher opens WhatsApp and the user decides whether to send. The message includes a reference only, not contact or delivery details.

**What happens offline?** PDF export uses only saved model data and a bundled font; it works without the API. WhatsApp requires an internet connection and the user handles sending in WhatsApp.
