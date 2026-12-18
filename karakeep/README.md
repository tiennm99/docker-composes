# karakeep

[Karakeep](https://karakeep.app/), a self-hosted bookmark and read-it-later
app with optional AI tagging, full-text search and page archiving.

## Run with Docker

```sh
cp .env.example .env   # then set NEXTAUTH_SECRET and MEILI_MASTER_KEY
docker compose up -d
```

Generate each secret with `openssl rand -base64 36`. Open
`http://localhost:3000` and sign up; the first account becomes the admin.
Then set `DISABLE_SIGNUPS=true` and run `docker compose up -d` again.

## Coolify

Create a Docker Compose resource from this directory, set the variables from
`.env.example`, and give `karakeep` a domain on port 3000. Set
`NEXTAUTH_URL` to that domain.

## Dokploy

Create a Compose service with this directory's `compose.yaml`, set the
variables from `.env.example`, and add a domain for `karakeep` on port 3000.
Set `NEXTAUTH_URL` to it.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `NEXTAUTH_SECRET` | required | Signs login sessions; keep it stable. |
| `MEILI_MASTER_KEY` | required | Meilisearch key, shared by `karakeep` and `search`. |
| `NEXTAUTH_URL` | `http://localhost:3000` | Public URL, used in auth redirects and links. |
| `DISABLE_SIGNUPS` | `false` | `true` blocks new accounts, the first one included. |
| `OPENAI_API_KEY` | unset | Optional. Turns on AI tagging; the key of OpenAI or of `OPENAI_BASE_URL`. |
| `OPENAI_BASE_URL` | unset | Optional. OpenAI-compatible endpoint ending in `/v1`; unset means OpenAI. |
| `INFERENCE_TEXT_MODEL` | `gpt-6-luna` | Optional. Model for text tagging. |
| `INFERENCE_IMAGE_MODEL` | `gpt-4o-mini` | Optional. Model for image tagging. |
| `INFERENCE_LANG` | `english` | Optional. Language of the generated tags. |
| `CRAWLER_FULL_PAGE_ARCHIVE` | `false` | Optional. Keep a full offline copy of every page. |
| `MAX_ASSET_SIZE_MB` | `50` | Optional. Upload size limit. |
| `KARAKEEP_MEM_LIMIT` | `2g` | Memory cap of `karakeep`, swap included. |
| `KARAKEEP_BROWSER_MEM_LIMIT` | `1g` | Memory cap of `browser`, swap included. |
| `KARAKEEP_SEARCH_MEM_LIMIT` | `1g` | Memory cap of `search`, swap included. |
| `KARAKEEP_PORT` | `3000` | Host port for the web UI (Docker only). |

Optional variables are commented out in `compose.yaml`; uncomment a line to
pass it. Any other Karakeep setting can be added the same way.

## Storage

| Volume | Holds |
| --- | --- |
| `karakeep-data` | SQLite database, screenshots, archives and uploads |
| `search-data` | Meilisearch index, rebuildable from the admin settings |

## Notes

- `getmeili/meilisearch` is pinned to an exact version: any newer release,
  patches included, refuses an index written by an older one until it
  upgrades it, so a moving tag would change the index format on an unplanned
  pull. `MEILI_UPGRADE_DB=true` upgrades the index on the first start after a
  bump. Keep it at or ahead of the version in Karakeep's own compose file,
  and move it when Karakeep moves.
- `karakeep` and `karakeep-chrome` use upstream's `release` tag, the latest
  stable release; `latest` is built from every commit.
