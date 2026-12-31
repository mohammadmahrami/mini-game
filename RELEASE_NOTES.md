# Mini Game — نسخه 2.3.1 | Mini Game v2.3.1

**ناشر و تولیدکننده: محمد محرمی | Publisher & Creator: Mohammad Moharrami**

---

## 🇮🇷 فارسی

انتشار نسخه **`v2.3.1`** مجموعه بازی‌های آفلاین و بدون تبلیغ **Mini Game** با 4 بهبود دقیق در تجربه کاربری، انیمیشن و روانی 120 هرتز.

### مهم‌ترین تغییرات نسخه 2.3.1
- **حذف بازی ذخیره‌شده برای تمام 8 بازی**: امکان پاک‌کردن بازی نیمه‌تمام با پنجره تأیید کوتاه در لابی تخت جمشید، شطرنج، چهار در یک، اتللو، مار و پله (کلاسیک و چالشی)، منچ، حکم و نوار بالای بازی 2048.
- **مار و پله — سرعت طبیعی و حرکت خانه به خانه**: مکث طبیعی هوش مصنوعی پیش از پرتاب تاس (~900ms)، انیمیشن چرخش تاس (~660ms)، پرش خانه به خانه با قوس نرم (~250ms برای هر خانه)، مکث کوتاه و سر خوردن نرم روی مسیر مار و نردبان (~620ms) و انیمیشن واضح جابه‌جایی در حالت چالشی (~520ms).
- **حکم — کارت‌های تصویری شاه، بی‌بی و سرباز**: طراحی وکتوری و متقارن **شاه (K)**، **بی‌بی (Q)** و **سرباز (J)** در هر 4 خال، آیکون‌های وکتوری تیز و بدون پرش در گوشه‌ها، چیدمان کلاسیک خال‌ها (`2` تا `10`) و نشان ویژه تک (A) با رندر سبک 120 هرتز.
- **بازگشت روانی 120 هرتز مشابه نسخه 2.1**: حذف کامل باقی‌مانده‌های `BackdropFilter` از `LiquidGlassCard` و `LiquidGlassSheet`، کاهش سایه‌های سنگین، حذف `Opacity` در ورود کارت‌ها و استفاده از `SlideTransition` سبک در جابه‌جایی صفحه‌ها (منوها، اعلان‌ها، تنظیمات و دیالوگ آپدیت).

### کدام فایل نصب اندروید را دانلود کنم؟
- **`mini-game-v2.3.1-arm64-v8a.apk`** — **پیشنهاد اصلی** برای گوشی‌های اندرویدی 64 بیتی امروزی.
- **`mini-game-v2.3.1-armeabi-v7a.apk`** — برای گوشی‌های اندرویدی قدیمی‌تر (32 بیتی).
- **`checksums.txt`** — فایل هش SHA-256 جهت بررسی اصالت خودکار در آپدیت درون‌برنامه‌ای.

---

## 🇬🇧 English

Release **`v2.3.1`** of **Mini Game** — the 100% offline, ad-free 8-game Flutter suite — focused strictly on 4 UX, animation, and 120Hz fluidity refinements.

### Highlights in v2.3.1
- **Discard / Delete Saved Game for ALL 8 Modes**: confirmable delete button in every saved-game resume banner (Takht-e Jamshid, Chess, Connect 4, Othello, Snakes & Ladders Classic & Challenge, Mensch, Hokm) and the 2048 header.
- **Snakes & Ladders — Natural Human-Readable Pacing**: relaxed AI pre-roll delay (~900ms), tumbling dice roll (~660ms), post-roll pause (~400ms), square-by-square hop animation (~250ms/step), pre-slide pause (~400ms) + smooth curved snake/ladder glide (~620ms), and clear Challenge Mode shift transition (~520ms) with clean timer cancellation on exit.
- **Hokm — Illustrated Court Cards & Crisp Vector Pips**: lightweight symmetrical `CustomPainter` court art for **King (`K`)**, **Queen (`Q`)**, and **Jack (`J`)** across all 4 suits, zero-jitter vector suit icons, classic pip grids (`2–10`), Ace medallion, dual corner indices, and `RepaintBoundary` caching.
- **True Pre-v2.2 (v2.1-Level) 120Hz Smoothness**: removed the remaining `BackdropFilter` paths inside `LiquidGlassCard` and `LiquidGlassSheet`, tightened shadow radii, dropped `Opacity`/`FadeTransition` offscreen layers on Hub cards and route transitions, and kept the static backdrop isolated inside `RepaintBoundary`.

### Downloads
- **`mini-game-v2.3.1-arm64-v8a.apk`** — **Recommended** for modern 64-bit Android devices.
- **`mini-game-v2.3.1-armeabi-v7a.apk`** — For older 32-bit Android devices.
- **`checksums.txt`** — SHA-256 digests verified automatically by the in-app updater.
