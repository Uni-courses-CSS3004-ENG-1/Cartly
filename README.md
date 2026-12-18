# Cartly

A calm, modern shopping app built with **Flutter** for the Mobile Development
final project (Variant 0, capstone defense).

Cartly sells 157 real products in 12 categories from the free
[DummyJSON](https://dummyjson.com) REST API: phones, laptops, audio, watches,
beauty, fashion, shoes, bags, sunglasses, sports, home and kitchen.

## Screenshots

| Home | Explore | Category | Product |
| --- | --- | --- | --- |
| <img src="docs/screenshots/01_home.png" width="200"> | <img src="docs/screenshots/02_explore_search.png" width="200"> | <img src="docs/screenshots/03_category.png" width="200"> | <img src="docs/screenshots/04_product.png" width="200"> |

| Cart | Checkout | Order placed | Receipt |
| --- | --- | --- | --- |
| <img src="docs/screenshots/05_cart.png" width="200"> | <img src="docs/screenshots/06_checkout.png" width="200"> | <img src="docs/screenshots/07_order_placed.png" width="200"> | <img src="docs/screenshots/08_receipt.png" width="200"> |

| Sign up | Account | Home (dark) | Product (dark) |
| --- | --- | --- | --- |
| <img src="docs/screenshots/09_sign_up.png" width="200"> | <img src="docs/screenshots/10_account.png" width="200"> | <img src="docs/screenshots/11_home_dark.png" width="200"> | <img src="docs/screenshots/12_product_dark.png" width="200"> |

Screenshots come from the live app on the iOS Simulator.

## Features

| Area | What it does |
| --- | --- |
| **Home** | Greeting, search box, *Deal of the day* with a countdown, a swipeable row of 12 categories, promo banner, recently viewed, top rated and best deals. Pull to refresh. |
| **Explore** | Live search with a 400 ms debounce, category chips, sorting (popular, price, discount). |
| **Product** | Photo carousel (`PageView`) with a **Hero** animation from the card, rating, stock, shipping/warranty/returns, quantity and *Add to cart*. |
| **Reviews** | Rating summary and review cards. *Write a review* with 1–5 stars and a comment; your reviews are saved on the device. |
| **Cart** | Quantity steppers, swipe to delete with Undo, totals. The Cart tab badge updates on every screen. |
| **Checkout** | **Map with your GPS location** (*Use my location* fills the address), tap the map to move the pin, Standard/Express delivery, order summary. Demo only: no payment is taken. |
| **Receipt** | Itemized receipt after every order (and from Orders): items, subtotal, delivery, total, address, arrival date and the delivery spot on a map. Copy as text. |
| **Orders & Saved** | Placed orders and saved (hearted) products. Both survive an app restart. |
| **Recently viewed** | The last 10 products you opened, on Home. Saved on the device. |
| **Promo codes** | `NARXOZ10` (10% off) and `FREESHIP` (free Express delivery) at checkout; the discount is shown on the receipt. |
| **Account** | Sign in / Create account, dark mode switch, orders, saved. |

## How it meets the rubric

| Rubric item | Where |
| --- | --- |
| Folders `models/ providers/ screens/ widgets/ services/` | `lib/` |
| 3+ screens with GoRouter, tabs keep their own stack | `lib/router.dart`, `lib/screens/shell_screen.dart` |
| No RenderFlex overflow | Flexible/FittedBox in `widgets/price_row.dart`, growing `widgets/deal_card.dart`, responsive grids |
| Hero + PageView carousel + Pull-to-Refresh | `widgets/product_card.dart`, `screens/product_screen.dart`, `screens/home_screen.dart` |
| Provider (`ChangeNotifier`) store | `lib/providers/` |
| Multi-screen sync (badge) | `CartProvider.count` → `ShellScreen` badge |
| `context.watch` in build, `context.read` in taps | e.g. `widgets/save_button.dart`, `widgets/quick_add_button.dart` |
| Live HTTP to a real REST API | `lib/services/api_service.dart` (`package:http`) |
| Safe `fromJson`: `(json['price'] as num).toDouble()` | `lib/models/product.dart` |
| Loading → Success → Error with Retry | `ProductsProvider.status`, `widgets/state_views.dart` |
| Theme pre-loaded before `runApp()` | `lib/main.dart`, `providers/theme_provider.dart` |
| Cart / saved / orders / catalog cached with `jsonEncode` | `lib/services/storage_service.dart` |
| Kill app & restart keeps state | `test/app_test.dart` → *kill & restart* |
| **Bonus:** encrypted Keychain/KeyStore | `services/secure_storage_service.dart` (`flutter_secure_storage`) |
| **Bonus:** deep link `narxoz://store/product/<id>` | `ios/Runner/Info.plist`, `/product/:id` route |
| **Bonus:** search with debounce | `screens/explore_screen.dart` |
| **Bonus:** custom app icon and splash | `flutter_launcher_icons`, `flutter_native_splash` |
| Extra: GPS + map + reverse geocoding | `services/location_service.dart` (`geolocator`, `geocoding`), `widgets/delivery_map.dart` (`flutter_map`, OpenStreetMap) |

## Project structure

```
lib/
├── main.dart              # load storage + Keychain token, then runApp
├── app.dart               # MultiProvider + MaterialApp.router
├── router.dart            # GoRouter: 5 tabs + product, category, checkout, auth…
├── models/                # Product (fromJson/toJson), CartItem, Order, ShopCategory
├── services/              # ApiService (http), StorageService (SharedPreferences),
│                          # SecureStorageService (Keychain), LocationService (GPS)
├── providers/             # Theme, Products, Cart, Saved, Orders, Account
├── screens/               # one file per screen
├── widgets/               # product card, price row, state views, deal card…
├── theme/app_theme.dart   # colors, fonts, light and dark themes
└── utils/format.dart      # money and dates
test/                      # models, providers and widget tests (26 tests)
```

## Run

```bash
flutter pub get
flutter run          # iOS Simulator, Android emulator or a phone
flutter test
```

On the iOS Simulator, set a GPS position before *Use my location*:

```bash
xcrun simctl location booted set 43.2353,76.9097   # Almaty
```

Try the deep link on the iOS Simulator while the app is installed:

```bash
xcrun simctl openurl booted "narxoz://store/product/123"
```

## Design

*Fresh Market* look: cream canvas, deep emerald brand color, peach for deals,
pastel category tiles and the **Bricolage Grotesque** display font
(SIL Open Font License, `assets/fonts/OFL.txt`). Light and dark mode.

Category art: 3D icons generated for Cartly plus real product photos from
DummyJSON. Product data and photos belong to DummyJSON's demo dataset.
