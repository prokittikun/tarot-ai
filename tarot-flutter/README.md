# Tarot AI — Flutter App

Mystical AI tarot reading client. Material 3 dark theme, Riverpod, GoRouter, Dio.

## Architecture

```
lib/
├── main.dart                 ProviderScope + MaterialApp.router
├── core/
│   ├── theme/                dark mystical theme + colors (purple/gold)
│   ├── constants/            API base URL, categories, asset paths
│   ├── error/                Failure (maps Dio/API errors)
│   └── utils/                responsive helpers
├── services/
│   ├── dio_client.dart       Dio + auth/log interceptors
│   ├── storage_service.dart  secure token storage
│   └── providers.dart        dio + storage providers
├── routes/app_router.dart    GoRouter + auth redirect + fade transitions
├── shared/
│   ├── models/               JSON models (User, Card, Reading, DailyCard)
│   ├── data/                 TarotRepository + Riverpod providers
│   └── widgets/              GradientScaffold, TarotCardWidget (flip),
│                             CrystalBallLoader, PrimaryButton
└── features/
    ├── auth/      login + register (AuthController)
    ├── home/      title, daily card, start button
    ├── reading/   question input, category selector, draw
    ├── result/    sequential card flip reveal, interpretation, share
    └── history/   list + detail
```

State: Riverpod. `authControllerProvider` drives the router redirect; `dailyProvider`,
`cardsProvider`, `historyProvider`, `readingDetailProvider`, and `readingControllerProvider`
back the screens.

## Run

Start the backend first (see `../tarot-backend`), then:

```bash
flutter pub get

# Web / desktop / iOS simulator (host localhost reaches the API):
flutter run --dart-define=API_BASE_URL=http://localhost:8080/api/v1

# Android emulator: use 10.0.2.2 instead of localhost:
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/api/v1
```

## Flows

1. **Login / Register** — JWT stored securely; auto-redirect when authenticated.
2. **Home** — shows today's shared daily card (cached server-side) + "เริ่มดูดวง".
3. **Reading** — type a question, pick a category (ความรัก/การงาน/การเงิน/สุขภาพ), draw.
4. **Result** — 3 cards flip in sequence; AI interpretation (Thai) with lucky color/number; share.
5. **History** — past readings list → detail view.

## Animations

- **Card flip** — Y-axis `Transform` flip (`tarot_card_widget.dart`); reversed cards render upside-down.
- **Crystal ball loader** — custom-painted pulsing/rotating orb while the AI interprets.
- **Fade transitions** — `CustomTransitionPage` on every route.

## Card art

No art is bundled. `TarotCardWidget` renders a stylized gold frame with the card number + Thai/EN
name. Drop `assets/cards/<image_key>.png` (and `back.png`) to use real artwork — `image_key` comes
from the backend seed (e.g. `00_fool`).

## Test

```bash
flutter analyze        # clean
flutter test           # boots to login screen
```
