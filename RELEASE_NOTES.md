# Mini Game — نسخه 2.3.0 | Mini Game v2.3.0

**ناشر و تولیدکننده: محمد محرمی | Publisher & Creator: Mohammad Moharrami**

---

## 🇮🇷 فارسی

انتشار نسخه **`v2.3.0`** مجموعه بازی‌های آفلاین و بدون تبلیغ **Mini Game** با حالت چالشی مار و پله، میز مدرن 4 نفره حکم، تاریخچه PGN شطرنج، کنترل کیبورد 2048، روانی کامل 120 هرتز و سخت‌سازی امنیتی.

### مهم‌ترین تغییرات نسخه 2.3.0
- **مار و پله — حالت چالشی جدید (جابه‌جایی پویا)**: امکان انتخاب بین «کلاسیک» و «حالت چالشی»؛ در حالت چالشی بعد از هر پرتاب تاس، جای تمام مارها و نردبان‌ها بدون حلقه یا تداخل با انیمیشن تغییر می‌کند.
- **حکم — میز مدرن 4 نفره**: نمایش کارت‌های بسته و تعداد کارت‌های باقی‌مانده یار و دو حریف، انیمیشن پخش کارت، برداشتن کارت از دست حریف، حرکت به مرکز و جمع‌شدن دست به سمت تیم برنده، نشان **«برش»** و دکمه **«دست قبلی»**.
- **شطرنج — تاریخچه حرکت‌ها (SAN) و خروجی PGN**: نوار اسکرول حرکت‌ها با نماد استاندارد شطرنج و کپی سریع کل بازی با فرمت `PGN`.
- **2048 — کنترل با کیبورد**: پشتیبانی از کلیدهای جهت‌نما (`↑ ↓ ← →`) و `WASD` در نسخه وب و دسکتاپ با حفظ جهت درست در هر دو زبان فارسی و انگلیسی.
- **روانی کامل 120 هرتز در لیکوئید گلس و منوها**: ماژولار شدن `lib/core/widgets/glass/`، حذف کامل بلورهای سنگین لحظه‌ای از کارت‌ها و شیت‌ها، حذف لایه‌های اضافی `Opacity` و ایزوله‌سازی با `RepaintBoundary`.
- **سخت‌سازی امنیتی کامل**: لیست سفید دقیق آدرس مخزن گیت‌هاب در آپدیتر و اعلان‌ها، بررسی HTTPS و SHA-256، و اعتبارسنجی امن تمام وضعیت‌های ذخیره‌شده بازی‌ها در برابر داده‌های معیوب.

### کدام فایل نصب اندروید را دانلود کنم؟
- **`mini-game-v2.3.0-arm64-v8a.apk`** — **پیشنهاد اصلی** برای گوشی‌های اندرویدی 64 بیتی امروزی.
- **`mini-game-v2.3.0-armeabi-v7a.apk`** — برای گوشی‌های اندرویدی قدیمی‌تر (32 بیتی).
- **`checksums.txt`** — فایل هش SHA-256 جهت بررسی اصالت خودکار در آپدیت درون‌برنامه‌ای.

---

## 🇬🇧 English

Release **`v2.3.0`** of **Mini Game** — the 100% offline, ad-free 8-game Flutter suite — bringing Shifting Challenge Mode to Snakes & Ladders, a modernized 4-seat Hokm room, Chess SAN/PGN export, 2048 keyboard controls, locked 120Hz Liquid Glass fluidity, and a full security hardening pass.

### Highlights in v2.3.0
- **Snakes & Ladders — Shifting Challenge Mode**: toggle between Classic and Challenge Mode, relocating all snakes and ladders after every dice roll using a cycle-free, overlap-free generator with pulse highlights and full save/resume support.
- **Hokm — Modern 4-Seat Table**: face-down card fans with dynamic card counts for Partner (North) and Opponents (West/East), dealing/pickup/slide/trick-sweep animations, **Trump Cut** flash badge, and **Last Trick** viewer.
- **Chess — SAN Move History & PGN Copy**: compact live algebraic move list plus one-tap **PGN** clipboard export.
- **2048 — Desktop/Web Keyboard Bindings**: Arrow keys and `WASD` support that consistently maps physical Left/Right across both RTL and LTR locales.
- **120Hz Liquid Glass & Menu Fluidity**: modularized `lib/core/widgets/glass/` architecture with zero live `BackdropFilter` passes in scrolling lists/sheets, eliminated redundant `Opacity` layers, and `RepaintBoundary` isolation.
- **Security Hardening**: strict `mohammadmahrami/mini-game` HTTPS host/path allowlisting for updates and announcements, redirect host checks, safe filename/size caps, and resilient bounds-checked JSON deserialization across all 8 games.

### Downloads
- **`mini-game-v2.3.0-arm64-v8a.apk`** — **Recommended** for modern 64-bit Android devices.
- **`mini-game-v2.3.0-armeabi-v7a.apk`** — For older 32-bit Android devices.
- **`checksums.txt`** — SHA-256 digests verified automatically by the in-app updater.
