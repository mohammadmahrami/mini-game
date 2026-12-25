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

### ✨ ویژگی‌های نسخه `v1.8.0`
- **بزرگ‌تر، خلوت‌تر و سریع‌تر شدن هر ۳ بازی روی موبایل**:
  - **تخت جمشید**: پنل کناری فشرده‌تر، حاشیه کمتر اطراف تخته، منوی آیکونی جمع‌وجور و **حرکت سریع تک‌لمس** (اگر مهره فقط ۱ حرکت مجاز دارد)
  - **مار و پله و منچ**: استفاده حداکثری از عرض گوشی، اعداد پرکنتراست و چیدمان غیرهم‌پوشان چند مهره هم‌خانه در منچ
- **پشتیبانی دو زبانه فارسی (RTL) و انگلیسی (LTR)** با **ارقام همیشه انگلیسی (`0-9`)** در کل برنامه
- **ویبره لمسی سبک (`HapticFeedback`)** با کلید روشن/خاموش و **آمار آفلاین بردها** برای هر ۳ بازی (قابل مشاهده و ریست در Hub)
- **آپدیتر درون‌برنامه‌ای فوق‌سریع اندروید** (دانلود موازی ۴ کانکشنه `HTTP Range` + تأیید SHA-256 روی `Isolate` مجزا)
- **تم‌های Light / Dark / System + دارک کامل (AMOLED مشکی)** با ۵ پالت رنگی و رنگ تاس مشترک

### 🎮 بازی‌های موجود در Mini Game

| بازی | وضعیت | توضیحات |
| :---: | :---: | :--- |
| **تخت جمشید** (تخته‌نرد ایرانی) | ✅ آماده بازی | قوانین کامل تخته‌نرد ایرانی، دونفره (با حالت رومیزی ۱۸۰°)، هوش مصنوعی آفلاین ۳ سطحی (ساده، متوسط، سخت روی Isolate)، قرعه شروع منصفانه، ۴ تم اصیل چوبی/خاتم‌کاری، انیمیشن ۱۲۰ هرتز، برگشت کامل حرکت، دکمه پایان بازی و ذخیره خودکار |
| **مار و پله** | ✅ آماده بازی | تخته کلاسیک ۱۰×۱۰ با رسم اختصاصی مار و نردبان، ۲ تا ۴ نفره (انسان/هوش مصنوعی)، تاس جایزه روی ۶، گزینه شروع با ۶، پایان دقیق ۱۰۰ و ذخیره/ادامه بازی |
| **منچ** | ✅ آماده بازی | تخته کلاسیک ۴ رنگ، ۲ تا ۴ نفره (انسان/هوش مصنوعی هوشمند)، ورود با ۶ و تاس جایزه، زدن مهره، خانه‌های امن ★، رد خودکار نوبت و ذخیره/ادامه بازی |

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
1. از بخش **[Releases](https://github.com/mohammadmahrami/mini-game/releases/latest)** فایل **`mini-game-v1.8.0-arm64-v8a.apk`** (پیشنهادی برای گوشی‌های ۶۴ بیتی امروزی) را دانلود کنید.
2. برای گوشی‌های قدیمی‌تر (۳۲ بیتی)، فایل **`mini-game-v1.8.0-armeabi-v7a.apk`** را نصب کنید.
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

### ✨ Key Features (`v1.8.0`)
- **Larger, Cleaner Mobile UI & Quick Move**: compact side rail with overflow menu & single-tap quick move in Takht-e Jamshid, full-width boards & crisp numerals in Snakes & Ladders and Mensch, non-overlapping multi-pawn layout in Mensch
- **Bilingual FA (RTL) / EN (LTR)** with **always-English digits (`0-9`)** across the entire suite
- **Haptic Feedback & Offline Local Stats** for all 3 games (view & reset in Hub)
- **Fast Parallel In-App Updater**: 4-part HTTP Range downloads + background-Isolate SHA-256 verification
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
