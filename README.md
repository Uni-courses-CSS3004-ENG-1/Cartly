# Cartly

A store-style shopping app in Flutter: home with deal banners and "Top picks",
search with filters and sorting, product pages, cart, checkout and wishlist.
Product photos and data come from the free [DummyJSON](https://dummyjson.com) demo API.
Cart, wishlist, name and theme are saved on the device with
[`shared_preferences`](https://pub.dev/packages/shared_preferences).

Labs live inside the app under **Account → Labs**:
- **Lab 11**: Offline-First Notes & Settings Vault
- **Lab 12**: Auth & Shopping Cart with BLoC
- **Lab 13**: Geotagged Photo Diary (camera, gallery, GPS)

## Run

```bash
flutter pub get
flutter run
flutter test
```

## Project structure

```
lib/
├── main.dart                       # ensureInitialized → load storage → runApp
├── theme/app_theme.dart            # colors, light/dark ThemeData, header styles
├── services/storage_service.dart   # all SharedPreferences keys + read/write
├── shop/                           # the Cartly store
│   ├── app_state.dart              # cart, wishlist, orders, name, dark mode
│   ├── main_shell.dart             # bottom tabs: Home, Explore, Cart, Account
│   ├── data/catalog.dart           # products
│   ├── models/product.dart         # Product, categories, price helpers
│   ├── pages/                      # home, explore, product, cart, checkout, account…
│   └── widgets/                    # product card, price, stars, badges…
└── labs/
    ├── labs_page.dart              # Labs list (Account → Labs)
    ├── lab11/                      # Lab 11: Notes & Settings Vault
    │   ├── models/note_item.dart     # NoteItem + toJson() / fromJson()
    │   ├── screens/home_screen.dart  # username, Dark Mode, notes CRUD
    │   └── widgets/note_tile.dart    # checkbox, delete, swipe to delete
    ├── lab12/                      # Lab 12: Auth & Cart with BLoC
    │   ├── auth/                     # AuthCubit + AuthState
    │   ├── cart/                     # CartBloc + CartEvent + CartState
    │   └── screens/                  # login, catalog, cart
    └── lab13/                      # Lab 13: Geotagged Photo Diary
        ├── models/                   # DiaryEntry + formatters
        ├── services/                 # GPS + permission checks, diary storage
        ├── widgets/                  # photo preview, location card, diary tile
        └── screens/                  # photo diary screen

test/
├── helpers.dart                    # phone screen size, open a lab from Account → Labs
├── lab11/                          # Lab 11 tests
├── lab12/                          # Lab 12 tests
├── lab13/                          # Lab 13 tests (fake GPS)
└── shop/                           # store tests
```

# Lab 11: Offline-First Notes & Settings Vault

## Theme persistence (no flicker)

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();   // plugins work before runApp
  final storage = await StorageService.init(); // SharedPreferences.getInstance()
  runApp(VaultApp(storage: storage));
}
```

`VaultApp` reads `storage.loadDarkMode()` (`getBool('app_theme_dark_mode') ?? false`)
**synchronously** when it is created, so the first frame `MaterialApp` draws already
has the right `themeMode`. If we loaded it in `initState` with `await`, the app would
draw one light frame first and then jump to dark: that is the white flash.

When the switch changes: `setState` (UI updates at once) → `setBool` (written to disk).

## Username persistence

| Action | Call |
|---|---|
| Save button | `prefs.setString('user_display_name', name)` |
| App launch | `prefs.getString('user_display_name') ?? 'Guest User'` |

The saved name shows up in the "Welcome back" header and is pre-filled in the text field.

## Notes list with JSON

`SharedPreferences` can only store simple types, so the whole `List<NoteItem>` is
stored as **one JSON string** under `saved_notes_list`.

```
Save:  List<NoteItem> → .map(toJson) → List<Map> → jsonEncode → String → setString
Load:  getString → String → jsonDecode → List<dynamic> → .map(fromJson) → List<NoteItem>
```

| Action | What happens |
|---|---|
| **Add** | `_notes.insert(0, note)` (newest on top) → `saveNotes` |
| **Toggle** | checkbox (or tap the row) → `copyWith(isCompleted: !done)` → `saveNotes` |
| **Delete** | 🗑 button or swipe left → `removeAt` → `saveNotes` right away (SnackBar has **UNDO**) |

If the stored string is broken, `loadNotes()` catches the error and returns an empty
list, so the app still opens.

## Cold Restart Test (defense)

1. `flutter run` on the simulator, then open **Account → Labs → Lab 11**.
2. Add 2 notes, tick one, type a name and tap **Save**, turn on **Dark Mode**.
3. Kill the process: **Cmd+Shift+H** twice → swipe the app up in the app switcher
   (or press `q` in the `flutter run` terminal).
4. Tap the app icon again. It opens **dark from the very first frame**. Open Lab 11
   again: the name is in the header and both notes are there (with their checkbox state).

`test/cold_restart_test.dart` does the same in code: it throws away the widget tree and
builds a new app from what is on disk.

## Defense Q&A: SharedPreferences vs Keychain / KeyStore

| | SharedPreferences | Keychain (iOS) / KeyStore (Android) |
|---|---|---|
| Stored as | Plain text: `NSUserDefaults` .plist on iOS, XML file on Android | Encrypted by the OS, keys can be hardware-backed |
| Good for | Theme, username, small caches, these notes | Passwords, auth tokens, API keys, card data |
| Risk | Readable from a backup, a jailbroken/rooted phone, or a debug build | Hard to read even with file access |
| Flutter package | `shared_preferences` | `flutter_secure_storage` |

**Rule:** if leaking it would hurt the user, it goes into the Keychain/KeyStore, not
SharedPreferences.

Other quick answers:
- **Why `ensureInitialized()`?** `SharedPreferences.getInstance()` talks to native code
  through a platform channel. The channel needs the Flutter binding, and `runApp()`
  normally creates it. We call the plugin *before* `runApp()`, so we create it ourselves.
- **Why load the theme in `main()`?** So the first frame already knows the theme. Loading
  it later with `await` in `initState` draws one light frame first: the white flash.
- **Why `??`?** On the first launch the key does not exist and `getBool`/`getString`
  return `null`. `?? false` / `?? 'Guest User'` give a safe default.
- **Limits:** SharedPreferences is for small data. For big or queryable data use SQLite
  (`sqflite`), `drift` or Hive.

# Lab 12: Auth & Shopping Cart with BLoC

Open it with **Account → Labs → Lab 12**. Demo account: `student@narxoz.kz` / `123456`
(or tap **Fill demo account**).

Packages: `flutter_bloc: ^8.1.3`, `equatable: ^2.0.5`.

```
lib/labs/lab12/
├── auth/auth_state.dart      # AuthInitial, AuthLoading, AuthSuccess(username, email), AuthError(message)
├── auth/auth_cubit.dart      # login(email, password): Loading → 2 s delay → Success / Error
├── cart/cart_event.dart      # AddProductEvent, RemoveProductEvent, ClearCartEvent
├── cart/cart_state.dart      # CartItem + CartState(items, totalPrice, count)
├── cart/cart_bloc.dart       # on<Event> handlers
└── screens/                  # login_screen, catalog_screen, cart_screen
```

`AuthCubit` and `CartBloc` are created once in `main.dart` with `MultiBlocProvider`,
above `MaterialApp`, so every route (login, catalog, cart) reads the **same** instances.

| Screen | BLoC widget | What it does |
|---|---|---|
| Login | `BlocConsumer<AuthCubit, AuthState>` | **listener**: red floating SnackBar on `AuthError`, go to Catalog on `AuthSuccess`. **builder**: spinner instead of the button on `AuthLoading` |
| Catalog | `BlocBuilder<CartBloc, CartState>` | "Add" sends `AddProductEvent`; AppBar cart **badge** shows `count` live |
| Cart | `BlocBuilder<CartBloc, CartState>` | 🗑 sends `RemoveProductEvent(id)`, **Clear All** sends `ClearCartEvent`, shows `totalPrice` |

## Defense Q&A

- **BlocListener vs BlocBuilder?** `BlocBuilder` rebuilds widgets when the state changes
  (it draws UI). `BlocListener` runs code **once per state change** and draws nothing:
  SnackBars, navigation, dialogs. `BlocConsumer` = both in one widget.
- **Why not show the SnackBar in the builder?** `build` can run many times (rotation,
  theme change, parent rebuild), so the SnackBar or navigation would repeat. The listener
  runs only when the state actually changes.
- **What does Equatable do?** It compares objects by their **values** (`props`) instead of
  by memory address. Bloc skips an `emit` when the new state `==` the old one, so equal
  states do not cause useless rebuilds, and tests can write
  `expect(state, const AuthError('...'))`.
- **Why are states immutable?** A state is a snapshot. We never change it, we `emit` a new
  one (`CartState([...items])`). If we changed the old list in place, old and new state
  would be the same object and the UI would not update.
- **Cubit vs Bloc?** Cubit: call methods (`login()`) → `emit`. Bloc: `add` events →
  `on<Event>` handlers → `emit`. Bloc is more code but every change has a named event,
  which is easier to trace and test.

# Lab 13: Geotagged Photo Diary

Open it with **Account → Labs → Lab 13**.

Packages: `image_picker` (camera + gallery), `geolocator` (GPS + location permission),
`path_provider` (where the photos are kept).

## Permissions

| Platform | File | Keys |
|---|---|---|
| Android | `android/app/src/main/AndroidManifest.xml` | `CAMERA`, `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, `READ_MEDIA_IMAGES` |
| iOS | `ios/Runner/Info.plist` | `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`, `NSLocationWhenInUseUsageDescription` |

Runtime guard in `lib/labs/lab13/services/location_service.dart`:

```
GPS off?            → SnackBar "Turn on"  → Geolocator.openLocationSettings()
checkPermission()   → denied?  → requestPermission()
still denied        → SnackBar "Location permission was denied."
deniedForever       → SnackBar "Settings" → Geolocator.openAppSettings()
OK                  → getCurrentPosition(LocationSettings(accuracy: LocationAccuracy.high))
```

`desiredAccuracy: LocationAccuracy.high` from the task is deprecated in geolocator 14;
`LocationSettings(accuracy: LocationAccuracy.high)` is the same thing in the new form.

## Flow

1. **Take Photo** (`ImageSource.camera`) or **Gallery** (`ImageSource.gallery`), with
   `imageQuality: 80, maxWidth: 1080`. Preview with `Image.file` in a rounded `ClipRRect`.
2. GPS is fetched **automatically** after a photo (or with **Fetch Current GPS Location**).
   A spinner shows while waiting; then latitude, longitude, accuracy (± m), altitude, time.
3. Type a caption → **Save Entry**. The photo is copied into the app's documents folder and
   the entry list is saved as JSON in SharedPreferences, so the diary survives a restart.
4. Entries show a thumbnail, caption, `43.2389° N, 76.8897° E` and the time. Swipe left to delete.

**Simulator:** it has no GPS chip. Set a location in **Simulator → Features → Location**
(or `xcrun simctl location booted set 43.238949,76.889709`). The simulator has no camera
either: use **Gallery** there and the camera on a real phone.

## Defense Q&A

- **Why is `NSCameraUsageDescription` mandatory on iOS?** iOS shows this text in the
  permission popup so the user knows *why* the app wants the camera. If the key is missing,
  iOS **kills the app immediately** the moment it touches the camera (privacy crash), and
  App Store review rejects the app. Same for the photo library and location keys.
- **What happens when the user picks "Don't ask again" on Android?** The system stops showing
  the popup. Any new request returns "denied" right away (`LocationPermission.deniedForever`).
  The app cannot ask again; it can only explain and open the app's Settings page
  (`Geolocator.openAppSettings()`) so the user turns the permission on by hand.
- **Why `imageQuality: 80, maxWidth: 1080`?** A phone photo can be 5–10 MB at 4000 px.
  This makes it a few hundred KB, which is plenty for a screen, and saves memory and storage.
- **Why copy the photo instead of saving its path?** The picker gives a temporary file that
  the OS can delete. We copy it to the documents folder and store only the **file name**,
  because on iOS the app folder path changes after updates.
