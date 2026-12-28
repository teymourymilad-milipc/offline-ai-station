#!/usr/bin/env bash
# Chat + knowledge base (RAG) UI — everything served from local cache;
# the HF mirror only matters on days with internet
export HF_ENDPOINT=https://hf-mirror.com

# All data in one folder — backing it up with rsync is enough
export DATA_DIR="$HOME/openwebui-data"

# Auto-wire the connection to the local model server — no manual UI setup
export OPENAI_API_BASE_URL="http://127.0.0.1:8080/v1"
export OPENAI_API_KEY="sk-local-123"

# Multilingual embedding model (Persian + English) — e5 requires prefixes
export RAG_EMBEDDING_MODEL="intfloat/multilingual-e5-small"
export RAG_EMBEDDING_MODEL_AUTO_PREFIX_QUERY="true"
export RAG_EMBEDDING_QUERY_PREFIX="query: "
export RAG_EMBEDDING_CONTENT_PREFIX="passage: "

# Port 3000 — so it does not clash with llama-server on 8080
exec "$HOME/openwebui-env/bin/open-webui" serve --port 3000
