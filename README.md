
📄 **وثيقة SRS الكاملة (Google Docs):**  
https://docs.google.com/document/d/1LDUe_ncnxcZkQGERO5jH1Na-3qLiQbGUKqeaiOKMdJk/edit?usp=sharing

## الروابط المنشورة / Published URLs

- معرض المخططات (GitHub Pages): https://godogaga.github.io/SRS/
- الإصدارات والملفات الجاهزة (GitHub Releases): https://github.com/Godogaga/SRS/releases
- 
تُولَّد روابط العرض وملفات PNG / SVG / PDF تلقائيًا عند كل نشر، وتُرفع إلى معرض Pages وإلى إصدار مؤرّخ جديد على GitHub (يبقى معرض Pages على أحدث نسخة، بينما تحتفظ Releases بنسخة لكل تشغيل).

تم إنشاء ملفات `.drawio` باستخدام [draw.io / diagrams.net](https://app.diagrams.net/) ويمكن فتحها وتعديلها مباشرة في تطبيق سطح المكتب أو عبر المتصفح.

## How to view / edit

Open the `.drawio` files with [draw.io Desktop](https://www.drawio.com/) or upload them to [app.diagrams.net](https://app.diagrams.net/). `UseCaseDiagram.jpg` is a static image.

All diagram labels are in Arabic; please keep the same terminology when updating the files. No license file is currently included in this repository.

## التوليد والنشر / Build & publish automation

| المسار | الوظيفة |
| --- | --- |
| `scripts/render_drawio.sh` | يحوّل كل ملف `.drawio` إلى `PNG` (بدقة 2x) و`SVG` و`PDF` داخل `dist/`، مع تضمين بيانات المخطط القابلة للتحرير داخل الملفات الناتجة. |
| `scripts/build_site.py` | ينشئ موقع معرض `site/` لـ GitHub Pages، وقائمة الروابط `dist/urls.md` و`dist/urls.json` (روابط العرض في draw.io + روابط التنزيل). |
| `scripts/publish_release.sh` | ينشئ **إصدارًا جديدًا** في كل تشغيل بوسم مؤرّخ `diagrams-YYYYMMDD-HHMMSS` (أو وسم `v*` عند دفع وسم، أو وسم مخصّص عبر `tag`) دون تعديل الإصدارات السابقة، ويرفع **كل شيء**: ملفات PNG/SVG/PDF، ملفات `.drawio`، `README.md`، `UseCaseDiagram.jpg`، `urls.md`/`urls.json`، وأرشيف `SRS-<tag>-everything.zip` يضم المستودع كاملًا مع المخرجات. |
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
