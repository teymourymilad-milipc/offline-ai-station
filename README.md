# Offline AI Development Station

A fully local, internet-independent AI development environment: local LLM serving, an AI coding agent, a knowledge base (RAG), and an offline-first web skeleton — designed so that **software development continues even with zero internet connectivity**.

> **Why?** Long internet blackouts and restricted access to global AI services made me design my workstation around a simple constraint: *everything needed to build software must live on this laptop.* The result: I can keep building real projects — with an AI coding agent — while completely offline, at zero cloud cost.

---

## The big picture

```
┌─────────────────────────────────────────────────────────────┐
│                      DAY-TO-DAY WORKFLOW                    │
│                                                             │
│  aider (AI coding agent) ──► Astro SSR web app              │
│        │                        ▲                          │
│        │ copies patterns from   │                          │
│        ▼                        │                          │
│   ARCHITECTURE.md (rulebook ────┘ served by Node           │
│   written FOR the LLM)          localhost:4321             │
└────────────────────────┬────────────────────────────────────┘
                         │ OpenAI-compatible API (localhost:8080)
┌────────────────────────▼────────────────────────────────────┐
│  llama-server (llama.cpp) as a systemd --user service       │
│  • Qwen2.5-Coder-7B-Instruct Q4_K_M  (coding agent)         │
│  • Qwen2.5-7B-Instruct Q4_K_M        (general chat)         │
│  • Restart=on-failure + crash-loop guard + MemoryMax=10G    │
│  • 10 threads / 16K context / --jinja / local API key       │
└─────────────────────────────────────────────────────────────┘
```

## The Stack

| Path | What it is |
|---|---|
| `scripts/serve-ai.sh` | Model server launcher — edit `MODEL_PATH` to switch models |
| `systemd/llama-server.service` | User-level systemd unit: auto-restart after crashes/OOM, crash-loop guard, memory ceiling |
| `systemd/serve-rag.service` | Same treatment for the RAG UI (Open WebUI), pre-wired to the model server |
| `docs/ARCHITECTURE.md` | **The rulebook written for the LLM** — the core idea of the project |
| `prompts/` | 4 ready-made LLM task templates (new page / endpoint / DB change / component) |
| `docs/img/` | Screenshots of the real, offline-served web app |

## What was installed, and why

Every choice below was driven by the same two constraints: **must run without internet**, and **must run on a mid-range laptop** (Acer Aspire A515-58M — i7-13620H, 16GB RAM, Intel iGPU, no discrete GPU).

### 1. Model engine — llama.cpp (built from source)

- **Why llama.cpp and not Ollama?** Ollama refuses Iranian IPs. llama.cpp is a plain open-source C++ project: no accounts, no tracking, no regional checks — just `git clone` and `cmake`.
- **Why CPU-only build?** The laptop has no discrete GPU. A CUDA build would be dead weight; the plain CPU build auto-detects the instruction set (AVX2/VNNI on this i7) and needs nothing else.
- **Why a systemd `--user` service instead of a bare process?** A long inference session with a large KV cache can crash or OOM-kill the server. The unit ships with `Restart=on-failure` + `RestartSec=5`, a crash-loop guard (max 5 restarts per 2 minutes), and `MemoryMax=10G` — so a runaway model restarts *itself* and, in the worst case, only the service dies instead of the whole desktop. `Linger=yes` keeps it alive across logouts.
- **Prerequisites:** only `git`, `build-essential`, `cmake`.

### 2. Models — two Qwen2.5 7B quants (~4.4 GB each)

| Model | Role | Why |
|---|---|---|
| Qwen2.5-Coder-7B-Instruct Q4_K_M | The coding agent's brain | Same size as the general model but fine-tuned on code — far fewer hallucinated APIs |
| Qwen2.5-7B-Instruct Q4_K_M | General chat / RAG assistant | Better prose, acceptable Persian |
| ~~Qwen3-1.7B~~ | *removed* | Started here as a cheap test; too weak for real work, deleted |

- **Why Q4_K_M?** The classic quality/size sweet spot: ~4.4 GB on disk, ~6 GB RSS with a 16K context, and the quality loss is barely noticeable at this scale.
- **Why two 7B models instead of one 13B?** Two purpose-built 7Bs (code + chat) beat one generalist 13B for this workload, and each fits comfortably in RAM next to a browser and an IDE.
- **Where from?** Hugging Face, from quantizer repos (bartowski / unsloth) because official Qwen repos don't ship all quant formats. Downloads used `curl` with an auto-resume loop (`-C -` + retry) because the connection drops constantly.

### 3. Coding agent — aider (in a standalone Python 3.12 venv)

- **Why aider?** It's a terminal pair-programmer that speaks the OpenAI API — meaning it happily talks to a *local* llama-server with `openai-api-base: http://127.0.0.1:8080/v1`. Zero cloud, zero API keys.
- **Why not the system Python?** The system runs Python 3.14, and aider pins `numpy==1.24.3`, which cannot build on 3.14 (`distutils` removed). A standalone Python 3.12 (python-build-standalone, installed in `~/tools`) solved it without touching the system and **without sudo**.
- **Why not pipx/pip?** `pip` spent 90+ minutes backtracking through open-webui's dependency tree (see RAG below) — `uv` resolved it in seconds. Both tools now live in dedicated venvs, isolated from the OS.
- **Why `edit-format: whole`?** Small models are unreliable at producing surgical diffs; rewriting complete files is far more robust. Every change is auto-committed to git, so any mistake is one `git revert` away.

### 4. Web skeleton — Astro 5 SSR + SQLite

- **Why Node 20 user-level?** Astro 5 needs Node ≥ 20.3; installed via official tarball into `~/.local` — no sudo, no system pollution.
- **Why SQLite + better-sqlite3?** Zero setup, zero server, fully offline; synchronous API keeps the reference code dead simple.
- **Why the bundled Vazirmatn font?** A Persian site that loads fonts from a CDN is not offline. The `.woff2` files live in `src/assets/fonts` — the site renders correctly with the network cable pulled.

### 5. Knowledge base — Open WebUI + multilingual embeddings

- **Why RAG at all?** A 7B model doesn't know Astro's API by heart; retrieval stitches relevant doc chunks into the prompt, so answers come from the local docs (`~/astro-docs`, a full clone of the Astro documentation) instead of the model's fuzzy memory.
- **Why a multilingual embedding model?** `intfloat/multilingual-e5-small` was chosen over the default English-only MiniLM because the knowledge base contains **Persian** notes. E5 models need `query:` / `passage:` prefixes — wired via environment variables.
- **Why `HF_ENDPOINT=hf-mirror.com`?** The embedding model is downloaded once through a mirror that doesn't block Iranian IPs, then cached forever.
- **Same systemd treatment:** `serve-rag.service` — auto-restart, `MemoryMax=4G` (it's a heavy Python app), and the connection to the model server pre-wired via env vars so no manual UI setup is needed.

### 6. Chat UI

`llama-server` ships its own web UI — `http://127.0.0.1:8080` gives a full chat interface with zero extra installation. An API key protects it even though it only listens on `127.0.0.1`.

## Screenshots

Real pages built by the local agent itself (aider + Qwen2.5-Coder-7B), served fully offline:

| Home | Articles (RTL, bundled Vazirmatn font) |
|---|---|
| ![Home](docs/img/home.png) | ![Posts](docs/img/posts.png) |

*(also: [about page](docs/img/about.png) — the first page the agent ever built, including the course-correction described below)*

## The key idea: the skeleton is the model's source of truth

Small local models can't invent architecture, but they **copy patterns reliably**. So instead of fighting their limits, the project is built around them: every task has exactly one reference file to copy from.

| Task | Copy from |
|---|---|
| New list page | `src/pages/posts/index.astro` |
| New detail page | `src/pages/posts/[slug].astro` |
| New form + create endpoint | `admin/posts/new.astro` + `api/posts/index.ts` |
| New DB domain | `lib/posts.ts` + posts table in `db.ts` |
| New component | `components/PostCard.astro` |

And `docs/ARCHITECTURE.md` is a rulebook addressed **to the model itself**: uniform JSON shape (`{ok, data}` / `{ok, error}`), classic form + 302 redirect, SQL only in repo files with `?` params, files under 120 lines, **everything `.astro` — React/`.tsx` forbidden**, Persian UI text with English identifiers. `prompts/` holds four pre-written task templates (new page / new endpoint / DB change / new component) designed for small local models.

## Measured results

| Metric | Value |
|---|---|
| Qwen2.5-7B Q4_K_M generation speed | ~7.3 tokens/s (CPU-only, 10 threads) |
| Prompt processing | ~61 tokens/s |
| Qwen3-1.7B Q4_K_M generation speed *(initial test, later removed — see Models)* | ~26 tokens/s |
| Model server RAM (16K context) | ~6 GB |
| Agent loop (task → edit → auto-commit → revert) | ✅ verified end-to-end with aider 0.86.2 |
| Cloud API calls during development | **0** |

## Engineering notes — what broke, and what it taught

- **Astro's CSRF check broke every HTML form POST (403).** Root cause hunt: the Node adapter's `validateHost` discards the `Host` header when `security.allowedDomains` is empty, so `url.origin` becomes `http://localhost` *without the port*, while the browser sends `Origin: http://localhost:4321`. Every legitimate form failed; every cross-site attack was still blocked. Fix: declare the local domains explicitly in `astro.config.mjs`. Lesson: read the middleware source in `node_modules` — the bug was never in the app code.
- **The first agent run built a React page (`.tsx`) in an Astro project.** The rulebook now explicitly forbids React, and the corrected `ARCHITECTURE.md` is committed *before* the agent is used again. Lesson: a small model follows patterns only when they're explicit — "use the existing style" is not enough.
- **`pip` froze for 90+ minutes** resolving `open-webui`'s 100+ dependency tree, silently backtracking. Switched to `uv` — resolution took seconds. Lesson: the resolver, not the bandwidth, is the bottleneck for big Python apps.
- **`uv` then started pulling ~4 GB of NVIDIA CUDA libraries** — for a GPU-less laptop — because default `torch` wheels bundle CUDA. Killed the install, fetched the CPU-only wheel from a regional mirror (Aliyun) with a resume loop, and let everything else come from cache; ~7.7 GB of junk reclaimed. Lesson: verify *what* is being downloaded, not just *how fast*.
- **A killed background installer left a ghost `uv` process** that kept growing the cache while a cache-clean was running (net effect: cache grew during cleanup!). Found via `ps` + cache-size deltas, killed by exact PID. Lesson: `pkill -f` can kill your own shell wrapper (the pattern matches the command line); kill by exact process identity.
- **Downloads drop constantly.** Every long download uses `curl -C - --retry` wrapped in a retry loop — the 4.4 GB model downloads survived multiple disconnections without restarting from zero.

## The offline drill

Everything above is exercised **while still online**, so failures get fixed before the day it matters:

1. `systemctl --user start llama-server` → `{"status":"ok"}` on `127.0.0.1:8080`
2. `aider` in the project → one small task → verify the auto-commit
3. `npm run dev` → verify pages render (bundled font, no CDN)
4. `git log` → verify the work is committed (backup = `rsync` to an external disk)

## Repo layout

```
offline-ai-station/
├── README.md                  ← this file
├── LICENSE                    ← MIT
├── scripts/
│   ├── serve-ai.sh            ← model server launcher (edit MODEL_PATH to switch models)
│   └── serve-rag.sh           ← RAG UI launcher (env: mirrors, prefixes, ports)
├── systemd/
│   ├── llama-server.service   ← user service: auto-restart, crash-loop guard, MemoryMax
│   └── serve-rag.service      ← same treatment for Open WebUI
├── docs/
│   ├── ARCHITECTURE.md        ← the rulebook addressed to the LLM
│   └── img/                   ← screenshots of the real, offline-served app
└── prompts/                   ← 4 ready-made LLM task templates (page/endpoint/DB/component)
```

---

## خلاصهٔ فارسی

ایستگاه توسعهٔ نرم‌افزار با هوش مصنوعی **کاملاً محلی**: مدل زبانی روی CPU با سرویس systemd (ری‌استارت خودکار بعد از کرش، سقف رم، محافظت در برابر کرش‌لوپ)، ایجنت کدنویسی aider متصل به API محلی، اسکلت وب Astro طراحی‌شده به‌عنوان «منبع حقیقت مدل» (هر کار = یک فایل مرجع برای کپی)، پایگاه دانش RAG با مدل embedding چندزبانه و فونت باندل‌شده — همه‌چیز طوری چیده شده که توسعهٔ پروژه حتی با اینترنتِ کاملاً قطع ادامه پیدا کند.

ایدهٔ مرکزی: مدل‌های کوچک محلی به‌جای خلاقیت، **الگوکپی** می‌کنند؛ پس معماری، قانون‌نامه و پرامپت‌ها همه برای «کپی‌کردن درست» طراحی شده‌اند، نه «خلاق بودن». همهٔ ابزارها بدون sudo و در مسیرهای کاربری نصب شده‌اند و هر دانلود سنگین با حلقهٔ رزیوم خودکار جلو رفته است.

## License

MIT
