# Wavlet — Personal Finance Flutter App

## App Identity
- **Name**: Wavlet
- **Tagline**: "Feel your finances flow"
- **Package**: `com.raghdkun.wavlet`
- **Platforms**: iOS & Android only

## Design Philosophy
- Fully custom UI — NO Flutter Material or Cupertino widgets (only low-level widgets: Stack, Container, GestureDetector, CustomPaint, etc.)
- Liquid / fluid visual language: wave animations, glassmorphism panels, blob shapes
- Custom Painter widgets for charts, waves, backgrounds
- Color palette: Deep navy (#0A0E27) + Electric indigo (#6C63FF) + Aqua (#00D4FF) + Soft white (#F0F4FF)
- Typography: locally downloaded fonts — **Plus Jakarta Sans** (body) + **Sora** (headings)
- Dark-first design with subtle gradients

## Architecture
- **Pattern**: Feature-first Clean Architecture
- **State Management**: Riverpod (flutter_riverpod + hooks_riverpod)
- **Local DB**: Isar Database (fastest Flutter local DB with full-text search)
- **Navigation**: go_router
- **Splash**: flutter_native_splash

## Key Packages
| Purpose | Package |
|---|---|
| State | flutter_riverpod, hooks_riverpod, riverpod_annotation |
| Database | isar, isar_flutter_libs, path_provider |
| Charts | fl_chart |
| Animations | flutter_animate, rive |
| Waves/Liquid | (custom painter — no package) |
| Navigation | go_router |
| Splash | flutter_native_splash |
| Icons | iconsax_flutter |
| Utils | intl, uuid, shared_preferences |
| Codegen | build_runner, isar_generator, riverpod_generator |
| Linting | very_good_analysis |

## Features
### Onboarding / Profile
- Splash screen (animated wave logo)
- Profile setup: name, avatar color, currency preference
- Stored locally in Isar + SharedPreferences

### Income Module
- Add income entries: name, amount, frequency (daily/weekly/monthly/one-time), category, date
- Income categories: Salary, Freelance, Investment, Gift, Other (+ custom)
- List view with swipe-to-delete, tap-to-edit

### Expense Module
- Add expense entries: name, amount, category, date, note
- Expense categories: Food, Transport, Rent, Health, Entertainment, Shopping, Other (+ custom)
- Same list/swipe UX as income

### Analytics
- Summary card: Net balance = Total income − Total expenses
- Wave fill chart showing income vs expense ratio (CustomPainter)
- Bar chart: weekly/monthly breakdown (fl_chart)
- Pie / donut chart: category breakdown (fl_chart)
- Detail drill-down page per category

### Dashboard
- Liquid wave background animating based on balance health
- Quick-add FAB (income or expense)
- Recent transactions list
- Summary metrics: this week / this month

## AI Agent Checkpoints (MD files the agent must create)
1. `CHECKPOINT_01_project_setup.md` — scaffold, pubspec, folders, fonts
2. `CHECKPOINT_02_database_models.md` — Isar models and codegen
3. `CHECKPOINT_03_design_system.md` — custom theme, painters, widgets
4. `CHECKPOINT_04_navigation.md` — go_router routes and shell
5. `CHECKPOINT_05_splash_onboarding.md` — splash + profile setup
6. `CHECKPOINT_06_income_module.md` — income CRUD + Riverpod providers
7. `CHECKPOINT_07_expense_module.md` — expense CRUD + Riverpod providers
8. `CHECKPOINT_08_analytics.md` — charts + analytics pages
9. `CHECKPOINT_09_dashboard.md` — dashboard assembly
10. `CHECKPOINT_10_testing_polish.md` — widget tests, integration, final polish

## Prompts Generated
- `files/agent_build_prompt.md` — Full AI agent implementation prompt
- `files/logo_design_prompt.md` — Logo generation prompt
