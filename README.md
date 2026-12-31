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

### ✨ ویژگی‌های نسخه `v2.3.1` (حذف بازی ذخیره‌شده، حرکت طبیعی مار و پله، کارت‌های تصویری حکم و روانی 120Hz)
- **حذف بازی ذخیره‌شده برای هر 8 بازی**: امکان پاک‌کردن امن بازی نیمه‌تمام (با پنجره تأیید) در تمام لابی‌ها و نوار بالای 2048
- **مار و پله — حرکت خانه به خانه و طبیعی**: مکث هوش مصنوعی قبل از تاس، چرخش شفاف تاس، پرش یک‌به‌یک بین خانه‌ها، سر خوردن نرم روی مار/نردبان و تغییر واضح حالت چالشی
- **حکم — کارت‌های تصویری شاه، بی‌بی و سرباز**: طراحی وکتوری سبک و تمیز برای `K`، `Q` و `J` در هر 4 خال، چیدمان کلاسیک خال‌ها (`2..10`) و شماره دوگوشه
- **بازگشت روانی 120 هرتزی مشابه `v2.1`**: حذف کامل `BackdropFilter` از تمام کارت‌ها و شیت‌ها (اعلان‌ها، تنظیمات، آمار و دیالوگ آپدیت) و جایگزینی `FadeTransition` مسیرها با `SlideTransition` سبک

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
1. از بخش **[Releases](https://github.com/mohammadmahrami/mini-game/releases/latest)** فایل **`mini-game-v2.3.1-arm64-v8a.apk`** (پیشنهادی برای گوشی‌های 64 بیتی امروزی) را دانلود کنید.
2. برای گوشی‌های قدیمی‌تر (32 بیتی)، فایل **`mini-game-v2.3.1-armeabi-v7a.apk`** را نصب کنید.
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

### ✨ Key Features (`v2.3.1` — Saved Game Discard, Smooth Snakes Pacing, Hokm Court Art & 120Hz Polish)
- **Discard Saved Game Across All 8 Modes**: confirmable delete action directly inside every game lobby (and 2048 header) to clear persisted progress cleanly
- **Snakes & Ladders Human-Readable Pacing**: natural AI pre-roll pause, animated dice tumble, square-by-square hopping, smooth snake/ladder glides & clear Challenge Mode board shift timing
- **Hokm Illustrated Court Cards**: lightweight vector `CustomPainter` King, Queen & Jack artwork across all 4 suits, classic pip layouts (`2..10`), sculpted Ace medallion & dual corner indices
- **True v2.1-Level 120Hz Fluidity**: zero live `BackdropFilter` passes remaining in `LiquidGlassCard`, `LiquidGlassSheet`, announcements, stats, settings & update dialog, plus `SlideTransition`-only route animations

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
