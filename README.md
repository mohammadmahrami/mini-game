# تخت جمشید — تخته‌نرد ایرانی (Takht-e Jamshid — Persian Backgammon)

<p align="center">
  <img src="screenshots/app_icon.png" width="128" alt="آیکن تخت جمشید / Takht-e Jamshid App Icon" />
</p>

<p align="center">
  <strong>ناشر و تولیدکننده: محمد محرمی | Publisher & Creator: Mohammad Moharrami</strong>
</p>

<p align="center">
  <a href="https://mohammadmahrami.github.io/takht-e-jamshid/"><strong>🎮 اجرای نسخه وب (آیفون و همه گوشی‌ها) | Play Online</strong></a>
  &nbsp;•&nbsp;
  <a href="https://github.com/mohammadmahrami/takht-e-jamshid/releases/tag/v1.0.0"><strong>📲 دانلود APK اندروید</strong></a>
</p>

<p align="center">
  <a href="#فارسی">فارسی</a> • <a href="#english">English</a>
</p>

---

<a name="فارسی"></a>
## 🇮🇷 معرفی بازی (فارسی)

**تخت جمشید** یک اپلیکیشن اندروید تخته‌نرد ایرانی دو نفره آفلاین (روی یک گوشی) است که با الهام از هنر **خاتم‌کاری** و چوب دست‌ساز ایرانی طراحی شده و با **Flutter** ساخته شده است. این برنامه کاملاً رایگان، خصوصی و بدون هرگونه تبلیغ، سکه، خرید درون‌برنامه‌ای یا ثبت‌نام عمومی است.

### ✨ امکانات
- **قوانین دقیق تخته‌نرد ایرانی** (موتور منطق بازی کاملاً جدا از رابط کاربری در `lib/engine/`):
  - چیدمان استاندارد شروع (۱۵ مهره سفید و ۱۵ مهره مشکی)
  - تاس جفت معادل ۴ حرکت
  - زدن مهره تک حریف (Blot) و الزام ورود از بار (Bar) قبل از سایر حرکت‌ها
  - خروج مهره (Bearing Off) فقط وقتی همه مهره‌ها در خانه خودی باشند (شامل قوانین دقیق تاس مساوی و بزرگ‌تر)
  - الزام بازی کردن حداکثر تاس‌ها و تاس بزرگ‌تر در صورت امکان
  - تشخیص دقیق پایان دست: **برد عادی (+۱)**، **مارس (+۲)** و **سگ‌مارس (+۳)**
- **ظاهر فارسی، راست‌چین (RTL) و نمای افقی (Landscape)** بهینه برای گوشی‌ها
- **سرعت بالا و انیمیشن‌های روان ۱۲۰ هرتزی**:
  - حرکت سریع و نرم مهره‌ها (`135ms`)، چرخش تاس (`220ms`) و افکت نشستن مهره بدون مسدود کردن لمس بعدی
  - بهینه‌سازی رندر با `RepaintBoundary` برای بافت چوب و حاشیه خاتم‌کاری
- **برگشت حرکت کامل (Full-Turn Undo) و پایان نوبت**:
  - امکان برگرداندن حرکت‌ها یکی‌یکی حتی پس از انجام حرکت آخر نوبت (تا وقتی بازیکن دکمه «پایان نوبت» را نزند یا نفر بعد تاس نیندازد)
  - بازگردانی دقیق تاس مصرف‌شده، مهره زده‌شده و مهره خارج‌شده
- **صداگذاری چوبی + دکمه بی‌صدا کردن**:
  - صداهای کوتاه نشستن مهره، انداختن تاس، زدن مهره حریف، خروج مهره، برگشت حرکت و برد (با `SoundPool` بومی در اندروید و Web Audio در وب)
- **نام بازیکن‌ها، هدف مسابقه و جدول امتیاز**:
  - ویرایش و ذخیره‌سازی نام هر دو بازیکن
  - انتخاب هدف مسابقه (**۳، ۵ یا ۷ امتیاز**) و اعلام برنده کل مسابقه
  - جدول امتیاز دست‌به‌دست (برنده، نوع برد، امتیاز و مجموع) با دکمه‌های «شروع مسابقه جدید» و «پاک‌کردن امتیازها»
- **بخش درباره بازی** با نام **محمد محرمی** به‌عنوان ناشر و تولیدکننده
- **آیکن اختصاصی و تطبیقی اندروید** (مهره عاجی و تاس سه‌بعدی روی چوب گردو با حاشیه خاتم‌کاری)

### 🎨 چهار تم اصیل تخته
در صفحه شروع می‌توانید هر یک از ۴ تم را با پیش‌نمایش کوچک انتخاب و ذخیره کنید:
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
برای بازی بدون نیاز به نصب روی آیفون، اندروید یا کامپیوتر، کافی است لینک زیر را باز کنید:

**https://mohammadmahrami.github.io/takht-e-jamshid/**

- در **آیفون (Safari)**، گوشی را افقی بچرخانید تا تخته به‌صورت کامل و روان نمایش داده شود؛ صدا با اولین لمس فعال می‌شود.
- **افزودن به صفحه اصلی آیفون (تمام‌صفحه):** در Safari روی دکمه **Share** (اشتراک‌گذاری) بزنید و گزینه **Add to Home Screen** (افزودن به صفحه اصلی) را انتخاب کنید تا مثل یک اپ تمام‌صفحه با آیکن اختصاصی اجرا شود.
- هر ۴ تم، نام بازیکن‌ها، جدول امتیاز مسابقه و برگشت کامل حرکت‌ها دقیقاً مثل نسخه اندروید در مرورگر کار می‌کنند و ذخیره می‌شوند.

### 📲 نصب روی گوشی اندروید
1. از بخش **Releases** همین مخزن، فایل سبک **`app-arm64-v8a-release.apk`** (حدود **۱۶.۹ مگابایت** — مناسب بیش از ۹۵٪ گوشی‌های اندرویدی امروزی) را دانلود کنید.
2. اگر گوشی قدیمی‌تر (۳۲ بیتی) دارید و فایل اصلی نصب نشد، **`app-armeabi-v7a-release.apk`** (حدود **۱۴.۸ مگابایت**) را نصب کنید.
3. فایل APK را روی گوشی باز کنید و اجازه نصب از این منبع را بدهید.

### 🛠 اجرای پروژه و ساخت نسخه انتشار (برای توسعه‌دهندگان)
```bash
# دریافت وابستگی‌ها
flutter pub get

# بررسی کد و اجرای تست‌ها
flutter analyze
flutter test

# اجرا روی گوشی متصل
flutter run

# اجرا به‌صورت وب برای پیش‌نمایش
flutter run -d chrome

# ساخت فایل‌های نصب سبک انتشار (تفکیک‌شده بر اساس معماری)
flutter build apk --release --split-per-abi
```

---

<a name="english"></a>
## 🇬🇧 Takht-e Jamshid — Persian Backgammon (English)

**Takht-e Jamshid** is an offline, two-player (pass-and-play) Persian Backgammon Android app inspired by traditional Iranian **Khatamkari** marquetry and handcrafted walnut wood boards, built with **Flutter**. It is private, completely ad-free, and contains no coins, in-app purchases, or public sign-ups.

- **Publisher & Creator:** Mohammad Moharrami (**محمد محرمی**)

### ✨ Features
- **Accurate Persian Backgammon Engine** (completely decoupled from UI under `lib/engine/`):
  - Standard starting layout (15 White and 15 Black checkers)
  - Doubles count as 4 moves
  - Hitting opponent blots and mandatory re-entry from the bar
  - Bearing off allowed only when all checkers are in the home board (exact & overshoot rules)
  - Maximum-dice and higher-die mandatory play rules
  - Exact win classification: **Normal (+1)**, **Gammon / مارس (+2)**, and **Backgammon / سگ‌مارس (+3)**
- **Persian RTL Interface & Landscape Lock** optimized for mobile screens
- **Snappy 120Hz-Friendly Animations**:
  - Fast checker glide (`135ms`), quick dice tumble (`220ms`), and subtle non-blocking landing ripple
  - Static frame grain and Khatamkari borders cached in `RepaintBoundary`
- **Full-Turn Undo & Confirm Turn**:
  - Undo moves one-by-one even after completing the final move of the turn (until tapping **Confirm Turn / پایان نوبت** or rolling the next player's dice)
  - Accurately restores consumed dice, hit blots from the bar, and borne-off checkers
- **Wooden Sound Effects & Mute Toggle**:
  - Lightweight synthesized audio for checker placement, dice rolls, hits, bearing off, undo, and wins (native Android `SoundPool` and Web Audio API)
- **Editable Player Names, Match Target & Scoreboard**:
  - Persistent player names (`SharedPreferences` on Android / `localStorage` on Web)
  - Selectable match target (**3, 5, or 7 points**) with automatic match winner announcement
  - Round-by-round scoreboard dialog with **New Match** and **Clear Scores** controls
- **About Dialog** crediting **Mohammad Moharrami (محمد محرمی)** as publisher & creator
- **Custom Adaptive Android Launcher Icon** featuring an ivory checker and 3D die on walnut wood framed by Khatamkari inlay

### 🎨 Four Authentic Themes
Selectable with live miniature previews on the home screen (and persisted across sessions):
1. **Classic Khatam Wood (`چوب کلاسیک خاتم‌کاری`)** — Warm walnut wood with Khatamkari border and ivory/ebony checkers
2. **Persian Turquoise (`فیروزه‌ای ایرانی`)** — Iranian turquoise tile tones paired with sand-gold accents
3. **Persepolis Night (`شب تخت جمشید`)** — Dark stone and gold with gold-rimmed checkers for crisp legibility
4. **Teahouse Felt Green (`سبز نمدی قهوه‌خانه‌ای`)** — Classic green felt with crimson and cream points in a walnut frame

### 🖼 Screenshots

| Home Screen & 4 Theme Previews | Game Board (`Confirm Turn` & `Undo (2)`) |
| :---: | :---: |
| ![Home Screen](screenshots/home_themes.png) | ![Final Board](screenshots/board_final.png) |

| Match Scoreboard | Classic Khatam Wood |
| :---: | :---: |
| ![Scoreboard](screenshots/scoreboard.png) | ![Classic Khatam Wood](screenshots/theme_classic_wood.png) |

| Persian Turquoise | Persepolis Night |
| :---: | :---: |
| ![Persian Turquoise](screenshots/theme_persian_turquoise.png) | ![Persepolis Night](screenshots/theme_persepolis_night.png) |

| Teahouse Felt Green |
| :---: |
| ![Teahouse Felt Green](screenshots/theme_ghahvekhaneh_green.png) |

### 🌐 Play in Browser (iPhone & All Devices)
Friends can play immediately without installing anything by opening:

**https://mohammadmahrami.github.io/takht-e-jamshid/**

- On **iPhone (Safari)**, rotate the phone to landscape for the best full-board experience; wooden sound effects unlock automatically on the first touch.
- **Add to Home Screen (Fullscreen PWA):** Tap **Share** in Safari → **Add to Home Screen** to launch Takht-e Jamshid fullscreen with its custom app icon.
- All 4 themes, editable persisted player names, match scoreboard, and full-turn Undo work just like the Android app.

### 📲 Android Installation
1. Open the **Releases** section of this repository and download **`app-arm64-v8a-release.apk`** (~**16.9 MB**, recommended for most modern 64-bit Android phones).
2. For older 32-bit Android devices, download **`app-armeabi-v7a-release.apk`** (~**14.8 MB**).
3. Open the APK on your phone and allow installation from unknown sources when prompted.

### 🛠 Project Structure
```text
lib/
├── engine/          # Pure Dart Backgammon rules, board state, undo & match controller
├── ui/
│   ├── board_theme.dart
│   ├── screens/     # HomeScreen & GameScreen (Persian RTL, Landscape)
│   ├── sound/       # Zero-dependency Web Audio & Android SoundPool backends
│   ├── storage/     # Zero-dependency localStorage & SharedPreferences backends
│   └── widgets/     # Board, Khatamkari painter, Checkers, Dice, Scoreboard, About
test/                # Unit tests for rules/undo/match logic & landscape widget tests
screenshots/         # App icon, Home, Board, Scoreboard & 4 theme screenshots
android/             # Native Android config, adaptive icons & SoundPool WAV effects
web/                 # Web preview host, sound & localStorage bridges
```

### 🚀 Running & Building
```bash
# Fetch dependencies
flutter pub get

# Analyze code and run all 24 tests
flutter analyze
flutter test

# Run on a connected Android device
flutter run

# Run web preview
flutter run -d chrome

# Build optimized split-per-ABI release APKs (R8 + resource shrinking)
flutter build apk --release --split-per-abi
```

### 📜 License & Notice
Private/personal showcase release by **Mohammad Moharrami (محمد محرمی)**. No ads, no monetization, no external tracking.
