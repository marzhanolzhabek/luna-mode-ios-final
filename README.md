<p align="center">
  <img src="assets/brand.png" alt="LUNA MODE logo" width="92">
</p>

<h1 align="center">LUNA MODE</h1>
<p align="center">Fashion discovery, shopping bag & delivery planner</p>
<p align="center">
  <a href="https://magenta-heliotrope-22648f.netlify.app/">Open live web demo</a>
</p>

## Overview

LUNA MODE is a Flutter fashion shopping application created for the iOS final project. It allows users to explore products from a live REST API, save favorite items, manage a shopping bag and complete a simulated checkout with delivery details.

The application also supports a responsive web interface for mobile and desktop browsers.

## Screenshots

Actual screenshots from the deployed web application.

| Explore | Product details |
| --- | --- |
| ![Explore screen](screenshots/explore.jpg) | ![Product details](screenshots/product.jpg) |
| **Shopping bag** | **Delivery and checkout** |
| ![Shopping bag](screenshots/bag.jpg) | ![Checkout](screenshots/checkout.jpg) |

## Features

- **Explore:** live fashion catalog, editorial banner, category filters, price and rating sorting, debounced search and pull-to-refresh.
- **Product details:** image carousel, description, API prices, stock, ratings, size selection and simulated color preferences.
- **Wishlist:** save favorite products with synchronized counts across screens.
- **Shopping bag:** add and remove items, change quantity, choose variants, calculate discounts, delivery charges and total.
- **Checkout:** validated contact and delivery fields, standard or express delivery and demo payment options.
- **Orders:** local order history, PDF receipts, simulated delivery tracking and WhatsApp support.
- **Style Match:** rule-based product recommendations using mood, budget and rating filters.
- **My space:** light/dark theme, wishlist and order statistics, private note.
- **Offline persistence:** saved preferences, cached product metadata, wishlist, shopping bag and orders.
- **Responsive UI:** adaptive navigation and product grids, Hero animations and PageView photo carousel.

This is an educational shopping simulation. Checkout, payments and delivery are not real transactions. Users should enter fictional delivery details; no card information is collected.

## Architecture

```text
lib/
├── main.dart             # App initialization and navigation
├── models/              # Product, CartItem, ShopOrder, DeliveryDetails
├── providers/           # Catalog, Shop and Theme providers
├── screens/             # Explore, details, wishlist, bag, checkout, orders
├── services/            # REST API, storage, PDF export and contact
└── widgets/             # Reusable cards, grids, banners and state panels
assets/                  # Branding and fonts
test/                    # Unit and widget tests
```

The project separates data models, UI, shared state and service logic. Dart null safety, typed models and const constructors support maintainable code.

## Technologies

| Technology | Purpose |
| --- | --- |
| Flutter / Dart | Cross-platform UI and application logic |
| Provider / ChangeNotifier | Centralized state and multi-screen synchronization |
| http | Asynchronous REST API requests |
| shared_preferences | Local JSON persistence and saved preferences |
| flutter_secure_storage | Native encrypted private note storage |
| app_links | Native product deep links |
| pdf / file_saver | Downloadable order receipts |
| url_launcher | WhatsApp support |
| flutter_launcher_icons / flutter_native_splash | Native app branding |

## REST API

Product data is supplied by the public [DummyJSON API](https://dummyjson.com/).

| Endpoint | Purpose |
| --- | --- |
| `GET /products?limit=0` | Fetch the product catalog |
| `GET /products/{id}` | Fetch a single product |

Base URL: `https://dummyjson.com`

The application filters products into fashion, beauty and accessory categories. HTTP requests use asynchronous Dart functions and the response is converted into typed Product objects with `Product.fromJson()`.

```dart
price: (json['price'] as num).toDouble(),
rating: (json['rating'] as num?)?.toDouble() ?? 0,
```

The network interface supports loading, success and error with Retry. Cached product metadata can remain visible offline, while new requests and remote product images require connectivity.

## State and local storage

CatalogProvider, ShopProvider and ThemeProvider extend ChangeNotifier. Widgets subscribe to state using `context.watch()` and trigger actions using `context.read()`.

The app initializes saved preferences before `runApp()`. Theme, wishlist, bag, order history and cached product metadata are persisted using SharedPreferences and JSON. The private note uses secure storage on supported native platforms.

## Getting started

Requirements: Flutter with Dart 3.12 or newer, Python 3 for the setup script, and Xcode for native iOS development.

Open the downloaded or cloned project folder in a terminal:

```bash
flutter pub get
flutter run -d web-server
```

Open the local address printed by Flutter. If the project does not contain web platform files, run `flutter create --platforms=web .` first.

### iOS

If the source repository does not contain generated iOS platform files, the setup script creates a separate configured Flutter project:

```bash
bash setup.sh
cd ../luna_mode_final
```

If the native platform is already configured, work in the existing project instead.

```bash
open -a Simulator
flutter devices
flutter run -d DEVICE_ID
```

Replace DEVICE_ID with an available iPhone simulator or device ID. The setup script generates platform configuration, native icons, splash screens and deep link settings. An installed compatible iOS simulator runtime is required for a simulator build.

### Build for web

```bash
flutter build web --release
```

The release output is generated in `build/web/`.

## Testing

```bash
flutter analyze
flutter test
```

The project includes tests for product parsing, checkout, export and responsive layouts. The web release is deployed; the live storefront, product selection, bag synchronization and checkout interface have been inspected. Full native iOS execution, force-quit/restart persistence and native deep linking still require verification on a device.

## Credits

Product data and catalog imagery are provided by [DummyJSON](https://dummyjson.com/). The bundled DejaVu font license is available in `assets/FONT_LICENSE.txt`.
