# PeraPal

A simple budget tracker for students (PC16 Milestone 3).

## Setup (new folder)
1. Extract this zip into a NEW empty folder (for example `perapal`).
2. Open a terminal inside that folder and run:
   flutter create .
   flutter pub get
   flutter run -d chrome
3. Delete `test/widget_test.dart` if `flutter create` generated it (it refers to the default MyApp).

## Setup (existing project)
Replace your `lib/` folder with this one, then run:
   flutter pub add provider shared_preferences

## Folder structure
- lib/main.dart            app entry, routes
- lib/models/              data classes (Wallet, Txn, Category)
- lib/providers/           state + saving data (FinanceProvider)
- lib/theme/               colors and ThemeData  (the "CSS" of the app)
- lib/utils/               formatting helpers (pesos, dates)
- lib/widgets/             reusable UI pieces
- lib/screens/             full screens (layout only)
