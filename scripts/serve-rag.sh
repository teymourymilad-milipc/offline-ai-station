#!/usr/bin/env bash
# رابط چت + پایگاه دانش (RAG) — همه‌چیز از کش محلی؛ آینه HF فقط در روز با اینترنت
export HF_ENDPOINT=https://hf-mirror.com

# همه داده‌ها در یک پوشه — بکاپش با rsync کافی است
export DATA_DIR="$HOME/openwebui-data"

# اتصال خودکار به سرور مدل محلی — بدون تنظیم دستی در UI
export OPENAI_API_BASE_URL="http://127.0.0.1:8080/v1"
export OPENAI_API_KEY="sk-local-123"

# مدل embedding چندزبانه (فارسی+انگلیسی) — e5 به پیشوند نیاز دارد
export RAG_EMBEDDING_MODEL="intfloat/multilingual-e5-small"
export RAG_EMBEDDING_MODEL_AUTO_PREFIX_QUERY="true"
export RAG_EMBEDDING_QUERY_PREFIX="query: "
export RAG_EMBEDDING_CONTENT_PREFIX="passage: "

# پورت 3000 — تا با llama-server روی 8080 تداخل نکند
exec "$HOME/openwebui-env/bin/open-webui" serve --port 3000
