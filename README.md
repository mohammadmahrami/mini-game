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

### ✨ ویژگی‌های نسخه `v2.3.0` (حالت چالشی، میز 4 نفره حکم، PGN شطرنج و روانی 120Hz)
- **8 بازی کامل آفلاین در Mini Game Hub**:
  - **حکم (Hokm — ارتقایافته در 2.3!)**: میز مدرن 4 نفره با نمایش کارت‌های بسته یار و حریفان، انیمیشن پخش، برداشتن و جمع‌کردن دست‌ها، نشان **«برش»**، دکمه **«دست قبلی»**، کت (+2)، حاکم‌کت (+3) و ذخیره بازی
  - **2048 (ارتقایافته در 2.3!)**: کنترل لمسی + کلیدهای جهت‌نما و `WASD` برای وب و دسکتاپ، برگشت یک حرکت و ذخیره رکورد
  - **تخت جمشید (تخته‌نرد ایرانی)**: لابی عمودی، نمایش سبز مقصدهای مجاز با عدد تاس، 4 تم چوبی/خاتم‌کاری و هوش مصنوعی 3 سطحی
  - **شطرنج (Chess — ارتقایافته در 2.3!)**: نوار تاریخچه حرکت‌ها (`SAN`) + دکمه کپی یک‌ضرب `PGN`، مهره‌های مجسمه‌ای نظامی/کلاسیک/مدرن/سلطنتی، کتابچه شروع، راهنما و هوش مصنوعی Minimax روی `Isolate`
  - **مار و پله (حالت چالشی جدید در 2.3!)**: حالت **کلاسیک** + **حالت چالشی پویا** (جابه‌جایی تصادفی و متعادل مارها و نردبان‌ها بعد از هر پرتاب تاس با انیمیشن تغییر صفحه)، 2 تا 4 نفره
  - **منچ**: تخته کلاسیک 4 رنگ، 2 تا 4 نفره، خانه‌های امن ستاره‌دار، انتخاب رنگ تاس در لابی و چیدمان غیرهم‌پوشان
  - **چهار در یک (Connect 4)**: شبکه 7x6، انیمیشن سقوط، راهنمای هوشمند، کانفتی برد و هوش مصنوعی Minimax
  - **اتللو (Othello / Reversi)**: صفحه 8x8، انیمیشن برگشت مهره، پیش‌نمایش تعداد برگشت، راهنمای هوشمند و کانفتی برد
- **روانی خالص 120 هرتز + Liquid Glass ماژولار**: تم **آبی کریستالی** با پس‌زمینه موج شیشه‌ای سه‌بعدی، حذف کامل بلورهای سنگین لحظه‌ای از کارت‌ها و شیت‌ها، 6 رنگ تم، دارک/لایت و AMOLED مشکی خالص
- **امنیت سخت‌گیرانه**: لیست سفید دقیق مخزن گیت‌هاب روی تمام آدرس‌های HTTPS آپدیتر و اعلان‌ها، بررسی SHA-256 و اعتبارسنجی امن تمام فایل‌های ذخیره بازی‌ها

### 🎮 بازی‌های موجود در Mini Game

| بازی | وضعیت | توضیحات |
| :---: | :---: | :--- |
| **حکم** (Hokm) | ✅ جدید | 4 نفره تیمی ایرانی، پخش 5+8 کارت، انتخاب حکم، کت و حاکم‌کت، هوش مصنوعی و ذخیره بازی |
| **2048** | ✅ جدید | پازل آفلاین، برگشت حرکت، ذخیره رکورد و ادامه بازی |
| **تخت جمشید** (تخته‌نرد ایرانی) | ✅ آماده بازی | لابی عمودی، قوانین کامل، دونفره و هوش مصنوعی 3 سطحی، هایلایت سبز مقصدها، 4 تم چوبی/خاتم‌کاری |
| **شطرنج** (Chess) | ✅ آماده بازی | مهره‌های نظامی/کلاسیک/مدرن/سلطنتی، کتابچه شروع، راهنما و هوش مصنوعی Isolate |
| **مار و پله** | ✅ آماده بازی | تخته 10x10، 2 تا 4 نفره، تاس جایزه روی 6، انتخاب رنگ تاس در لابی و ذخیره بازی |
| **منچ** | ✅ آماده بازی | تخته 4 رنگ، 2 تا 4 نفره، خانه‌های امن، انتخاب رنگ تاس در لابی و هوش مصنوعی |
| **چهار در یک** (Connect 4) | ✅ آماده بازی | شبکه 7x6، دونفره و هوش مصنوعی Minimax، راهنمای هوشمند و کانفتی برد |
| **اتللو** (Othello) | ✅ آماده بازی | صفحه 8x8، انیمیشن برگشت مهره، پیش‌نمایش تعداد برگشت، راهنمای هوشمند و کانفتی برد |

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
1. از بخش **[Releases](https://github.com/mohammadmahrami/mini-game/releases/latest)** فایل **`mini-game-v2.3.0-arm64-v8a.apk`** (پیشنهادی برای گوشی‌های 64 بیتی امروزی) را دانلود کنید.
2. برای گوشی‌های قدیمی‌تر (32 بیتی)، فایل **`mini-game-v2.3.0-armeabi-v7a.apk`** را نصب کنید.
3. فایل APK را باز کنید و اجازه نصب را تأیید نمایید.
   > **نکته برای آپدیت از نسخه‌های قدیمی (`v1.3` / `v1.4`):** چون از نسخه `v1.5.0` کلید امضای دائمی Release اجباری شده است، اگر هنگام نصب روی نسخه‌های قبل از `v1.5.0` خطای عدم تطابق امضا دیدید، یک‌بار نسخه قبلی را پاک و این نسخه را نصب کنید. آپدیت از `v1.5.0` به نسخه‌های بعدی مستقیم و بدون حذف اطلاعات انجام می‌شود.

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

### ✨ Key Features (`v2.3.0` — Challenge Mode, 4-Seat Hokm, Chess PGN & 120Hz Security Pass)
- **Snakes & Ladders Shifting Challenge Mode**: toggle between Classic and Challenge Mode where all snakes and ladders dynamically relocate after every dice roll (safe generator: never touches 1 or 100, zero loops/overlaps, pulse highlight animation)
- **Modernized 4-Seat Hokm Room**: face-down opponent/partner card fans with live card counts, dealing/pickup/slide/trick-sweep animations, **Trump Cut (`برش`)** badge, and **Last Trick (`دست قبلی`)** review dialog
- **Chess SAN Move History & PGN Export + 2048 Keyboard Support**: scrollable algebraic move strip with one-tap Copy PGN, plus Arrow keys & `WASD` bindings in 2048 (direction-safe across RTL & LTR)
- **Modular 120Hz Liquid Glass**: split `lib/core/widgets/glass/` with pre-layered crystal translucency, zero live `BackdropFilter` stalls in cards/sheets, `RepaintBoundary` isolation, and snappy transitions
- **Full Security Hardening**: strict `mohammadmahrami/mini-game` GitHub URL host/path allowlisting, redirect host verification, APK filename/size guards, and bounds-checked JSON deserialization across all 8 games

### 🎮 Included Games (All 8 Active)
- **Hokm (`حکم`)** — *New*: 4-player Persian team card game with AI & save/resume
- **2048** — *New*: offline swipe puzzle with undo & best score
- **Takht-e Jamshid (`تخت جمشید`)** — Persian Backgammon with portrait lobby, green move highlights, 3-level AI & 4 handcrafted themes
- **Chess (`شطرنج`)** — sculpted Military/Classic/Modern/Royal sets, 5 colors & boards, opening book, Hint & Isolate Minimax AI
- **Snakes & Ladders (`مار و پله`)** — 10x10 board, 2–4 players, lobby dice color picker & save/resume
- **Mensch (`منچ`)** — classic 4-color Ludo, safe zones, lobby dice color picker & AI
- **Connect 4 (`چهار در یک`)** — 7x6 gravity grid, Minimax AI, smart hint & confetti
- **Othello (`اتللو`)** — 8x8 Reversi, flip-count hints, auto turn skip & confetti

### 🛠 Project Structure
```text
lib/
├── main.dart                      # MiniGameApp root (ThemeMode, Accent, AMOLED & Hub)
├── core/
│   ├── announcements/             # Serverless GitHub announcements & What's New dialog
│   ├── config/app_config.dart     # Central branding, version & GitHub Releases URL config
│   ├── haptics/                   # Lightweight haptic feedback toggle service
│   ├── l10n/                      # Bilingual FA (RTL) / EN (LTR) with 0-9 digits
│   ├── orientation/               # Portrait/Landscape orientation helper
│   ├── sound/                     # Android SoundPool & Web Audio backends
│   ├── stats/                     # Offline local win/play counters
│   ├── storage/                   # SharedPreferences, localStorage & JSON backup/restore
│   ├── theme/                     # AppTheme (Light/Dark/AMOLED/6 accents) & BoardTheme
│   ├── update/                    # SemVer, HTTPS guard, Range downloader & SHA-256 verifier
│   ├── utils/                     # Western digit formatting helpers
│   └── widgets/                   # LiquidGlass, WinConfetti, DiceTray & Update dialog
├── hub/                           # Portrait Liquid Glass Hub, Settings, Stats & GameRegistry
└── games/                         # 8 modular offline games:
    ├── hokm/
    ├── game_2048/
    ├── takht_e_jamshid/
    ├── chess/
    ├── snakes_and_ladders/
    ├── mensch/
    ├── connect_four/
    └── othello/
test/                              # 120+ unit & widget tests (rules, AI, security & v1.1..v2.3)
.github/workflows/                 # CI + GitHub Pages deploy & signed APK + SHA-256 release
```

### 🚀 Running & Building
```bash
flutter pub get
flutter analyze
flutter test          # 120+ unit & widget tests
flutter run
flutter build apk --release --split-per-abi
```

### 📜 License
Licensed under the [MIT License](LICENSE) — Copyright © 2026 **Mohammad Moharrami (محمد محرمی)**.
