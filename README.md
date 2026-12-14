<p align="center">
  <img src="NotToday/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png" width="120" height="120" alt="Not Today App Icon" style="border-radius: 26px;" />
</p>

<h1 align="center">Not Today</h1>

<p align="center">
  <strong>Pause before you buy. Turn skipped impulse spends into real savings goals.</strong>
</p>

<p align="center">
  A playful yet disciplined native <strong>iOS (SwiftUI + SwiftData)</strong> personal savings tracker that pairs crisp tactile cards in Light &amp; Dark mode with charming 8-bit pixel-art rewards, celebratory micro-animations, multi-currency conversion, and Apple ID iCloud backup.
</p>

---

## What Not Today Does

Whenever you talk yourself out of an impulse purchase—a coffee, a gadget, a late-night online order—**Not Today** gives you a satisfying, immediate ritual to log the money you *didn't* spend toward a meaningful personal goal. Each deposit rewards you with tactile animations, haptics, pixel-art coin progression, and a visual emoji trail on your monthly calendar.

### Planned Features (To-Dos)
- **Piggy Bank Gamification:** Evolving the pixel-art piggy bank character (reactions, levels, and visual upgrades) to reflect your ongoing progress across your savings goals.
- **Bank API & Pocket Integration:** Connecting savings goals to bank APIs so goal progress can be tracked automatically when linked to dedicated bank pockets or vaults.

---

## Key Functionalities

### 1. Animated Pixel-Art Shop Aisle Splash Screen
- Opens on app launch with a 90-shape pixel-art convenience store aisle in **Light** and **Dark** mode.
- Features a hopping pixel-art piggy bank standing in the aisle with an animated speech bubble where **`"maybe"`** and brand-purple **`"Not Today?"`** pop in sequentially, hold briefly, and smoothly fade out once.
- Tapping the piggy bank replays the speech-bubble animation; tapping **Start Saving →** transitions into the Home dashboard.

### 2. Savings Goals Home Screen (`My Savings`)
- **Total Saved Summary Card:** Displays your aggregate saved balance across all goals in your chosen main currency alongside an isometric pixel-art gold `"1"` coin.
- **Main Currency Switcher:** Switch your display currency at any time from the top-right pill across **33 global currencies** grouped by region (**Middle East & North Africa**: `EGP`, `SAR`, `AED`, `QAR`, `KWD`, `BHD`, `OMR`, `JOD`, `MAD`; **Europe**: `EUR`, `GBP`, `CHF`, `TRY`, `SEK`, `NOK`, `DKK`, `PLN`, `CZK`; **Asia**: `JPY`, `CNY`, `INR`, `KRW`, `SGD`, `HKD`, `TWD`, `MYR`, `THB`, `IDR`, `PHP`, `PKR`; **Americas & Oceania**: `USD`, `CAD`, `AUD`).
- **Customizable Goal Rows:** Each goal card displays a custom user photo (or the pixel piggy bank placeholder), goal name, emoji, target amount & completion percentage, a green progress bar, saved amount, and a **progress-synced pixel gold coin** that fills from bottom to top as you approach `100%`.
- **Quick Speed-Dial (`+` and `-`):** Tapping `+` or `-` on any goal fans out floating quick-adjust pills (**`+10`**, **`+20`**, **`+50`**, **`Custom`** or **`-10`**, **`-20`**, **`-50`**, **`Custom`**) in your selected currency.
- **Custom Amount Modal:** Tapping **`Custom`** opens a centered overlay with a numeric `Double`-only input field (with decimal sanitization), an adjacent currency + coin badge, and `Cancel` / `OK` actions.
- **Swipe-to-Delete:** Swipe left on any goal card to reveal a destructive red **Delete** action (or full-swipe to delete), cleanly removing the goal, its deposit logs, and any saved photo from disk.

### 3. Celebratory Micro-Animations & Haptics
- **Progress Bar Vibrate & Sparkles:** Adding money to a goal triggers a horizontal micro-shake (`360ms`) on the green progress bar, twinkling yellow pixel-art sparkles bursting at the fill's leading edge, and a medium haptic pulse.
- **Dancing Pixel Piggy Toast:** A floating toast bubble with a wiggling pixel piggy bank and the added amount (`+$20`) fades in at the bottom of the screen and fades out automatically after `2.2s`.
- **Goal Reached Celebration (`YOU DID IT!`):** Crossing `100%` fires a success haptic pattern, rains full-screen animated pixel-art confetti from top to bottom, and presents a centered celebration popover with a shaking pixel party popper (`🎉`), overlapping pixel piggy bank, green `YOU DID IT!` headline, and a **Keep Saving** button.

### 4. Add Savings Goal (`New Savings Goal`)
- Launched from the floating Indigo **`+`** button at the bottom right of the Home screen.
- **Custom Photo Upload:** Tap the dashed pixel piggy placeholder to pick a photo from your library via `PhotosPicker` (automatically resized and compressed locally), or keep the pixel piggy icon.
- **Goal Name & Emoji:** Enter a goal name and choose an emoji from quick presets (`⛺`, `☔`, `⛵`, `🏄`, `★`, `☕`) or type any emoji from the keyboard.
- **Live Multi-Currency Conversion:** Pick a target currency different from your Home main currency to see a live teal conversion banner (`1 EUR = 1.08 USD`, `≈ $1,080`) powered by `open.er-api.com` with 24-hour caching and built-in offline fallback rates.

### 5. Savings Calendar
- Accessible via the bottom tab bar (**Home** | **Calendar**).
- **Monthly Emoji Grid:** Days with logged deposits highlight in green and display the unique emojis of the goals topped up on that date underneath the day number.
- **Monthly Total Pill:** Top-right green bubble displays the total amount saved during the displayed month.
- **Month Navigation & Auto-Reset:** Step between months with `<` and `>`; whenever you switch away to Home and return to Calendar, it automatically resets to the current month.
- **Selected Day & Monthly Recap:** Tap any day to inspect its logged deposits (`<Emoji> <Goal Name> +$amount`), or view the full month's recap below the calendar grid.

### 6. Settings: Light / Dark Mode & Apple ID iCloud Backup
- **Appearance Toggle:** Switch seamlessly between Light and Dark mode across every screen using the NotToday adaptive design tokens.
- **iCloud Drive Backup & Restore:** Back up all goals, deposit history, currency preference, and compressed Base64 goal photos into a versioned JSON snapshot inside your Apple ID's private iCloud Drive Ubiquity Container (`iCloud.com.nottoday.app/Documents/nottoday_backup.json`). Restoring calls `startDownloadingUbiquitousItem(at:)` with `NSFileCoordinator`, allowing full data recovery after reinstalling the app or switching iPhones (with an automatic local sandbox fallback when running unsigned in Simulator).

---

## Screen Showcase (Figma Designs & iOS Build)

### Launch & Home Screen (Light & Dark Mode)
<table>
  <tr>
    <td align="center"><img src="docs/screenshots/ios-home-icon.jpg" width="185" alt="iOS Home Screen Icon" /><br/><sub><b>iOS Home Screen Icon</b></sub></td>
    <td align="center"><img src="docs/screenshots/splash-light.png" width="185" alt="Splash Screen Light" /><br/><sub><b>Splash Screen (Light)</b></sub></td>
    <td align="center"><img src="docs/screenshots/splash-dark.png" width="185" alt="Splash Screen Dark" /><br/><sub><b>Splash Screen (Dark)</b></sub></td>
    <td align="center"><img src="docs/screenshots/home-light.png" width="185" alt="Home Screen Light" /><br/><sub><b>Home &amp; Speed Dial (Light)</b></sub></td>
  </tr>
</table>

### Top-Up Feedback, Celebrations & Dark Mode
<table>
  <tr>
    <td align="center"><img src="docs/screenshots/home-dark.png" width="185" alt="Home Screen Dark" /><br/><sub><b>Home &amp; Speed Dial (Dark)</b></sub></td>
    <td align="center"><img src="docs/screenshots/custom-amount.png" width="185" alt="Custom Amount Modal" /><br/><sub><b>Custom Amount Overlay</b></sub></td>
    <td align="center"><img src="docs/screenshots/sparkle-topup.png" width="185" alt="Sparkle Top-Up" /><br/><sub><b>Sparkle Bar &amp; Piggy Toast</b></sub></td>
    <td align="center"><img src="docs/screenshots/goal-reached.png" width="185" alt="Goal Reached Celebration" /><br/><sub><b>Goal Reached (100%)</b></sub></td>
  </tr>
</table>

### Add Goal, Savings Calendar & Settings
<table>
  <tr>
    <td align="center"><img src="docs/screenshots/add-goal.png" width="210" alt="Add Savings Goal" /><br/><sub><b>Add Savings Goal &amp; Live FX</b></sub></td>
    <td align="center"><img src="docs/screenshots/calendar.png" width="210" alt="Savings Calendar" /><br/><sub><b>Savings Calendar &amp; Recap</b></sub></td>
    <td align="center"><img src="docs/screenshots/settings.png" width="210" alt="Settings" /><br/><sub><b>Settings (Theme &amp; iCloud)</b></sub></td>
  </tr>
</table>

---
## App Test Run

<p align="center">
https://github.com/user-attachments/assets/4b508d6d-715c-49c2-9c81-e05fa2acf0d8
</p>

---
## Architecture & Tech Stack

- **UI Framework:** SwiftUI (`iOS 17.0+`), Swift 6, `PhotosUI`
- **Persistence:** SwiftData (`SavingsGoal`, `DepositLog`) backed by a dedicated local SQLite store (`cloudKitDatabase: .none`)
- **Cloud Backup:** `ICloudBackupService` using Apple ID iCloud Drive Ubiquity Container + `NSFileCoordinator`
- **Exchange Rates:** `ExchangeRateService` with live `https://open.er-api.com/v6/latest/USD` refresh, 24h `UserDefaults` cache, and 33-currency offline fallback table
- **Pixel Art & Animations:** Crisp SwiftUI `Canvas` views (`PixelShopAisleView`, `PixelPiggyBankView`, `PixelPartyPopperView`, `PixelSparkleView`, `PixelConfettiCanvas`, `PixelBitmapTextView`) + isometric `PixelCoin` asset catalog
- **UX Polish:** Universal tap-outside keyboard dismissal (`DismissKeyboardOnTapOutside`), interactive scroll keyboard dismissal, and tactile haptics (`HapticManager`)

---

## Project Structure

```text
NotToday/
├── NotToday.xcodeproj
├── NotToday/
│   ├── App/                  # NotTodayApp, MainTabView, AppState
│   ├── DesignSystem/         # ThemeColors, ThemeTypography, ThemeComponents, PixelArt/
│   ├── Models/               # Currency (33 currencies), SavingsGoal, DepositLog
│   ├── Services/             # ExchangeRateService, ICloudBackupService, PhotoStorageService, HapticManager
│   ├── Features/
│   │   ├── Splash/           # SplashView (animated shop aisle & piggy speech bubble)
│   │   ├── Home/             # HomeView, GoalCardView, SpeedDialView, ProgressBarView, Overlays
│   │   ├── AddGoal/          # AddGoalView (PhotosPicker, emoji, live currency conversion)
│   │   ├── Calendar/         # SavingsCalendarView, CalendarGridView, CalendarRecapCard
│   │   └── Settings/         # SettingsView (Light/Dark toggle, iCloud Backup & Retrieve)
│   └── Resources/            # Assets.xcassets (AppIcon, PixelCoin, AccentColor)
├── NotTodayTests/            # Unit tests for goals, FX rates, calendar aggregation, iCloud backup
└── docs/screenshots/         # Figma & iOS screenshots
```

---

## Getting Started & Running Tests

### Requirements
- **Xcode 16+** (Swift 6)
- **iOS 17.0+** Simulator or Device

### Run in Xcode
1. Clone this repository and open `NotToday.xcodeproj` in Xcode.
2. Select the **`NotToday`** scheme and an iPhone Simulator (e.g., `iPhone 16`).
3. Press **`⌘R`** to build and launch the app, or **`⌘U`** to run the unit test suite (`NotTodayTests`).

### Run Unit Tests via CLI
```bash
xcodebuild test \
  -project NotToday.xcodeproj \
  -scheme NotToday \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```
