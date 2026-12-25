<div align="center">

  <img src="screenshots/app_icon.png" width="128" height="128" alt="Mini Game App Icon" />

  <h1>Mini Game</h1>
  <h3>مجموعه بازی‌های آفلاین، سریع و بدون تبلیغ</h3>

  <p>
    <strong>Built with Flutter &bull; Offline-First &bull; Zero Ads</strong><br />
    <sub>ناشر و تولیدکننده: <strong>محمد محرمی</strong> &bull; Publisher &amp; Creator: <strong>Mohammad Moharrami</strong></sub>
  </p>

  <p>
    <a href="https://github.com/mohammadmahrami/mini-game/releases/latest">
      <img src="https://img.shields.io/github/v/release/mohammadmahrami/mini-game?style=for-the-badge&color=D9A648&label=Release" alt="Latest Release" />
    </a>
    <a href="https://mohammadmahrami.github.io/mini-game/">
      <img src="https://img.shields.io/badge/Play_Online-Web_App-21A669?style=for-the-badge&logo=googlechrome&logoColor=white" alt="Play Online" />
    </a>
    <a href="https://github.com/mohammadmahrami/mini-game/actions/workflows/ci_and_pages.yml">
      <img src="https://img.shields.io/github/actions/workflow/status/mohammadmahrami/mini-game/ci_and_pages.yml?style=for-the-badge&label=CI" alt="CI Status" />
    </a>
    <a href="LICENSE">
      <img src="https://img.shields.io/badge/License-MIT-blue?style=for-the-badge" alt="MIT License" />
    </a>
  </p>

  <p>
    <a href="https://mohammadmahrami.github.io/mini-game/"><strong>🎮 اجرای نسخه وب (آیفون و همه گوشی‌ها)</strong></a>
    &nbsp;&bull;&nbsp;
    <a href="https://github.com/mohammadmahrami/mini-game/releases/latest"><strong>📲 دانلود آخرین نسخه اندروید (APK)</strong></a>
  </p>

  <p>
    <a href="#فارسی"><strong>فارسی</strong></a>
    &nbsp;&bull;&nbsp;
    <a href="#english"><strong>English</strong></a>
  </p>

</div>

---

<a name="فارسی"></a>
## <img src="screenshots/lion_and_sun_flag.png" width="30" align="absmiddle" alt="پرچم شیر و خورشید" /> معرفی Mini Game (فارسی)

**Mini Game** یک اپلیکیشن ماژولار، رایگان و کاملاً آفلاین است که بازی‌های کلاسیک و دورهمی را در یک محیط مدرن، سریع و بدون هیچ‌گونه تبلیغ، سکه یا خرید درون‌برنامه‌ای گرد هم می‌آورد. هر بازی به‌صورت مستقل در پوشه `lib/games/` قرار می‌گیرد تا افزودن بازی‌های جدید در نسخه‌های بعدی به‌سادگی انجام شود.

### ✨ ویژگی‌های نسخه `v1.9.0` (نسخه نهایی آفلاین)
- **5 بازی کامل آفلاین در Mini Game Hub**:
  - **تخت جمشید (تخته‌نرد ایرانی)**: اصلاح کامل نمایش سبز مقصدهای مجاز برای هر دو بازیکن (نمایش عدد تاس روی مقصد + گزینه اختیاری حرکت خودکار تک‌مقصد)
  - **مار و پله**: تخته کلاسیک 10x10، 2 تا 4 نفره، تاس جایزه روی 6 و پایان دقیق 100
  - **منچ**: تخته کلاسیک 4 رنگ، 2 تا 4 نفره، خانه‌های امن ستاره‌دار و چیدمان غیرهم‌پوشان چند مهره هم‌خانه
  - **چهار در یک (Connect 4)**: شبکه 7x6 با انیمیشن سقوط مهره، درخشش 4 مهره برنده، برگشت حرکت و هوش مصنوعی 3 سطحی (سخت با Minimax + alpha-beta)
  - **اتللو (Othello / Reversi)**: صفحه 8x8 با انیمیشن برگشت مهره، پیش‌نمایش تعداد مهره‌های قابل برگشت، رد خودکار نوبت و هوش مصنوعی وزنی 3 سطحی
- **دو زبانه کامل فارسی (RTL) / انگلیسی (LTR)** با **ارقام همیشه انگلیسی (`0-9`)** در تمام بخش‌های برنامه
- **ویبره لمسی سبک (`HapticFeedback`)** و **آمار آفلاین بردها** برای هر 5 بازی (قابل مشاهده و ریست در Hub)
- **آپدیتر درون‌برنامه‌ای فوق‌سریع اندروید** (`HTTP Range` موازی + SHA-256 روی `Isolate`) و تم‌های **Light / Dark / AMOLED**

### 🎮 بازی‌های موجود در Mini Game

| بازی | وضعیت | توضیحات |
| :---: | :---: | :--- |
| **تخت جمشید** (تخته‌نرد ایرانی) | ✅ آماده بازی | قوانین کامل، دونفره و هوش مصنوعی 3 سطحی، هایلایت سبز مقصدها با عدد تاس، 4 تم چوبی/خاتم‌کاری |
| **مار و پله** | ✅ آماده بازی | تخته 10x10، 2 تا 4 نفره، تاس جایزه روی 6، ذخیره/ادامه بازی |
| **منچ** | ✅ آماده بازی | تخته 4 رنگ، 2 تا 4 نفره، خانه‌های امن، چیدمان غیرهم‌پوشان و هوش مصنوعی |
| **چهار در یک** (Connect 4) | ✅ آماده بازی | شبکه 7x6، دونفره و هوش مصنوعی Minimax، انیمیشن سقوط و برگشت حرکت |
| **اتللو** (Othello) | ✅ آماده بازی | صفحه 8x8، انیمیشن برگشت مهره، پیش‌نمایش تعداد برگشت، رد خودکار نوبت و هوش مصنوعی |

### 🖼 اسکرین‌شات‌های ماژول «تخت جمشید»

| صفحه شروع و انتخاب ۴ تم | صفحه بازی |
| :---: | :---: |
| ![صفحه شروع](screenshots/home_themes.png) | ![تخته بازی](screenshots/board_final.png) |

| جدول امتیاز مسابقه | چوب کلاسیک خاتم‌کاری |
| :---: | :---: |
| ![جدول امتیاز](screenshots/scoreboard.png) | ![چوب کلاسیک خاتم‌کاری](screenshots/theme_classic_wood.png) |

| فیروزه‌ای ایرانی | شب تخت جمشید |
| :---: | :---: |
| ![فیروزه‌ای ایرانی](screenshots/theme_persian_turquoise.png) | ![شب تخت جمشید](screenshots/theme_persepolis_night.png) |

| سبز نمدی قهوه‌خانه‌ای |
| :---: |
| ![سبز نمدی قهوه‌خانه‌ای](screenshots/theme_ghahvekhaneh_green.png) |

### 🌐 نسخه وب (آیفون و همه گوشی‌ها)
برای بازی بدون نیاز به نصب روی آیفون، اندروید یا کامپیوتر:

**https://mohammadmahrami.github.io/mini-game/**

- روی **آیفون (Safari)** از طریق **Share → Add to Home Screen** می‌توانید Mini Game را به‌صورت تمام‌صفحه (PWA) به صفحه اصلی اضافه کنید.

### 📲 نصب روی گوشی اندروید
1. از بخش **[Releases](https://github.com/mohammadmahrami/mini-game/releases/latest)** فایل **`mini-game-v1.9.0-arm64-v8a.apk`** (پیشنهادی برای گوشی‌های 64 بیتی امروزی) را دانلود کنید.
2. برای گوشی‌های قدیمی‌تر (32 بیتی)، فایل **`mini-game-v1.9.0-armeabi-v7a.apk`** را نصب کنید.
3. فایل APK را باز کنید و اجازه نصب را تأیید نمایید.
   > **نکته برای آپدیت از نسخه‌های قدیمی (`v1.3` / `v1.4`):** چون از نسخه `v1.5.0` کلید امضای دائمی Release اجباری شده است، اگر هنگام نصب روی نسخه‌های قبل از `v1.5.0` خطای عدم تطابق امضا دیدید، یک‌بار نسخه قبلی را پاک و این نسخه را نصب کنید. آپدیت از `v1.5.0` به `v1.6.0` و نسخه‌های بعدی مستقیم و بدون حذف اطلاعات انجام می‌شود.

### 🔐 کلید امضای دائمی Release (برای توسعه‌دهندگان / CI)
این ۴ Secret باید در **Settings → Secrets and variables → Actions** مخزن تنظیم باشند (در نبود آن‌ها، ورک‌فلوی انتشار متوقف می‌شود تا APK با کلید `debug` منتشر نشود):
- `TAKHTEH_KEYSTORE_BASE64`
- `TAKHTEH_KEYSTORE_PASSWORD`
- `TAKHTEH_KEY_ALIAS`
- `TAKHTEH_KEY_PASSWORD`

> `applicationId` اندروید (`com.takhteh.persian_backgammon`) و نام این Secretها عمداً ثابت نگه داشته شده‌اند تا آپدیت درون‌برنامه‌ای روی نصب‌های قبلی بدون خطا کار کند.

---

<a name="english"></a>
## 🇬🇧 Mini Game — Modular Offline Game Suite (English)

**Mini Game** is a private, ad-free, offline-first Flutter mini-game suite. Each game lives cleanly under `lib/games/<id>/` and registers in a central `GameRegistry`, making it effortless to ship new classics without bloating the core shell.

- **Publisher & Creator:** Mohammad Moharrami (**محمد محرمی**)

### ✨ Key Features (`v1.9.0` — Final Offline Release)
- **5 Complete Offline Games**: Takht-e Jamshid (Backgammon with crisp green destination highlights & die badges), Snakes & Ladders, Mensch (Ludo), **Connect 4** (7x6 with Minimax alpha-beta AI), and **Othello / Reversi** (8x8 with flip-count preview & positional AI)
- **Bilingual FA (RTL) / EN (LTR)** with **strictly Western digits (`0-9`)** everywhere in both languages
- **Haptic Feedback & Offline Local Stats** across all 5 games, modular Hub settings sheet, and **fast parallel HTTP Range + Isolate SHA-256 updater**
- **Portrait Game Hub & Central `GameRegistry`**:
  - Automatic orientation switching (Portrait Hub ↔ Landscape games) guarded by `PopScope` so Android Back never gets stuck in landscape
  - Shared quick settings for sound effects, customizable dice colors (Classic Ivory, Ruby Red, Royal Blue, Obsidian Gold), and updates
- **System / Dark / Light Mode + Pure Black AMOLED Dark Mode**:
  - Toggle pure-black neutral surfaces (`#000000`) for AMOLED screens while keeping any of the **5 accent palettes** (Royal Gold, Turquoise Blue, Emerald Green, Lilac Purple, Amber Orange)
  - Full Persian RTL support with **Vazirmatn** typography and persistent preferences
- **Hardened In-App Android Updater (GitHub Releases)**:
  - Fail-fast permanent release keystore enforcement in CI
  - Mandatory **SHA-256 verification** against `checksums.txt` before launching Android `FileProvider` install intent
  - Automatic install resume upon returning from unknown-sources permission (`AppLifecycleState.resumed`)
- **Zero Commercial Bloat**: No ads, no coins, no IAP, no sign-ups, no tracking

### 🎮 Included Games
- **Takht-e Jamshid (`تخت جمشید`) — Persian Backgammon** *(Available)*:
  - Pure Dart rule engine (`lib/games/takht_e_jamshid/engine/`), 2-player pass-and-play with 180° Tabletop Mode, 3-level offline AI (Easy, Medium, Hard 2-ply Expectiminimax on Isolate), 4 handcrafted board themes, 120Hz animations, full-turn undo, match scoreboard, and automatic session persistence.
- **Snakes & Ladders (`مار و پله`)** *(Coming Soon)*
- **Ludo / Mench (`منچ`)** *(Coming Soon)*

### 🛠 Project Structure
```text
lib/
├── main.dart                      # MiniGameApp root (ThemeMode, Accent, AMOLED & Hub)
├── core/
│   ├── config/app_config.dart     # Central branding, version & GitHub Releases URL config
│   ├── orientation/               # Portrait/Landscape orientation helper
│   ├── sound/                     # Android SoundPool & Web Audio backends
│   ├── storage/                   # SharedPreferences & localStorage persistence
│   ├── theme/                     # AppTheme (Light/Dark/AMOLED/5 accents) & BoardTheme
│   ├── update/                    # SemVer, SHA-256 ChecksumVerifier & Android APK installer
│   ├── utils/                     # Persian numeral & text helpers
│   └── widgets/                   # Shared DiceTray, DiceColorPicker, UpdateCheckRow & Dialog
├── hub/                           # Portrait HubScreen, HubSettingsSheet & GameRegistry
└── games/
    └── takht_e_jamshid/           # First game module: Backgammon engine & UI
test/                              # 64 unit & widget tests (rules, match, v1.1..v1.6)
.github/workflows/                 # CI + GitHub Pages deploy & signed APK + SHA-256 release
```

### 🚀 Running & Building
```bash
flutter pub get
flutter analyze
flutter test          # 64 unit & widget tests
flutter run
flutter build apk --release --split-per-abi
```

### 📜 License
Licensed under the [MIT License](LICENSE) — Copyright © 2026 **Mohammad Moharrami (محمد محرمی)**.
