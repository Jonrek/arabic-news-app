# الأمان والخصوصية — Arabic Smart News App

## حالة المستودع

- المستودع: `Jonrek/arabic-news-app` — **Public** (`visibility: public`) اعتباراً من 2026-12-02.
- الفرع الافتراضي: `main`.

## سياسة الأسرار

- لا يُدرج أي Secret صالح (PAT، Cloudflare API Token، Firebase Service Account، Gemini/Groq/OpenRouter keys، private keys) داخل Git history أو مجلدات العمل.
- Firebase Service Account يُخزن كـ GitHub Secret فقط (`FCM_SERVICE_ACCOUNT_JSON`).
- Cloudflare API Token يُخزن كـ GitHub Secret فقط (`CLOUDFLARE_API_TOKEN`); Account ID كـ GitHub Variable.
- ملفات إعداد Firebase العميل (`app/android/app/google-services.json`, `app/lib/firebase_options.dart`) **غير مُتتبَّعة** ولا تُرفع مع المستودع.

## الإبلاغ عن الثغرات

يُرجى إبلاغ المُدار فوراً عند اكتشاف أي تخمين أو تسريب.

## الدعم

بنية المشروع: Flutter (Riverpod 3, Drift, FTS5) + Python Backend (Collector/Classifier/Publisher) + GitHub Actions + Cloudflare Pages + Firebase FCM.

---

# Security Policy

## Supported Versions

| Version | Supported |
|---|---|
| `main` (latest) | ✅ Security fixes only |

## Reporting a Vulnerability

Report privately to the repository owner via GitHub Security Advisories:

- **Private vulnerability reporting:** enabled via GitHub (owner/admin).
- If unavailable, contact the owner directly through GitHub.

Please include reproduction steps, affected component, and impact assessment.

## Secrets Policy

- No production secrets in repository files or history.
- No service account JSON in repository.
- No Cloudflare token in repository.
- No AI provider keys in Flutter client.
- No backend credentials in public data JSON.

---

# سياسة الأمان — Arabic Smart News App

## حالة المستودع

- المستودع: `Jonrek/arabic-news-app` — **Public** (`visibility: public`) اعتباراً من 2026-12-02.
- الفرع الافتراضي: `main`.

## سياسة الأسرار

- لا يُدرج أي Secret صالح (PAT، Cloudflare API Token، Firebase Service Account، Gemini/Groq/OpenRouter keys، private keys) داخل Git history أو مجلدات العمل.
- Firebase Service Account يُخزن كـ GitHub Secret فقط (`FCM_SERVICE_ACCOUNT_JSON`).
- Cloudflare API Token يُخزن كـ GitHub Secret فقط (`CLOUDFLARE_API_TOKEN`); Account ID كـ GitHub Variable.
- ملفات إعداد Firebase العميل (`app/android/app/google-services.json`, `app/lib/firebase_options.dart`) **غير مُتتبَّعة** ولا تُرفع مع المستودع.

## الإبلاغ عن الثغرات

يُرجى إبلاغ المُدار فوراً عند اكتشاف أي تخمين أو تسريب.

## الدعم

بنية المشروع: Flutter (Riverpod 3, Drift, FTS5) + Python Backend (Collector/Classifier/Publisher) + GitHub Actions + Cloudflare Pages + Firebase FCM.
