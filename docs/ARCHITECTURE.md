# ARCHITECTURE.md — project rulebook

> You are a coding assistant continuing the development of this project. Set aside your built-in knowledge about Astro; only copy the patterns that already exist in this project. Every new file must look like the existing file of the same kind.

## Project map

```
astro-skeleton/
├── astro.config.mjs        ← SSR config + Node adapter + Tailwind
├── package.json            ← pinned dependencies — no new deps allowed
├── scripts/seed.mjs        ← fill the database with sample articles
├── PROMPTS/                ← ready-made prompts for common tasks
├── db/                     ← runtime database lives here (app.db)
└── src/
    ├── assets/fonts/       ← bundled Vazirmatn font — online fonts forbidden
    ├── styles/global.css   ← Tailwind v4 + font + color tokens
    ├── lib/
    │   ├── db.ts           ← singleton connection + schema + all/get/run helpers
    │   ├── posts.ts        ← posts repo — all SQL lives here
    │   ├── validate.ts     ← hand-rolled validation with user-facing messages
    │   └── types.ts        ← shared types: Post and ApiOk/ApiErr
    ├── layouts/BaseLayout.astro   ← <html lang="fa" dir="rtl">
    ├── components/         ← Header, Footer, PostCard, FormField
    └── pages/
        ├── index.astro           ← home
        ├── 404.astro             ← missing page — standard Astro
        ├── posts/                ← list and detail (reference patterns)
        ├── admin/posts/          ← table + create form + edit form
        └── api/posts/            ← JSON endpoints
```

## For each task, copy from

| Task | Reference file |
|---|---|
| New list page | copy `src/pages/posts/index.astro` |
| New detail page | copy `src/pages/posts/[slug].astro` |
| New form + create | copy `admin/posts/new.astro` + `api/posts/index.ts` |
| Edit / delete | copy `admin/posts/[id]/edit.astro` + `api/posts/[id].ts` |
| New DB domain | copy `lib/posts.ts` + the posts table in `SCHEMA` inside `lib/db.ts` |
| New component | copy `components/PostCard.astro` |

## Fixed rules — never violate

1. **Every page and component is `.astro` — `.tsx` / `.jsx` / React files are forbidden.** This project does not use React; there is no component-style `export default`. Pages start with a `---` front-matter block and the HTML lives inside Astro tags.
2. **The JSON response shape is identical in every endpoint:** success `{ "ok": true, "data": ... }` — error `{ "ok": false, "error": "message" }` with a 4xx/5xx status code.
3. **Forms are classic:** `<form method="POST" action="/api/...">` + a 302 redirect after success. HTML forms cannot send PUT/DELETE — send a hidden `_method` field via POST and interpret it in the endpoint.
4. **SQL lives only in the domain's repo file** (like `lib/posts.ts`) and always uses `?` parameters — never string concatenation.
5. **Every endpoint starts with `try/catch`;** database errors are logged with `console.error` and return a generic user-facing error message.
6. **No `.astro` or `.ts` file exceeds 120 lines.** If it grows, move part of it into `lib` or a component.
7. **No new dependencies, no CDN, no online fonts, no outbound fetch** at build or runtime.
8. **Identifiers (names) are English; user-facing UI text is Persian** (this product is a Persian RTL site). Comments are English and explain "why", not "what".
9. **Validation rejected → redirect back to the form with `?error=message` + keep the field values in the query.**
10. **Pages are thin:** a page only reads from the repo and passes data to components — logic lives in `lib`.

## Pinned versions

These versions are locked in `package-lock.json` — do not update them, especially offline:

| Package | Version |
|---|---|
| astro | 5.18.2 |
| @astrojs/node | 9.5.5 |
| @tailwindcss/vite | 4.3.5 |
| better-sqlite3 | 12.11.1 |
| typescript | 5.9.3 |
| Node.js | 20.20.2 |

## Output

Output only the new/changed files, each with its full path.
