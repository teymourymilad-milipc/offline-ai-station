#!/usr/bin/env bash
# Local model server — to switch models, change MODEL_PATH, then:
#   systemctl --user restart llama-server
# Default: the coder model — for general chat, switch to:
#   $HOME/models/Qwen2.5-7B-Instruct-Q4_K_M.gguf with ALIAS=qwen2.5-7b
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
