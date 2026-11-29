#!/usr/bin/env bash
# تشغيل كل اختبارات وتحققات المشروع محلياً.
# على Windows استخدم Git Bash أو WSL، أو شغّل الأوامر نفسها يدوياً.
set -euo pipefail
cd "$(dirname "$0")"

echo "== 1) فحص الصياغة (compileall) =="
python -m compileall -q backend

echo "== 2) اختبارات الوحدة =="
python -m unittest discover -s backend/tests -v

echo "== 3) التحقق من صلاحية JSON =="
for file in \
  backend/sources.json \
  public_data/latest.json \
  public_data/social.json \
  public_data/meta.json \
  public_data/app_config.json \
  public_data/ads_config.json \
  public_data/sources_public.json
do
  python -m json.tool "$file" > /dev/null
  echo "ok: $file"
done

echo "== 4) التحقق من مخططات ملفات النشر =="
python backend/validator.py public_data

echo "== 5) التحقق من sources.json =="
python backend/collector.py --check-sources

echo "كل الفحوصات نجحت."
