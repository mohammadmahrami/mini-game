<div align="center">

  <img src="screenshots/app_icon.png" width="128" height="128" alt="آیکن تخت جمشید — Takht-e Jamshid App Icon" />

  <h1>Mini Game</h1>
  <h3>تخت جمشید و مجموعه بازی‌های آفلاین ایرانی</h3>

  <p>
    <strong>اپلیکیشن جامع بازی‌های آفلاین و خصوصی — شامل تخته‌نرد ایرانی «تخت جمشید»</strong><br />
    <sub>ناشر و تولیدکننده: <strong>محمد محرمی</strong> &bull; Publisher &amp; Creator: <strong>Mohammad Moharrami</strong></sub>
  </p>

  <p>
    <a href="https://github.com/mohammadmahrami/takht-e-jamshid/releases/latest">
      <img src="https://img.shields.io/github/v/release/mohammadmahrami/takht-e-jamshid?style=for-the-badge&color=D9A648&label=Release" alt="Latest Release" />
    </a>
    <a href="https://mohammadmahrami.github.io/takht-e-jamshid/">
      <img src="https://img.shields.io/badge/Play_Online-Web_App-21A669?style=for-the-badge&logo=googlechrome&logoColor=white" alt="Play Online" />
    </a>
    <a href="https://github.com/mohammadmahrami/takht-e-jamshid/actions/workflows/ci_and_pages.yml">
      <img src="https://img.shields.io/github/actions/workflow/status/mohammadmahrami/takht-e-jamshid/ci_and_pages.yml?style=for-the-badge&label=CI" alt="CI Status" />
    </a>
    <a href="LICENSE">
      <img src="https://img.shields.io/badge/License-MIT-blue?style=for-the-badge" alt="MIT License" />
    </a>
  </p>

  <p>
    <a href="https://mohammadmahrami.github.io/takht-e-jamshid/"><strong>🎮 اجرای نسخه وب (آیفون و همه گوشی‌ها)</strong></a>
    &nbsp;&bull;&nbsp;
    <a href="https://github.com/mohammadmahrami/takht-e-jamshid/releases/latest"><strong>📲 دانلود آخرین نسخه اندروید (APK)</strong></a>
  </p>

  <p>
    <a href="#فارسی"><strong>فارسی</strong></a>
    &nbsp;&bull;&nbsp;
    <a href="#english"><strong>English</strong></a>
  </p>

</div>

---

<a name="فارسی"></a>
## <img src="screenshots/lion_and_sun_flag.png" width="30" align="absmiddle" alt="پرچم شیر و خورشید" /> معرفی بازی (فارسی)

**تخت جمشید** یک اپلیکیشن تخته‌نرد ایرانی آفلاین (دونفره روی یک گوشی و تک‌نفره در برابر هوش مصنوعی) است که با الهام از هنر **خاتم‌کاری** و چوب دست‌ساز ایرانی طراحی شده و با **Flutter** ساخته شده است. این برنامه کاملاً رایگان، خصوصی و بدون هرگونه تبلیغ، سکه، خرید درون‌برنامه‌ای یا ثبت‌نام عمومی است.

### ✨ امکانات کلیدی (نسخه v1.5.0)
- **دارک‌مود، لایت‌مود و تم‌های رنگی دلخواه (`lib/core/theme/app_theme.dart`)**:
  - انتخاب حالت روشنایی (**سیستم، تاریک، روشن**) و **۵ پالت رنگی هماهنگ** (**طلایی سلطنتی، آبی فیروزه‌ای، سبز زمردی، بنفش یاسی، نارنجی کهربایی**) با پیش‌نمایش زنده در تنظیمات Hub و ذخیره‌سازی دائمی
  - حفظ کامل ظاهر و ۴ تم بومی تخته در بازی **تخت جمشید**
- **تثبیت امضای دائمی Release (Fail-Fast)**:
  - بررسی سخت‌گیرانه هر ۴ Secret کلید امضا در `.github/workflows/release_apk.yml` تا دیگر هیچ‌گاه APK با کلید `debug` منتشر نشود
  - راهنمای واضح فارسی در دیالوگ آپدیت برای نصب یک‌باره روی نسخه‌های قدیمی‌تر قبل از امضای دائمی (`v1.3` / `v1.4`)
- **ساختار ماژولار «Mini Game» با صفحه اصلی عمودی (Portrait Hub)**:
  - صفحه اصلی مدرن عمودی با رجیستری مرکزی بازی‌ها (`GameRegistry`)، بازی فعال **«تخت جمشید»** و جایگاه بازی‌های آینده (مثل مار و پله و منچ)
  - تغییر خودکار جهت صفحه (عمودی در Hub، افقی در تخت جمشید، بازگشت خودکار به عمودی هنگام خروج)
  - تنظیمات عمومی مشترک (صدا، رنگ تاس و بررسی به‌روزرسانی) در هدر صفحه اصلی
- **امنیت و پایداری به‌روزرسانی درون‌برنامه‌ای (اندروید)**:
  - تولید خودکار `checksums.txt` (هش SHA-256) در GitHub Release و بررسی اجباری صحت فایل APK قبل از نصب
  - ادامه خودکار نصب پس از بازگشت کاربر از صفحه مجوز «نصب از منابع ناشناس» (`AppLifecycleState.resumed`) + دکمه «ادامه نصب»
- **قوانین دقیق تخته‌نرد ایرانی** (موتور مستقل Pure Dart در `lib/games/takht_e_jamshid/engine/`):
  - قرعه تک‌تاس شروع بازی (Opening Roll) و چیدمان استاندارد (۱۵ مهره سفید و ۱۵ مهره مشکی)
  - تاس جفت معادل ۴ حرکت، زدن مهره تک حریف (Blot) و الزام ورود از بار (Bar)
  - خروج مهره (Bearing Off) فقط وقتی همه مهره‌ها در خانه خودی باشند
  - الزام بازی کردن حداکثر تاس‌ها و تاس بزرگ‌تر در صورت امکان
  - تشخیص دقیق پایان دست: **برد عادی (+۱)**، **مارس (+۲)** و **سگ‌مارس (+۳)**
- **حالت بازی با هوش مصنوعی آفلاین (۳ سطح)**:
  - **ساده**، **متوسط** و **سخت** (موتور Expectiminimax عمق ۲ با اجرا روی Background Isolate برای حفظ روانی ۱۲۰ هرتز)
  - تاس ریختن خودکار هوش مصنوعی در نوبت خود و قرعه شروع
- **طراحی بهینه موبایل افقی و تمام‌صفحه (`immersiveSticky`)**:
  - ستون کناری لمسی (Thumb-zone) برای دسترسی راحت و حداکثر ارتفاع تخته
  - دکمه لمسی تاس (Tap-to-Roll) و نشانگر طلایی نوبت مستقیم روی تخته
  - **حالت رومیزی (Tabletop Mode)** با چرخش ۱۸۰ درجه کارت و دکمه تاس بازیکن دوم برای بازی روبه‌روی هم
- **به‌روزرسانی درون‌برنامه‌ای اندروید (GitHub Releases)**:
  - بررسی خودکار غیرمسدودکننده (روزی یک‌بار) و دکمه دستی «بررسی به‌روزرسانی» در تنظیمات
  - دانلود APK منطبق با معماری گوشی با نوار پیشرفت و نصب مستقیم از داخل برنامه
- **ذخیره‌سازی خودکار و برگشت کامل حرکت (Full-Turn Undo)**:
  - حفظ بازی نیمه‌تمام، پشته برگشت حرکت وسط نوبت، نام بازیکن‌ها، رنگ تاس و وضعیت صدا
- **فونت فارسی Vazirmatn**، **۴ تم اصیل ایرانی** و **۴ رنگ قابل انتخاب برای تاس** (**عاجی، قرمز، آبی، مشکی-طلایی**)
- **صداگذاری چوبی اختصاصی** با `SoundPool` بومی در اندروید و Web Audio در وب + دکمه بی‌صدا کردن
- **نام بازیکن‌ها، هدف مسابقه (۳، ۵ یا ۷ امتیاز) و جدول امتیاز دست‌به‌دست**

### 🎨 چهار تم اصیل تخته
1. **چوب کلاسیک خاتم‌کاری** — چوب گردوی گرم با حاشیه خاتم و مهره‌های عاجی و مشکی
2. **فیروزه‌ای ایرانی** — الهام‌گرفته از کاشی‌کاری فیروزه‌ای و طیف‌های طلایی و کرم
3. **شب تخت جمشید** — سنگ تیره و طلایی با حاشیه طلایی مهره‌ها برای خوانایی بالا
4. **سبز نمدی قهوه‌خانه‌ای** — سبز نمدی با خانه‌های کرم و عنابی و قاب چوب گردو

### 🖼 اسکرین‌شات‌ها

| صفحه شروع و انتخاب ۴ تم | صفحه بازی و دکمه‌های پایان نوبت / برگشت (۲) |
| :---: | :---: |
| ![صفحه شروع](screenshots/home_themes.png) | ![تخته نهایی](screenshots/board_final.png) |

| جدول امتیاز مسابقه | چوب کلاسیک خاتم‌کاری |
| :---: | :---: |
| ![جدول امتیاز](screenshots/scoreboard.png) | ![تم چوب کلاسیک خاتم‌کاری](screenshots/theme_classic_wood.png) |

| فیروزه‌ای ایرانی | شب تخت جمشید |
| :---: | :---: |
| ![تم فیروزه‌ای ایرانی](screenshots/theme_persian_turquoise.png) | ![تم شب تخت جمشید](screenshots/theme_persepolis_night.png) |

| سبز نمدی قهوه‌خانه‌ای |
| :---: |
| ![تم سبز نمدی قهوه‌خانه‌ای](screenshots/theme_ghahvekhaneh_green.png) |

### 🌐 بازی آنلاین در مرورگر (آیفون و همه گوشی‌ها)
برای بازی بدون نیاز به نصب روی آیفون، اندروید یا کامپیوتر، لینک زیر را باز کنید:

**https://mohammadmahrami.github.io/takht-e-jamshid/**

- در **آیفون (Safari)**، گوشی را افقی بچرخانید؛ صدا با اولین لمس فعال می‌شود.
- **افزودن به صفحه اصلی (PWA تمام‌صفحه):** در Safari روی دکمه **Share** بزنید و گزینه **Add to Home Screen** را انتخاب کنید.

### 📲 نصب روی گوشی اندروید
1. از بخش **[Releases](https://github.com/mohammadmahrami/takht-e-jamshid/releases/latest)** فایل **`takht-e-jamshid-v1.5.0-arm64-v8a.apk`** (پیشنهادی برای گوشی‌های ۶۴ بیتی امروزی) را دانلود کنید.
2. برای گوشی‌های قدیمی‌تر (۳۲ بیتی)، فایل **`takht-e-jamshid-v1.5.0-armeabi-v7a.apk`** را نصب کنید.
3. فایل APK را باز کنید و اجازه نصب را تأیید نمایید.
   > **نکته برای کاربران نسخه‌های قدیمی (`v1.3` / `v1.4`):** از نسخه `v1.5.0` کلید امضای دائمی Release اجباری شده است؛ اگر هنگام نصب روی نسخه قدیمی‌تر خطای عدم تطابق امضا دیدید، یک‌بار نسخه قبلی را پاک کرده و این نسخه را نصب کنید. از این پس همه آپدیت‌ها مستقیم و بدون حذف نصب می‌شوند.

### 🔐 راهنمای کلید امضای دائمی اندروید (Release Keystore)
برای اینکه آپدیت‌های درون‌برنامه‌ای اندروید بدون خطای عدم تطابق امضا (`signature mismatch`) و بدون پاک شدن اطلاعات روی نسخه قبلی نصب شوند، **همه نسخه‌ها باید با یک Keystore ثابت امضا شوند**:

1. ساخت کلید دائمی (فقط یک‌بار و ذخیره در جای امن خارج از گیت):
   ```bash
   keytool -genkey -v -keystore mini-game-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias minigame
   ```
2. تبدیل فایل کلید به Base64 (در PowerShell ویندوز):
   ```powershell
   [Convert]::ToBase64String([IO.File]::ReadAllBytes("mini-game-release.jks"))
   ```
3. افزودن ۴ Secret در گیت‌هاب (**Settings → Secrets and variables → Actions**):
   - `TAKHTEH_KEYSTORE_BASE64`
   - `TAKHTEH_KEYSTORE_PASSWORD`
   - `TAKHTEH_KEY_ALIAS`
   - `TAKHTEH_KEY_PASSWORD`

### 🔁 راهنمای تغییر نام مخزن گیت‌هاب به `mini-game` (بدون از کار افتادن آپدیتر)
1. در گیت‌هاب از **Settings → General → Repository name** نام مخزن را به `mini-game` تغییر دهید (گیت‌هاب به‌صورت خودکار درخواست‌های API نام قبلی `takht-e-jamshid` را ریدایرکت می‌کند تا نسخه‌های قبلی کاربران همچنان آپدیت بگیرند).
2. در فایل `lib/core/config/app_config.dart` مقدار `AppConfig.githubRepo` را از `'takht-e-jamshid'` به `'mini-game'` تغییر دهید.
3. در `web/manifest.json` مقدار `id` را به `"/mini-game/"` تغییر دهید.
4. در `.github/workflows/ci_and_pages.yml` مقدار `--base-href` را به `'/mini-game/'` به‌روز کنید.
5. `applicationId` اندروید (`com.takhteh.persian_backgammon`) را تغییر ندهید تا آپدیت روی نسخه فعلی کاربران بدون حذف برنامه نصب شود.

### 🛠 اجرای پروژه و تست (برای توسعه‌دهندگان)
```bash
flutter pub get
flutter analyze
flutter test          # 59 unit & widget tests
flutter run
flutter build apk --release --split-per-abi
```

---

<a name="english"></a>
## 🇬🇧 Takht-e Jamshid — Persian Backgammon (English)

**Takht-e Jamshid** is an offline Persian Backgammon app (2-player pass-and-play & single-player vs. built-in AI) inspired by traditional Iranian **Khatamkari** marquetry and handcrafted walnut wood boards, built with **Flutter**. It is private, completely ad-free, and contains no coins, in-app purchases, or public sign-ups.

- **Publisher & Creator:** Mohammad Moharrami (**محمد محرمی**)

### ✨ Key Features (v1.5.0)
- **Light / Dark / System Mode & 5 Curated Accent Palettes** (`lib/core/theme/app_theme.dart`) with live preview in Hub settings and persistent preferences (while preserving Takht-e Jamshid's 4 handcrafted board themes)
- **Fail-Fast Permanent Release Keystore Signing** in `.github/workflows/release_apk.yml` + clear one-time migration note in the update dialog for older pre-permanent-signing builds (`v1.3` / `v1.4`)
- **Portrait Mini Game Hub & `PopScope` Orientation Guard** ensuring Android Back always restores `portraitUp` cleanly
- **Accurate Persian Backgammon Engine** (pure Dart, decoupled under `lib/games/takht_e_jamshid/engine/`):
  - Opening single-die roll (`قرعه تک‌تاس`) and standard starting layout
  - Doubles count as 4 moves, blot hitting, and mandatory bar re-entry
  - Bearing off rules (exact & overshoot), max-dice & higher-die mandatory play
  - Exact win classification: **Normal (+1)**, **Gammon / مارس (+2)**, and **Backgammon / سگ‌مارس (+3)**
- **Offline Single-Player AI (3 Levels)**:
  - **Easy**, **Medium**, and **Hard** (2-ply Expectiminimax executed on a background `Isolate` via `compute()` for 120Hz UI smoothness)
  - Automatic AI dice rolling with natural pacing and safe cancellation on exit/reset
- **Mobile Landscape & Immersive UX**:
  - Narrow thumb-zone side control panel with full-height responsive board (`LayoutBuilder` + `AspectRatio`)
  - On-board Tap-to-Roll pill and golden active-turn halo
  - **Tabletop Mode** rotating Black's card, bear-off pocket, and roll pill 180° for face-to-face play
  - Android `immersiveSticky` fullscreen mode and `SafeArea` support
- **In-App Android Updater (GitHub Releases)**:
  - Non-blocking daily check + manual **Check for Updates** button in Settings (disabled on Web/PWA)
  - Downloads architecture-matching APK with progress bar and triggers Android `FileProvider` install intent
- **Automatic Session & Undo Persistence**:
  - Saves unfinished games, mid-turn `_turnUndoStack`, player names, dice color, mute state, and tabletop mode
- **Vazirmatn Persian Font**, **4 Authentic Board Themes**, and **4 Customizable Dice Colors** (Classic Ivory, Ruby Red, Royal Blue, Obsidian Gold)
- **Synthesized Wooden Sound Effects** (native Android `SoundPool` & Web Audio API) with Mute toggle
- **Editable Player Names, Match Target (3, 5, or 7) & Round-by-Round Scoreboard**

### 🛠 Project Structure
```text
lib/
├── main.dart                      # MiniGameApp (Portrait Hub root + shared Theme/DiceColor)
├── core/
│   ├── config/app_config.dart     # Central app metadata & GitHub Releases API config
│   ├── orientation/               # Portrait/Landscape orientation switcher
│   ├── sound/                     # Android SoundPool & Web Audio backends
│   ├── storage/                   # SharedPreferences & localStorage backends
│   ├── theme/                     # BoardPalette, 4 themes, DiceColorId & Vazirmatn ThemeData
│   ├── update/                    # SemVer, SHA-256 ChecksumVerifier & Android APK installer
│   ├── utils/                     # Persian numerals & text helpers
│   └── widgets/                   # Shared DiceTray, DiceColorPicker, UpdateCheckRow & UpdateDialog
├── hub/                           # Portrait Mini Game Hub, HubSettingsSheet & GameRegistry
└── games/
    └── takht_e_jamshid/
        ├── engine/                # Pure Dart Backgammon rules, undo stack, match & 3-level AI
        └── ui/                    # Landscape lobby, GameScreen, AI runner, Board & overlays
test/                              # 59 unit & widget tests (rules, match, v1.1..v1.5)
android/                           # Native Android config (same applicationId), FileProvider & SFX
web/                               # Mini Game PWA manifest, icons & JS bridges
.github/workflows/                 # Automated CI, GitHub Pages deploy & APK + SHA-256 Release
```

### 🚀 Running & Building
```bash
# Fetch dependencies
flutter pub get

# Static analysis & all 59 tests
flutter analyze
flutter test

# Run on a connected device or web
flutter run
flutter run -d chrome

# Build split-per-ABI release APKs
flutter build apk --release --split-per-abi
```

### 📜 License
Licensed under the [MIT License](LICENSE) — Copyright © 2026 **Mohammad Moharrami (محمد محرمی)**.
