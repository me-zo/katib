# كاتِب (Katib) — The Scribe ✍️

> *"O believers! When you contract a loan for a fixed period of time, commit it to writing."*
> — Quran, Surah Al-Baqarah (2:282)

A Flutter **waqf (صدقة جارية)** application for recording, witnessing, and managing loan/debt contracts — inspired by the divine guidance in Quran 2:282.

## 🕌 Purpose

This app serves as a digital **scribe (كاتِب)** that helps Muslims document their financial agreements with justice, transparency, and proper witnessing — exactly as commanded in the Quran.

## ✨ Planned Features

- 📝 **Contract Creation** — Record loans/debts with full details, fixed periods, and terms
- 👥 **Witness Management** — Invite and confirm witnesses for every contract
- 🛡️ **Guardian Support** — Allow representatives to act on behalf of incapable debtors
- 💰 **Payment Tracking** — Track installments and auto-settle when debt is paid
- 📄 **PDF Export** — Generate professional contract documents
- 🔔 **Reminders** — Never miss a payment due date
- 🌙 **Light & Dark Themes**
- 🌐 **English & Arabic** — Full localization with RTL support

## 🏗️ Architecture

This project follows **Clean Architecture** principles inspired by [mezo's architecture pattern](https://wes.ghe.com/mzeidan/e_invoice_qrcode_reader):

```
lib/
├── main.dart
├── app/                                # App-level config
│   ├── app.dart                        # MyApp root widget (MultiProvider + MaterialApp)
│   ├── app_theme/
│   │   └── themes.dart                 # Light & Dark Material 3 themes
│   └── localization/
│       ├── resources.dart              # Custom JSON-based LocalizationsDelegate
│       └── resources/
│           ├── en.json                 # English strings
│           └── ar.json                 # Arabic strings
├── core/                               # Shared cross-cutting concerns
│   ├── exports.dart                    # Barrel file
│   ├── common/
│   │   └── base_provider.dart          # BaseProvider with setBusy()/setIdle()
│   ├── dependency_registrar/
│   │   ├── dependencies.dart           # GetIt manual DI setup
│   │   └── feature_dependencies/       # Per-feature DI registration
│   ├── errors/
│   │   ├── errors.dart                 # Failure class + FailureActions enum
│   │   └── error_handler.dart          # ErrorHandler with dartz Either
│   ├── fixtures/                       # Constants (app keys, language/theme codes)
│   ├── helpers/                        # Utility functions
│   └── network/
│       └── connection_checker.dart     # Abstract + Impl connectivity check
├── data/                               # Data layer (global)
│   ├── database/
│   │   └── app_database.dart           # Drift database with tables
│   └── shared_preferences/
│       └── settings_notifier.dart      # ChangeNotifier for theme/locale
└── features/                           # Feature modules
    ├── route_generator.dart            # Custom onGenerateRoute routing
    ├── contract/                       # Contract data, domain & presentation layers
    ├── settings/
    │   └── presentation/
    │       └── screens/
    │           └── settings_page.dart  # Theme, locale & database reset
    └── home/
        └── presentation/
            ├── manager/
            │   └── home_provider.dart  # HomeProvider extends BaseProvider
            └── screens/
                ├── splash.dart         # Splash screen
                └── home_page.dart      # Home page
```

## 🛠️ Tech Stack

| Concern | Technology | Code Gen? |
|---------|-----------|-----------|
| **Framework** | Flutter | ❌ |
| **State Management** | `provider` + custom `BaseProvider` (setBusy/setIdle) | ❌ |
| **Settings** | `ChangeNotifier` + `SharedPreferences` | ❌ |
| **Local Database** | `drift` (SQLite via FFI) | ✅ Only codegen |
| **Backend** | `supabase_flutter` (Free Tier — minimal cloud) | ❌ |
| **DI** | `get_it` (manual registration, per-feature files) | ❌ |
| **Routing** | Custom `RouteGenerator` class (onGenerateRoute) | ❌ |
| **Localization** | Custom JSON delegate (en.json / ar.json) | ❌ |
| **Error Handling** | `dartz` (Either/Failure pattern) + `ErrorHandler` | ❌ |
| **Responsive** | `responsive_framework` | ❌ |

## 🚀 Getting Started

### Prerequisites
- Flutter SDK >= 3.22.0
- Dart SDK >= 3.4.0

### Setup
```bash
git clone https://wes.ghe.com/mzeidan/katib.git
cd katib
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

## 📋 Development Phases

### ✅ Phase 0 — Foundation (Complete)
- [x] Project structure following mezo's architecture pattern
- [x] `BaseProvider` with `setBusy()`/`setIdle()` (replaces Cubits)
- [x] `SettingsNotifier` for theme & locale switching
- [x] Manual `GetIt` DI with per-feature dependency files
- [x] Drift database setup with Contracts table
- [x] Custom JSON localization (English + Arabic)
- [x] Light & Dark Material 3 themes
- [x] Custom `RouteGenerator` routing
- [x] `ErrorHandler` with dartz Either pattern
- [x] Connectivity checker
- [x] Splash screen → Home page flow

### ✅ Phase 1 — Contract CRUD (Complete)
- [x] Create contract form (type, amount, currency, purpose, due date)
- [x] Lender & Borrower party fields
- [x] Contract list view
- [x] Contract detail view
- [x] Edit & delete contracts
- [x] Settings page (theme, locale, database reset)

### ⬜ Phase 2 — Witnesses & Parties
- [ ] Witness management per contract
- [ ] Guardian/representative support
- [ ] Party roles (lender, borrower, witness, guardian)

### ⬜ Phase 3 — Payments & Settlement
- [ ] Payment recording per contract
- [ ] Auto-settlement when debt is fully paid
- [ ] Payment history

### ⬜ Phase 4 — Polish & Export
- [ ] PDF export of contracts
- [ ] Payment reminders / notifications
- [ ] Supabase cloud sync (minimal)

## 🤝 Contributing

This is a **waqf project** — contributions are welcome and rewarded إن شاء الله.

## 📜 License

MIT License — free to use, modify, and distribute.

## 🤲 Waqf Notice

This application is developed as **waqf (وقف)** — an ongoing charity. It is free for everyone to use. May Allah accept it from all who contribute.