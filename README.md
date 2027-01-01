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
- 🖼️ **Agreement Proofs** — Attach images as evidence of the other party's agreement (planned)
- 📄 **PDF Export** — Generate loan contract documents with proof images and lock contract details after export (planned)
- 🔔 **Reminders** — Never miss a payment due date
- 🌙 **Light & Dark Themes**
- 🌐 **English & Arabic** — Full localization with RTL support

## 🏗️ Architecture

This project follows **Clean Architecture** principles inspired by [mezo's architecture pattern](https://wes.ghe.com/mzeidan/e_invoice_qrcode_reader):

```
lib/
├── main.dart                           # Initializes logging and dependency registration
├── app/                                # App-level config
│   ├── app.dart                        # Providers, MaterialApp, responsive layout, focus dismissal
│   ├── themes.dart                     # Light & Dark Material 3 themes
│   └── localization/
│       ├── resources.dart              # Custom JSON-based LocalizationsDelegate
│       └── resources/
│           ├── en.json                 # English strings
│           └── ar.json                 # Arabic strings
├── core/                               # Shared cross-cutting concerns
│   ├── common/
│   │   ├── base_provider.dart          # BaseProvider with setBusy()/setIdle()
│   │   └── widgets/
│   │       └── material_card.dart      # Shared theme-aware card with shadows, gradients, and images
│   ├── dependency_registrar/
│   │   ├── dependencies.dart           # GetIt manual DI setup
│   │   └── feature_dependencies/       # Per-feature DI registration
│   ├── errors/
│   │   ├── errors.dart                 # Failure class + FailureActions enum
│   │   └── error_handler.dart          # ErrorHandler with dartz Either
│   ├── fixtures/                       # Constants (app keys, language/theme codes)
│   ├── helpers/
│   │   ├── common_helper.dart          # Shared snackbar and date helpers
│   │   ├── logger.dart                 # Debug logging and categorized messages
│   │   └── validation_helper.dart      # Shared validation helpers
│   └── network/
│       └── connection_checker.dart     # Abstract + Impl connectivity check
├── data/                               # Data layer (global)
│   ├── database/
│   │   └── app_database.dart           # Shared Drift database: contracts, parties, contacts, payments
│   └── shared_preferences/
│       └── settings_notifier.dart      # ChangeNotifier for theme/locale
└── features/                           # Feature modules
    ├── route_generator.dart            # Custom onGenerateRoute routing
    ├── home/
    │   └── presentation/
    │       ├── home_provider.dart      # Provider lives at presentation root
    │       └── screens/
    │           ├── splash.dart         # Splash screen
    │           └── home_page.dart      # Dashboard (stats + feature cards) and navigation drawer
    ├── contract/
    │   ├── data/                       # Local source and repository implementation
    │   ├── domain/                     # Repository contracts and use cases
    │   └── presentation/
    │       ├── contract_provider.dart  # Provider lives at presentation root
    │       └── screens/
    │           ├── contract_parties_page.dart # Per-contract witnesses/guardians
    │           └── ...                 # Contract CRUD and detail screens
    ├── contacts/
    │   ├── data/
    │   │   ├── contacts_local_source.dart # Contact persistence and contract snapshot updates
    │   │   └── contacts_repository_impl.dart
    │   ├── domain/
    │   │   ├── contacts_repository.dart
    │   │   └── contacts_use_cases.dart
    │   └── presentation/
    │       ├── contacts_provider.dart
    │       ├── screens/
    │       │   └── contacts_page.dart      # Contacts directory, picker, and phone import
    │       └── widgets/
    │           └── contact_autocomplete_field.dart # Shared saved-contact suggestions
    ├── payments/
    │   ├── data/                       # Payment persistence and repository implementation
    │   ├── domain/                     # Payment repository contract and use cases
    │   └── presentation/
    │       ├── payments_provider.dart  # Payment history and contract ledger state
    │       └── screens/
    │           ├── payment_form_page.dart # Record payments against a contract balance
    │           └── payments_history_page.dart # All-contract transaction history
    └── settings/
        └── presentation/
            └── settings_page.dart      # Language and theme preferences
```

The diagram describes the current implementation; renaming `features/contract/`
to the loan-contract feature is planned for Phase 4. `MaterialCard` provides a
shared card style, while the app-level gesture handler dismisses focus on
background taps without requiring a custom scaffold on every screen.

Contacts are an independent feature with their own data, domain, and presentation
layers. Contract and party workflows reference contacts through IDs, while
contract persistence resolves typed names and creates missing contacts in the
same transaction as the submitted contract or party. The shared autocomplete
offers saved names without requiring a selection. Deleting a contract can
optionally remove its linked contacts from the shared directory; contract party
snapshots remain independent when a contact is deleted separately.

Payments are stored as independent ledger entries linked to a contract with a
cascading foreign key. The agreed contract amount remains immutable as the face
value; the paid and remaining amounts are derived from its payment ledger. A
transaction records each payment atomically, rejects overpayment, and updates
the contract lifecycle to active, overdue, or settled. Contract details show
the full ledger, while the home drawer provides a history across all contracts.
Agreement and payment dates can be backdated for historical migration.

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
| **Phone Contacts** | `flutter_contacts` native contact picker | ❌ |
| **Contact Management** | Dedicated contacts feature (CRUD, autocomplete, contract integration) | ❌ |

## 🚀 Getting Started

### Prerequisites
- Flutter SDK >= 3.22.0
- Dart SDK >= 3.4.0

### Setup
```bash
git clone https://github.com/me-zo/katib.git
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
- [x] Drift database setup with Contracts and ContractParties tables
- [x] Custom JSON localization (English + Arabic)
- [x] Light & Dark Material 3 themes
- [x] Custom `RouteGenerator` routing
- [x] `ErrorHandler` with dartz Either pattern
- [x] Connectivity checker
- [x] Splash screen → Home page flow

### ⬜ Phase 1 — Contract CRUD
- [x] Create contract form (type, amount, currency, purpose, due date)
- [x] Lender & Borrower party fields
- [x] Contract list view
- [x] Contract detail view
- [x] Edit & delete contracts

### ✅ Phase 2 — Witnesses & Parties
- [x] Witness management per contract
- [x] Guardian/representative support
- [x] Party roles (lender, borrower, witness, guardian)
- [x] Reusable lender/borrower contacts with optional phone contact import
- [x] Dedicated contacts CRUD feature with shared contact autocomplete
- [x] Automatically save newly typed contract and party names as contacts on submit
- [x] Optional deletion of contract-linked contacts when deleting a contract

### ✅ Phase 3 — Payments & Settlement
- [x] Dedicated payments feature (data/domain/presentation) with its own provider and DI registration
- [x] `Payments` Drift table linked to contracts by a cascading foreign key with a contract/date index (schema v4)
- [x] Payment recording per contract in a database transaction; rejects non-positive, non-finite, and overpaying amounts
- [x] Contract balances derived from the payment ledger (paid / remaining); contract amount stays the face value
- [x] Auto-settlement when fully paid; status recalculated (active/overdue/settled) on payment add, delete, and contract edit
- [x] Contract edits blocked from lowering the total below recorded payments
- [x] Payment history per contract (contract details) and across all contracts (transaction history screen)
- [x] Backdated agreement dates, due dates, and payment dates for migrating historical records (migration backfills agreement date)
- [x] Contract type logic: deferred contracts require a due date; immediate contracts have none (UI and persistence)
- [x] Guardians and witnesses added as many times as needed from the parties dialog; guardian field removed from the contract form
- [x] Compact contract details page (summary card, then plain information, parties, notes, and payments sections)
- [x] Notes field with three-line minimum that grows vertically
- [x] Home dashboard with contract overview stats and feature cards; drawer ordered Contracts, Contacts, History, Settings with descriptions
- [x] English and Arabic strings for all of the above

### ⬜ Phase 4 — Loan Contracts, Proofs & PDF Export
- [ ] Rename the contract feature to **loan contracts** throughout the app, including English and Arabic UI text and localization keys, and update the feature folder structure, files, identifiers, imports, and routing as appropriate. Preserve existing data during the transition.
- [ ] Add image proofs of the other party's agreement to the loan contract form, with persistent storage for multiple images per contract.
- [ ] Show proof images in a grid of preview cards on the loan contract details page, above the payments section, with a plus card to add more proofs before export.
- [ ] Apply a more rounded default text-field and input border style globally through the app theme, including forms throughout the app.
- [ ] Export loan contracts as PDFs, placing the attached proof images underneath the contract details.
- [ ] After a successful PDF export, persistently lock the loan contract's details, parties, and proofs against further modification; allow new payments to be added but prevent other changes, including deleting recorded payments. Enforce the lock in both the UI and data layer, including after an app restart; do not lock on a failed or cancelled export.
- [ ] Test proof uploads and persistence, PDF contents, the export lock, allowed payment additions, and blocked changes, including existing contracts and English/Arabic UI.

### ⬜ Phase 5 — Reminders & Cloud Sync
- [ ] Payment reminders / notifications
- [ ] Supabase cloud sync (minimal)

## 🤝 Contributing

This is a **waqf project** — contributions are welcome and rewarded إن شاء الله.

## 📜 License

MIT License — free to use, modify, and distribute.

## 🤲 Waqf Notice

This application is developed as **waqf (وقف)** — an ongoing charity. It is free for everyone to use. May Allah accept it from all who contribute.

## 📖 Quran 2:282

> يَٰٓأَيُّهَا ٱلَّذِينَ ءَامَنُوٓا۟ إِذَا تَدَايَنتُم بِدَيْنٍ إِلَىٰٓ أَجَلٍۢ مُّسَمًّۭى فَٱكْتُبُوهُ ۚ وَلْيَكْتُب بَّيْنَكُمْ كَاتِبٌۢ بِالْعَدْلِ ۚ وَلَا يَأْبَ كَاتِبٌ أَن يَكْتُبَ كَمَا عَلَّمَهُ ٱللَّهُ ۚ فَلْيَكْتُبْ وَلْيُمْلِلِ ٱلَّذِى عَلَيْهِ ٱلْحَقُّ وَلْيَتَّقِ ٱللَّهَ رَبَّهُۥ وَلَا يَبْخَسْ مِنْهُ شَيْـًۭٔا ۚ فَإِن كَانَ ٱلَّذِى عَلَيْهِ ٱلْحَقُّ سَفِيهًا أَوْ ضَعِيفًا أَوْ لَا يَسْتَطِيعُ أَن يُمِلَّ هُوَ فَلْيُمْلِلْ وَلِيُّهُۥ بِالْعَدْلِ ۚ وَٱسْتَشْهَدُوا۟ شَهِيدَيْنِ مِن رِّجَالِكُمْ ۖ فَإِن لَّمْ يَكُونَا رَجُلَيْنِ فَرَجُلٌۭ وَٱمْرَأَتَانِ مِمَّن تَرْضَوْنَ مِنَ ٱلشُّهَدَآءِ أَن تَضِلَّ إِحْدَىٰهُمَا فَتُذَكِّرَ إِحْدَىٰهُمَا ٱلْأُخْرَىٰ ۚ وَلَا يَأْبَ ٱلشُّهَدَآءُ إِذَا مَا دُعُوا۟ ۚ وَلَا تَسْـَٔمُوٓا۟ أَن تَكْتُبُوهُ صَغِيرًا أَوْ كَبِيرًا إِلَىٰٓ أَجَلِهِۦ ۚ ذَٰلِكُمْ أَقْسَطُ عِندَ ٱللَّهِ وَأَقْوَمُ لِلشَّهَٰدَةِ وَأَدْنَىٰٓ أَلَّا تَرْتَابُوٓا۟ ۖ إِلَّآ أَن تَكُونَ تِجَٰرَةً حَاضِرَةًۭ تُدِيرُونَهَا بَيْنَكُمْ فَلَيْسَ عَلَيْكُمْ جُنَاحٌ أَلَّا تَكْتُبُوهَا ۗ وَأَشْهِدُوٓا۟ إِذَا تَبَايَعْتُمْ ۚ وَلَا يُضَآرَّ كَاتِبٌۭ وَلَا شَهِيدٌۭ ۚ وَإِن تَفْعَلُوا۟ فَإِنَّهُۥ فُسُوقٌۢ بِكُمْ ۗ وَٱتَّقُوا۟ ٱللَّهَ ۖ وَيُعَلِّمُكُمُ ٱللَّهُ ۗ وَٱللَّهُ بِكُلِّ شَىْءٍ عَلِيمٌۭ

**Sahih International:** “O believers! When you contract a loan for a fixed period of time, commit it to writing. Let the scribe maintain justice between the parties. The scribe should not refuse to write as Allah has taught them to write. They will write what the debtor dictates, bearing Allah in mind and not defrauding the debt. If the debtor is incompetent, weak, or unable to dictate, let their guardian dictate for them with justice. Call upon two of your men to witness. If two men cannot be found, then one man and two women of your choice will witness—so if one of the women forgets the other may remind her. The witnesses must not refuse when they are summoned. You must not be against writing ˹contracts˺ for a fixed period—whether the sum is small or great. This is more just ˹for you˺ in the sight of Allah, and more convenient to establish evidence and remove doubts. However, if you conduct an immediate transaction among yourselves, then there is no need for you to record it, but call upon witnesses when a deal is finalized. Let no harm come to the scribe or witnesses. If you do, then you have gravely exceeded ˹your limits˺. Be mindful of Allah, for Allah ˹is the One Who˺ teaches you. And Allah has ˹perfect˺ knowledge of all things.” - [quran.com/al-baqarah/282](https://quran.com/al-baqarah/282).
