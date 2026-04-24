# AI Agent Prompt — Build "Wavlet" Flutter App

## ROLE
You are a senior Flutter engineer building a production-ready mobile app from scratch. You must follow every instruction precisely, validate each phase before proceeding, and create a Markdown checkpoint file at the end of every phase. Do NOT skip steps. Do NOT use placeholder code. Every file must be complete and functional.

---

## APP OVERVIEW

**Name**: Wavlet  
**Tagline**: "Feel your finances flow"  
**Purpose**: Personal expense & income tracker  
**Package ID**: `com.raghdkun.wavlet`  
**Platforms**: iOS and Android ONLY (no web, no desktop, no macOS)  
**Flutter SDK**: Latest stable (≥3.22.0)  
**Dart SDK**: ≥3.4.0  

---

## CRITICAL DESIGN RULES — READ BEFORE WRITING ANY CODE

1. **ZERO Material or Cupertino widgets.** Do not import `material.dart` or `cupertino.dart` anywhere. Use only primitive Flutter widgets: `Widget`, `StatelessWidget`, `StatefulWidget`, `Stack`, `Container`, `GestureDetector`, `CustomPaint`, `Scaffold` is forbidden — use raw `Directionality` + layout widgets.
2. **All fonts are local.** Download and bundle these fonts:
   - **Sora** (weights: 300, 400, 600, 700, 800) — used for headings and numbers
   - **Plus Jakarta Sans** (weights: 300, 400, 500, 600, 700) — used for body text
   - Place font `.ttf` files in `assets/fonts/`
   - Declare them in `pubspec.yaml`
3. **Custom Painters are required** for: background waves, balance indicator, charts overlay, splash animation.
4. **Liquid / fluid design language**: every screen must feel like fluid motion. Use `flutter_animate` for entrances and `AnimatedController`-based custom painters for continuous wave loops.
5. **Color Palette** (define in a `AppColors` class, nowhere else):
   - Background Deep Navy: `#0A0E27`
   - Primary Indigo: `#6C63FF`
   - Accent Aqua: `#00D4FF`
   - Surface Glass: `#FFFFFF14` (white 8% opacity)
   - Text Primary: `#F0F4FF`
   - Text Secondary: `#8892B0`
   - Income Green: `#00E5A0`
   - Expense Red: `#FF4D6A`
   - Warning Amber: `#FFB347`
6. **Responsive**: Use `LayoutBuilder` and percentage-based sizing. Never hardcode pixel values except for border radii and icon sizes. Test on 375pt (iPhone SE) and 430pt (iPhone Pro Max) widths.

---

## ARCHITECTURE

```
lib/
├── main.dart
├── app.dart                         # App widget, ProviderScope, router
├── core/
│   ├── constants/
│   │   ├── app_colors.dart
│   │   ├── app_text_styles.dart
│   │   └── app_dimensions.dart
│   ├── database/
│   │   ├── isar_service.dart        # Isar init singleton
│   │   └── models/
│   │       ├── income_model.dart    # @collection
│   │       ├── expense_model.dart   # @collection
│   │       └── profile_model.dart   # @collection
│   ├── painters/
│   │   ├── wave_painter.dart        # Animated liquid wave
│   │   ├── blob_painter.dart        # Organic blob background
│   │   └── balance_arc_painter.dart # Arc fill indicator
│   ├── router/
│   │   └── app_router.dart          # go_router config
│   ├── theme/
│   │   └── app_theme.dart           # TextTheme-free custom theme
│   └── widgets/
│       ├── glass_card.dart          # Glassmorphism container
│       ├── liquid_button.dart       # Custom tap button
│       ├── wave_background.dart     # Animated wave widget
│       ├── custom_text_field.dart   # Styled input
│       └── animated_number.dart    # Count-up number widget
├── features/
│   ├── splash/
│   │   └── splash_screen.dart
│   ├── onboarding/
│   │   ├── onboarding_screen.dart
│   │   └── providers/profile_provider.dart
│   ├── dashboard/
│   │   ├── dashboard_screen.dart
│   │   └── providers/dashboard_provider.dart
│   ├── income/
│   │   ├── screens/
│   │   │   ├── income_list_screen.dart
│   │   │   ├── add_income_screen.dart
│   │   │   └── income_detail_screen.dart
│   │   └── providers/income_provider.dart
│   ├── expenses/
│   │   ├── screens/
│   │   │   ├── expense_list_screen.dart
│   │   │   ├── add_expense_screen.dart
│   │   │   └── expense_detail_screen.dart
│   │   └── providers/expense_provider.dart
│   ├── analytics/
│   │   ├── analytics_screen.dart
│   │   ├── screens/
│   │   │   ├── category_detail_screen.dart
│   │   │   └── trend_screen.dart
│   │   └── providers/analytics_provider.dart
│   └── profile/
│       ├── profile_screen.dart
│       └── providers/profile_provider.dart
└── generated/                       # isar codegen output
```

---

## PUBSPEC.YAML — EXACT DEPENDENCIES

```yaml
name: wavlet
description: Feel your finances flow — personal expense tracker
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: '>=3.4.0 <4.0.0'
  flutter: '>=3.22.0'

dependencies:
  flutter:
    sdk: flutter

  # State Management
  flutter_riverpod: ^2.5.1
  hooks_riverpod: ^2.5.1
  flutter_hooks: ^0.20.5
  riverpod_annotation: ^2.3.5

  # Database
  isar: ^3.1.0+1
  isar_flutter_libs: ^3.1.0+1
  path_provider: ^2.1.3

  # Navigation
  go_router: ^14.2.0

  # Charts
  fl_chart: ^0.68.0

  # Animations
  flutter_animate: ^4.5.0

  # Utils
  intl: ^0.19.0
  uuid: ^4.4.0
  shared_preferences: ^2.3.0

  # Splash
  flutter_native_splash: ^2.4.0

  # Icons
  iconsax_flutter: ^1.1.2

dev_dependencies:
  flutter_test:
    sdk: flutter
  build_runner: ^2.4.11
  isar_generator: ^3.1.0+1
  riverpod_generator: ^2.4.3
  very_good_analysis: ^6.0.0
  integration_test:
    sdk: flutter

flutter:
  uses-material-design: false   # We use zero material

  assets:
    - assets/fonts/
    - assets/images/
    - assets/animations/

  fonts:
    - family: Sora
      fonts:
        - asset: assets/fonts/Sora-Light.ttf
          weight: 300
        - asset: assets/fonts/Sora-Regular.ttf
          weight: 400
        - asset: assets/fonts/Sora-SemiBold.ttf
          weight: 600
        - asset: assets/fonts/Sora-Bold.ttf
          weight: 700
        - asset: assets/fonts/Sora-ExtraBold.ttf
          weight: 800
    - family: PlusJakartaSans
      fonts:
        - asset: assets/fonts/PlusJakartaSans-Light.ttf
          weight: 300
        - asset: assets/fonts/PlusJakartaSans-Regular.ttf
          weight: 400
        - asset: assets/fonts/PlusJakartaSans-Medium.ttf
          weight: 500
        - asset: assets/fonts/PlusJakartaSans-SemiBold.ttf
          weight: 600
        - asset: assets/fonts/PlusJakartaSans-Bold.ttf
          weight: 700
```

---

## PHASE-BY-PHASE IMPLEMENTATION

### ✅ PHASE 1 — Project Scaffold & Setup

**Steps:**
1. Run `flutter create --org com.raghdkun --project-name wavlet wavlet`
2. Replace `pubspec.yaml` with the exact content above
3. Run `flutter pub get`
4. Create ALL directory structure listed in Architecture section (empty `.gitkeep` files are fine for now)
5. Download font files for **Sora** and **Plus Jakarta Sans** from Google Fonts (TTF format), place in `assets/fonts/`
6. Configure `flutter_native_splash`:
   - Background color: `#0A0E27`
   - Image: a simple white wave SVG converted to PNG (create programmatically or use a simple 512×512 white wave on transparent background)
   - Generate: `dart run flutter_native_splash:create`
7. Update `AndroidManifest.xml`: set `android:name="wavlet"`, package `com.raghdkun.wavlet`
8. Update iOS `Info.plist`: `CFBundleDisplayName` = `Wavlet`
9. Update iOS `Runner.xcodeproj` bundle identifier to `com.raghdkun.wavlet`
10. Delete all default generated test files and create fresh `test/` structure

**Validation:**
- `flutter analyze` must return 0 errors
- `flutter build apk --debug` must succeed
- `flutter build ios --no-codesign` must succeed

**Create checkpoint file:** `CHECKPOINT_01_project_setup.md` in project root with:
- ✅ or ❌ status for each step
- Flutter/Dart versions used
- Any issues encountered and how they were resolved

---

### ✅ PHASE 2 — Database Models & Isar Setup

**Implement these Isar collection models:**

```dart
// income_model.dart
@collection
class Income {
  Id id = Isar.autoIncrement;
  late String name;
  late double amount;
  late String frequency;    // 'daily' | 'weekly' | 'monthly' | 'one-time'
  late String category;     // 'salary' | 'freelance' | 'investment' | 'gift' | 'custom'
  late String? customCategory;
  late DateTime date;
  String? note;
  late DateTime createdAt;
}

// expense_model.dart  
@collection
class Expense {
  Id id = Isar.autoIncrement;
  late String name;
  late double amount;
  late String category;     // 'food' | 'transport' | 'rent' | 'health' | 'entertainment' | 'shopping' | 'custom'
  late String? customCategory;
  late DateTime date;
  String? note;
  late DateTime createdAt;
}

// profile_model.dart
@collection
class Profile {
  Id id = Isar.autoIncrement;
  late String name;
  late String avatarColorHex;   // e.g. '#6C63FF'
  late String currencySymbol;   // e.g. '$', '€', '£', 'ر.س'
  late String currencyCode;     // e.g. 'USD'
  late DateTime createdAt;
}
```

**Implement `IsarService`** as a singleton with:
- `Future<void> init()` — opens Isar with all schemas
- Expose `Isar get db`
- CRUD methods for each collection

**Run codegen:** `dart run build_runner build --delete-conflicting-outputs`

**Implement Riverpod providers:**
- `isarServiceProvider` — `FutureProvider` that initializes IsarService
- `incomeRepositoryProvider` — provides all CRUD operations
- `expenseRepositoryProvider` — same
- `profileRepositoryProvider` — same

**Validation:**
- Codegen produces `.g.dart` and `.isar.dart` files
- Write a unit test that creates an Income, saves it, retrieves it, updates it, deletes it
- `flutter test` must pass

**Create checkpoint:** `CHECKPOINT_02_database_models.md`

---

### ✅ PHASE 3 — Design System & Core Widgets

**Implement the following (NO Material imports anywhere):**

**`AppColors`** — all colors as `static const Color`

**`AppTextStyles`** — all text styles using `TextStyle` directly:
```dart
static const TextStyle displayLarge = TextStyle(
  fontFamily: 'Sora',
  fontSize: 48,
  fontWeight: FontWeight.w800,
  color: AppColors.textPrimary,
  letterSpacing: -1.5,
);
// ... display, headline, title, body, label sizes for both fonts
```

**`AppDimensions`** — spacing, radius, icon sizes as `static const double`

**Custom Painters (all required, no stubs):**

`WavePainter` — animated sine wave. Accepts `animationValue` (0.0–1.0), `waveColor`, `amplitude`, `frequency`. Draws 2 layered waves with phase offset for depth effect.

`BlobPainter` — organic blob using cubic bezier curves. Accepts `animationValue`, renders a slowly morphing blob shape for backgrounds.

`BalanceArcPainter` — circular arc (270° sweep) showing income vs expense ratio. Gradient stroke from `AppColors.incomeGreen` to `AppColors.expenseRed`.

**Core Widgets:**

`GlassCard` — a Container with:
- Decoration: `BoxDecoration` with `color: AppColors.surfaceGlass`, `borderRadius`, `border: Border.all(color: white10)`, `boxShadow` with blur
- `BackdropFilter` with `ImageFilter.blur(sigmaX: 10, sigmaY: 10)`
- Padding and child slot

`WaveBackground` — a `StatefulWidget` with `AnimationController` (looping, 4s duration) that uses `WavePainter` in a `CustomPaint` filling the screen. Place this as the bottom layer of every screen.

`LiquidButton` — custom tap button with:
- Ink-free ripple using `AnimationController` scale + opacity
- Gradient background (indigo → aqua)
- Rounded corners (16px)
- Loading state with spinning custom painter arc

`CustomTextField` — input field with:
- Dark glass background
- Custom underline/border using `CustomPaint`
- Animated label float
- No `TextField` from Material — use `EditableText` directly with custom decoration

`AnimatedNumber` — displays a number with count-up animation using `Tween<double>` and `intl` formatting

`CategoryChip` — pill-shaped tappable category selector with active/inactive states

**Validation:**
- Build a `WidgetTestScreen` (not in nav, just for testing) that renders all widgets
- `flutter analyze` = 0 errors
- `flutter test` passes widget snapshot tests

**Create checkpoint:** `CHECKPOINT_03_design_system.md`

---

### ✅ PHASE 4 — Navigation & App Shell

**Implement `app_router.dart` using go_router:**

```
/splash              → SplashScreen
/onboarding          → OnboardingScreen  (only shown if no profile exists)
/                    → ShellRoute (bottom nav shell)
  /dashboard         → DashboardScreen
  /income            → IncomeListScreen
  /expenses          → ExpenseListScreen
  /analytics         → AnalyticsScreen
  /profile           → ProfileScreen
/income/add          → AddIncomeScreen
/income/:id          → IncomeDetailScreen
/expenses/add        → AddExpenseScreen
/expenses/:id        → ExpenseDetailScreen
/analytics/category/:category → CategoryDetailScreen
/analytics/trends    → TrendScreen
```

**Custom Bottom Navigation Bar** (no BottomNavigationBar from Material):
- Floating pill-shaped nav bar with glassmorphism
- 5 tabs: Dashboard, Income, Expenses, Analytics, Profile
- Active tab: filled indigo circle with icon
- Inactive tab: ghost icon
- Smooth slide indicator using `AnimatedPositioned`
- Uses `Iconsax` icons

**`app.dart`:**
- `ProviderScope` wrapping everything
- `WidgetsApp` (NOT `MaterialApp` or `CupertinoApp`) with custom `pageRouteBuilder`
- Check profile existence on startup, redirect to onboarding if missing

**Validation:**
- Navigate to every route
- Back button works correctly
- Deep links work (test with `/income/add`)

**Create checkpoint:** `CHECKPOINT_04_navigation.md`

---

### ✅ PHASE 5 — Splash Screen & Onboarding

**Splash Screen:**
- Native splash (already configured) handles the initial frame
- Flutter `SplashScreen` widget shows after native:
  - Centered wave-animated Wavlet logo (W letter with wave through it, drawn with `CustomPainter`)
  - Logo animates in with scale + fade using `flutter_animate`
  - Wave sweeps up from bottom filling the screen (custom painter)
  - After 2.5s, check if profile exists → navigate to `/onboarding` or `/dashboard`

**Onboarding Screen (3 cards, horizontal swipe):**
- Card 1: "Track your income" — animated coins illustration (custom painter geometric art)
- Card 2: "Control your expenses" — animated expense flow illustration
- Card 3: "See your flow" — animated analytics preview

Each card has `WaveBackground` as base layer.

**Profile Setup (after onboarding card 3 "Get Started"):**
- Full-screen modal with glass card
- `CustomTextField` for name
- Currency selector: scrollable horizontal chips (USD, EUR, GBP, SAR, AED, JPY, + custom)
- Avatar color picker: 8 predefined gradient colors shown as circular swatches
- "Start Tracking" `LiquidButton`
- Saves profile to Isar, navigates to `/dashboard`

**Validation:**
- Fresh install shows onboarding
- Second launch skips to dashboard
- Profile data persists across hot restarts

**Create checkpoint:** `CHECKPOINT_05_splash_onboarding.md`

---

### ✅ PHASE 6 — Income Module

**`IncomeListScreen`:**
- Header: "My Income" with total monthly income in `AnimatedNumber`
- Frequency filter tabs (All / Daily / Weekly / Monthly / One-time) — custom tab row, no TabBar
- Income entries as `GlassCard` list items:
  - Left: category icon (colored circle with Iconsax icon)
  - Center: name + frequency badge + date
  - Right: amount in `AppColors.incomeGreen`
- Swipe left to delete (custom swipe gesture, no Dismissible)
- FAB: `LiquidButton` "+" positioned bottom-right
- Empty state: animated wave with "No income yet" text

**`AddIncomeScreen`:**
- Bottom sheet style (slides up, rounded top corners, glass background)
- Fields:
  - Name (`CustomTextField`)
  - Amount (`CustomTextField` with `#` prefix, numeric keyboard)
  - Frequency (segmented control — custom, not SegmentedButton)
  - Category (horizontal scrollable `CategoryChip` row)
  - Date (custom date picker using `showDatePicker` replacement — build a minimal calendar widget)
  - Note (optional `CustomTextField`)
- "Add Income" `LiquidButton`
- Animated form validation (shake on error)

**`IncomeDetailScreen`:**
- Full screen for a single income entry
- Large amount display with `BalanceArcPainter` showing this income as % of monthly total
- Edit mode: same fields as AddIncomeScreen
- Delete button with confirmation dialog (custom, no AlertDialog from Material)

**Riverpod Providers:**
```dart
// income_provider.dart
final incomesProvider = StreamProvider<List<Income>>(...)    // watch all
final incomesByFrequencyProvider = ...                        // filtered
final monthlyIncomeProvider = Provider<double>(...)           // computed
final addIncomeProvider = ...                                  // mutation
final updateIncomeProvider = ...
final deleteIncomeProvider = ...
```

**Validation:**
- Add 5 different incomes
- Filter by frequency works
- Edit and delete work
- Data survives app restart

**Create checkpoint:** `CHECKPOINT_06_income_module.md`

---

### ✅ PHASE 7 — Expense Module

Mirror the Income module with these differences:
- Color: `AppColors.expenseRed` for amounts
- Categories: food, transport, rent, health, entertainment, shopping, custom
- No frequency field (expenses are date-specific)
- Add a `note` field with character counter
- List shows expenses grouped by date (today, yesterday, this week, older)

**Providers** mirror income providers.

**Validation:** same as income.

**Create checkpoint:** `CHECKPOINT_07_expense_module.md`

---

### ✅ PHASE 8 — Analytics Module

**`AnalyticsScreen`:**

**Top Section — Summary Cards Row:**
- Net Balance card (income - expenses): color changes green/red based on value
- Total Income this month
- Total Expenses this month

All values animated with `AnimatedNumber`.

**Balance Wave Indicator:**
- Full-width `CustomPaint` widget, 200px tall
- `WavePainter` where wave fill height = `expenses/income` ratio
- Wave color gradient: green (low expenses) → red (high expenses)
- Animated continuously

**Period Selector:**
- Custom segmented pill: "Week" / "Month" / "3 Months" / "Year"

**Bar Chart (fl_chart):**
- `BarChart` styled with `AppColors` (no default fl_chart colors)
- Grouped bars: income (indigo) vs expenses (aqua) per day/week/month
- Custom `BarTooltipItem` using `AppTextStyles`
- Tap a bar → shows detail overlay

**Donut Chart (fl_chart):**
- `PieChart` showing expense breakdown by category
- Center text: "Expenses" with total
- Tap a slice → navigates to `CategoryDetailScreen`

**`CategoryDetailScreen`:**
- Header: category name + icon + total amount
- `WavePainter` background with category color
- List of all entries in that category
- Line chart trend (fl_chart) for this category over time
- Average per period

**`TrendScreen`:**
- Line chart comparing income vs expense trend over selected period
- `LineChart` from fl_chart with custom dot renderer
- Animated line drawing on entry

**Validation:**
- All charts render with real data
- Period filter updates all charts
- Navigation to detail screens works
- Empty state when no data

**Create checkpoint:** `CHECKPOINT_08_analytics.md`

---

### ✅ PHASE 9 — Dashboard

**`DashboardScreen`:**

**Layout (top to bottom):**
1. Status bar spacer
2. Header row: "Good morning, {name}" + avatar circle (gradient colored)
3. Main Balance Card (prominent `GlassCard`):
   - "Net Balance" label
   - Large amount with `AnimatedNumber` (Sora ExtraBold, 48sp)
   - `BalanceArcPainter` arc beneath the number
   - Income and Expense sub-totals in a row
4. `WaveBackground` fills behind everything, wave height = health ratio
5. Quick Action Row: 2 buttons "Add Income" / "Add Expense" as `LiquidButton`
6. "This Week" section:
   - Mini bar chart (fl_chart, 7 bars, compact)
7. "Recent Transactions" section:
   - Last 10 entries (income + expense mixed), each as compact `GlassCard`
   - Income items: green left border
   - Expense items: red left border
   - "See all" taps to appropriate list

**Micro-interactions:**
- Pull to refresh: custom refresh indicator (wave rises animation)
- Numbers count up on screen enter
- Cards slide in staggered with `flutter_animate`

**Validation:**
- Dashboard shows real data
- Quick add works from dashboard
- Refresh updates data

**Create checkpoint:** `CHECKPOINT_09_dashboard.md`

---

### ✅ PHASE 10 — Testing, Polish & Final Validation

**Unit Tests (in `test/`):**
- `income_provider_test.dart` — test add/edit/delete/filter
- `expense_provider_test.dart` — same
- `analytics_provider_test.dart` — test totals calculations
- `isar_service_test.dart` — CRUD operations

**Widget Tests:**
- `glass_card_test.dart`
- `wave_background_test.dart`
- `liquid_button_test.dart`
- `animated_number_test.dart`

**Integration Test (`integration_test/`):**
- `app_test.dart`:
  1. Fresh install → onboarding appears
  2. Complete profile setup
  3. Add 1 income
  4. Add 1 expense
  5. Verify dashboard shows correct net balance
  6. Navigate to analytics → charts render
  7. Navigate to profile

**Performance Checklist:**
- [ ] No `setState` rebuilding entire tree — all state is Riverpod-scoped
- [ ] `const` constructors wherever possible
- [ ] `RepaintBoundary` around all `CustomPaint` widgets
- [ ] `ListView.builder` (not `ListView`) for all lists
- [ ] Image assets optimized
- [ ] No synchronous Isar calls (all `async/await`)

**Final Flutter Analyze:**
- Must return `No issues found!`

**Final Build Test:**
- `flutter build apk --release` — must succeed
- `flutter build ios --no-codesign --release` — must succeed

**Create checkpoint:** `CHECKPOINT_10_testing_polish.md`

---

## GENERAL RULES FOR THE AGENT

1. **After every phase**, run `flutter analyze` and fix ALL warnings before creating the checkpoint.
2. **Never use deprecated APIs.** If flutter_analyze warns about deprecation, fix it.
3. **No print statements** in production code — use `debugPrint` only, wrapped in `kDebugMode` check.
4. **All async operations** must have error handling (try/catch or AsyncValue).
5. **No hardcoded strings** for UI text — use a `AppStrings` constants class.
6. **Null safety** must be enforced — no `!` force-unwraps unless absolutely safe, prefer `??` and `?.`.
7. **Every custom widget** must have a `const` constructor where possible.
8. **Isar queries** must be disposed when watchers are closed — use `ref.onDispose` in Riverpod.
9. If you encounter a package version conflict, resolve it and document in the checkpoint.
10. **Do not skip phases** — each checkpoint is a validation gate.

---

## CHECKPOINT FILE FORMAT

Each `CHECKPOINT_XX_name.md` must follow this template:

```markdown
# Checkpoint XX — [Phase Name]
**Status**: COMPLETE / PARTIAL / FAILED  
**Date**: [ISO date]
**Flutter Version**: [output of `flutter --version`]

## Steps Completed
- [x] Step 1 description
- [x] Step 2 description
- [ ] Step N (if incomplete, explain why)

## flutter analyze Output
```
[paste output here]
```

## Tests Run
| Test File | Result | Notes |
|---|---|---|
| ... | PASS/FAIL | ... |

## Issues Encountered & Resolutions
1. **Issue**: description
   **Resolution**: what was done

## Files Created/Modified
- `path/to/file.dart` — description
- ...

## Next Phase Prerequisites
- List any state or files the next phase depends on
```

---

## STARTING COMMAND

Begin with Phase 1. Run:
```bash
flutter create --org com.raghdkun --project-name wavlet --platforms=ios,android wavlet
```

Then proceed phase by phase. Do not ask for confirmation between phases — complete all 10 phases and report the final result.
