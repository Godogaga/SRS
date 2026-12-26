# SRS — نظام إدارة محل قطع الغيار

مستودع يضم مخططات **مواصفة متطلبات البرمجيات (SRS)** لنظام إدارة محل قطع الغيار، بصيغة مخططات حالات الاستخدام ومخططات تدفق العمليات (Swimlane / Sequence-style flows)، باللغة العربية.

يغطي النظام ثلاث عمليات رئيسية: البيع المباشر في نقطة البيع (POS)، والطلب والدفع الإلكتروني، وطلبات «تفصيل» القطع عبر الورشة.

> **English summary:** This repository holds the Arabic Software Requirements Specification (SRS) diagrams for a spare-parts store management system: a use case diagram and three workflow diagrams for in-store POS sales, electronic payment, and custom-made ("tafseel") part orders.

📄 **وثيقة SRS الكاملة (Google Docs):**  
https://docs.google.com/document/d/1LDUe_ncnxcZkQGERO5jH1Na-3qLiQbGUKqeaiOKMdJk/edit?usp=sharing

## الروابط المنشورة / Published URLs

- معرض المخططات (GitHub Pages): https://godogaga.github.io/SRS/
- الإصدارات والملفات الجاهزة (GitHub Releases): https://github.com/Godogaga/SRS/releases

| المخطط | العرض المباشر في draw.io | الملف المصدر |
| --- | --- | --- |
| `POS.drawio` | [افتح في draw.io](https://app.diagrams.net/?chrome=0&lightbox=1&nav=1&edit=_blank&title=POS.drawio#Uhttps%3A%2F%2Fraw.githubusercontent.com%2FGodogaga%2FSRS%2Fmain%2FPOS.drawio) | [POS.drawio](https://raw.githubusercontent.com/Godogaga/SRS/main/POS.drawio) |
| `الدفع الالكتروني.drawio` | [افتح في draw.io](https://app.diagrams.net/?chrome=0&lightbox=1&nav=1&edit=_blank&title=%D8%A7%D9%84%D8%AF%D9%81%D8%B9%20%D8%A7%D9%84%D8%A7%D9%84%D9%83%D8%AA%D8%B1%D9%88%D9%86%D9%8A.drawio#Uhttps%3A%2F%2Fraw.githubusercontent.com%2FGodogaga%2FSRS%2Fmain%2F%D8%A7%D9%84%D8%AF%D9%81%D8%B9%20%D8%A7%D9%84%D8%A7%D9%84%D9%83%D8%AA%D8%B1%D9%88%D9%86%D9%8A.drawio) | [الدفع الالكتروني.drawio](https://raw.githubusercontent.com/Godogaga/SRS/main/%D8%A7%D9%84%D8%AF%D9%81%D8%B9%20%D8%A7%D9%84%D8%A7%D9%84%D9%83%D8%AA%D8%B1%D9%88%D9%86%D9%8A.drawio) |
| `تفصيل.drawio` | [افتح في draw.io](https://app.diagrams.net/?chrome=0&lightbox=1&nav=1&edit=_blank&title=%D8%AA%D9%81%D8%B5%D9%8A%D9%84.drawio#Uhttps%3A%2F%2Fraw.githubusercontent.com%2FGodogaga%2FSRS%2Fmain%2F%D8%AA%D9%81%D8%B5%D9%8A%D9%84.drawio) | [تفصيل.drawio](https://raw.githubusercontent.com/Godogaga/SRS/main/%D8%AA%D9%81%D8%B5%D9%8A%D9%84.drawio) |

تُولَّد روابط العرض وملفات PNG / SVG / PDF تلقائيًا عند كل نشر، وتُرفع إلى معرض Pages وإلى أحدث إصدار على GitHub.

## محتويات المستودع

| الملف | النوع | الوصف |
| --- | --- | --- |
| `UseCaseDiagram.jpg` | مخطط حالات الاستخدام | مخطط حالات استخدام النظام بصيغة صورة |
| `POS.drawio` | مخطط تدفق | تدفق البيع عبر نقطة البيع — الأطراف: العميل، الكاشير، النظام |
| `الدفع الالكتروني.drawio` | مخطط تدفق | تدفق الطلب والدفع الإلكتروني — الأطراف: العميل، النظام، بوابة الدفع |
| `تفصيل.drawio` | مخطط تدفق | تدفق طلب تفصيل قطعة مخصصة — الأطراف: العميل، النظام، الورشة |

تم إنشاء ملفات `.drawio` باستخدام [draw.io / diagrams.net](https://app.diagrams.net/) ويمكن فتحها وتعديلها مباشرة في تطبيق سطح المكتب أو عبر المتصفح.

## ملخص التدفقات

### 1. البيع في نقطة البيع (`POS.drawio`)
1. يختار العميل قطعة، ثم يمسح الكاشير الرقم التسلسلي.
2. يتحقق النظام من التوفر: إذا كانت القطعة غير متوفرة يُخطر بعدم التوفر ويمكن إضافة قطعة أخرى؛ وإذا كانت متوفرة يحسب السعر اللحظي.
3. يراجع العميل الإجمالي ويوافق (أو لا يوافق) على الدفع.
4. يسجّل الكاشير الدفع ويتحقق النظام منه: عند الفشل يُخطر بفشل الدفع، وعند النجاح يُنقص كمية المخزون ويُسجّل قيد محاسبي.
5. تُطبع الفاتورة ويُسلّم الكاشير القطع والفاتورة إلى العميل.

### 2. الدفع الإلكتروني (`الدفع الالكتروني.drawio`)
1. يختار العميل القطع ويؤكد الطلب؛ يحجز النظام القطع ويحسب السعر ويعرض وثيقة الطلب.
2. يبقى الطلب **معلقًا** إلى حين الموافقة: إذا تجاوزت المدة **15 دقيقة** يصبح الطلب **فاشلًا**، وإذا كانت أقل من 15 دقيقة يتحقق النظام من توفر القطع ويضع قفلًا عليها (وإلا يفشل الطلب).
3. تُعرض بوابة الدفع ويتحقق النظام من إمكانية الدفع؛ عند عدم القدرة يفشل الطلب.
4. عند نجاح الدفع يُقتطع المبلغ المستحق وتُنقص الكمية من المخزن، ويُسجّل قيد محاسبي، وتصبح حالة الطلب **مؤكدة**.

### 3. طلب تفصيل قطعة (`تفصيل.drawio`)
1. يقدّم العميل طلب تفصيل ويسجّله النظام، ثم تفحص الورشة التصميم (قبول أو رفض مع إشعار بالرفض).
2. يحسب النظام السعر ويثبّته، ويراجع العميل السعر المتفق عليه (قبول أو رفض).
3. يدفع العميل **عربونًا** ويتحقق النظام من الدفع؛ عند الفشل يُخطر ويصبح الطلب فاشلًا، وعند النجاح يصبح **معلقًا** ثم **قيد التحضير**.
4. يحدّث النظام حالة المخزون ويثبّت الطلب، وتبدأ الورشة العمل وتسجّل الرقم التسلسلي للقطعة، ثم تنهيها وتضيفها للمستودع.
5. يُحدّث النظام حالة الطلب إلى **جاهز** ويُخطر العميل لإكمال الدفع.
6. يدفع العميل باقي المبلغ ويتحقق النظام منه؛ عند النجاح تُنقص كمية المستودع ويُسجّل قيد محاسبي وتُصدر الفاتورة، ثم يستلم العميل القطعة وتصبح حالة الطلب **مكتملة**.

## حالات الطلب
- **معلقة** (Pending)
- **فاشلة** (Failed)
- **مؤكدة** (Confirmed)
- **قيد التحضير** (In preparation)
- **جاهز** (Ready)
- **مكتمل** (Completed)

## How to view / edit

Open the `.drawio` files with [draw.io Desktop](https://www.drawio.com/) or upload them to [app.diagrams.net](https://app.diagrams.net/). `UseCaseDiagram.jpg` is a static image.

All diagram labels are in Arabic; please keep the same terminology when updating the files. No license file is currently included in this repository.

## التوليد والنشر / Build & publish automation

| المسار | الوظيفة |
| --- | --- |
| `scripts/render_drawio.sh` | يحوّل كل ملف `.drawio` إلى `PNG` (بدقة 2x) و`SVG` و`PDF` داخل `dist/`، مع تضمين بيانات المخطط القابلة للتحرير داخل الملفات الناتجة. |
| `scripts/build_site.py` | ينشئ موقع معرض `site/` لـ GitHub Pages، وقائمة الروابط `dist/urls.md` و`dist/urls.json` (روابط العرض في draw.io + روابط التنزيل). |
| `scripts/publish_release.sh` | ينشئ أو يحدّث إصدار GitHub (`diagrams-latest` على `main`، أو اسم الوسم `v*`) ويرفع **كل شيء**: ملفات PNG/SVG/PDF، ملفات `.drawio`، `README.md`، `UseCaseDiagram.jpg`، `urls.md`/`urls.json`، وأرشيف `SRS-<tag>-everything.zip` يضم المستودع كاملًا مع المخرجات. |
| `Makefile` | واجهة أوامر موحّدة لتثبيت المتطلبات محليًا، وتشغيل كل السكربتات، وتشغيل GitHub Action عن بُعد. |
| `.github/workflows/publish.yml` | يعمل عند الدفع إلى `main` أو وسم `v*` أو التشغيل اليدوي: يثبّت draw.io Desktop، يولّد الصور وPDF، ينشر صفحات GitHub، ثم يرفع الإصدار. |
| `.gitignore` | يستثني المخرجات المولّدة (`dist/`، `site/`، `release/`، `*.png`، `*.svg`، `*.pdf`) مع الإبقاء على `UseCaseDiagram.jpg` المتتبَّع. |

### أوامر `make`

```bash
make help        # عرض كل الأوامر
make install     # تثبيت المتطلبات المحلية: الحزم المطلوبة + draw.io Desktop لكل توزيعة
make install-deps    # تثبيت حزم Xvfb ومكتبات draw.io فقط (تُجرى دائمًا حتى لو كان draw.io مثبّتًا)
make install-drawio  # تنزيل draw.io Desktop فقط إذا لم يكن موجودًا
make install-gh  # تثبيت GitHub CLI (للإصدارات والتشغيل عن بُعد)
make render      # تحويل كل .drawio إلى PNG / SVG / PDF في dist/
make site        # بناء معرض Pages وقائمة الروابط (تشغل render أولًا)
make build       # render + site معًا
make release     # بناء محلي + نشر إصدار GitHub (يتطلب gh مسجّل الدخول أو GH_TOKEN)
make trigger     # تشغيل GitHub Action عن بُعد عبر gh workflow run
make trigger WATCH=1   # تشغيله ومتابعة نتيجته حتى تنتهي
make watch       # متابعة آخر تشغيل للـ workflow
make status      # عرض آخر عمليات التشغيل
make clean       # حذف dist/ وsite/ وrelease/
```

يمكن تخصيص الإعدادات عبر المتغيرات، مثل `make install DRAWIO_VERSION=33.0.9` أو `make trigger REPO=Godogaga/SRS WORKFLOW=publish.yml`.

> على **Arch Linux ARM64** (بما في ذلك Termux + proot-distro) يثبّت `make install` حزم draw.io المطلوبة (`gtk3`، `nss`، `nspr`، `alsa-lib`، `at-spi2-core`، ... إلخ) وملف `drawio-arm64-*.AppImage` في `~/.local/bin/drawio`، ويضيف هذا المسار تلقائيًا إلى `PATH` داخل `make`. وعند تعذّر استخدام FUSE (كما في Termux/PRoot) يفعّل الغلاف `--appimage-extract-and-run` تلقائيًا؛ ويمكن فرضه يدويًا بـ `DRAWIO_APPIMAGE_ARGS=--appimage-extract-and-run make render`.

> لإفعال معرض Pages: في إعدادات المستودع ← **Pages** ← اختر **GitHub Actions** كمصدر. يُرفع الإصدار تلقائيًا حتى لو لم تُفعّل Pages بعد.
