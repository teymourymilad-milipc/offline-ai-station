#!/usr/bin/env bash
# سرور مدل محلی — برای تغییر مدل فقط MODEL_PATH را عوض کن و بعد:
#   systemctl --user restart llama-server
# پیش‌فرض: مدل کدنویس (Coder) — برای چت عمومی، مسیر را به Instruct برگردان:
#   $HOME/models/Qwen2.5-7B-Instruct-Q4_K_M.gguf با ALIAS=qwen2.5-7b
MODEL_PATH="$HOME/models/Qwen2.5-Coder-7B-Instruct-Q4_K_M.gguf"
ALIAS="qwen2.5-coder-7b"
PORT=8080
API_KEY="sk-local-123"

exec "$HOME/llama.cpp/build/bin/llama-server" \
  -m "$MODEL_PATH" \
  --alias "$ALIAS" \
  -c 16384 \
  -t 10 \
  --jinja \
  --host 127.0.0.1 \
  --port "$PORT" \
  --api-key "$API_KEY"
