# Prompt: database change

The file ARCHITECTURE.md is attached; accept it as the only law of this project.
Read the attached files. Do not use your built-in knowledge about Astro; copy the pattern of the attached files.
No new dependencies. No external fonts/CDN. Output only the new/changed files, with their full paths.

## Request

Add this column/table to "X": ... (write the exact column names and types)

## Mandatory notes

- The schema changes only inside `SCHEMA` in `src/lib/db.ts`
- Queries live only in the domain's repo file (like `src/lib/posts.ts`) — always with `?` parameters
- Every new query must use the `all` / `get` / `run` helpers from `src/lib/db.ts`

## Attached files

(paste ARCHITECTURE.md, `src/lib/db.ts` and the relevant repo file here)
