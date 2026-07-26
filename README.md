# Chess Tournament Manager

A Swiss-style chess tournament manager: register players, run tournaments,
generate rounds automatically (rating-aware pairing, rating-weighted
results), and track standings through to a final podium.

Built with SvelteKit, TypeScript, Prisma, PostgreSQL, and TailwindCSS.

Author: Abhijeet Chavan
GitHub: https://github.com/behonestabhi

## Features

- **Players** — create, edit, delete, search, paginate
- **Tournaments** — create (with a fixed round count), edit, delete, add/remove
  participants at any time
- **Match engine** — automatic Swiss-style pairing and rating-weighted result
  generation, one round at a time
- **Standings** — points + rating tiebreak, with a podium for the top 3

## Tech Stack

| Layer      | Choice                                   |
| ---------- | ---------------------------------------- |
| Framework  | SvelteKit 2 (Svelte 5, runes mode)        |
| Language   | TypeScript                                |
| Styling    | Tailwind CSS v4                           |
| Database   | PostgreSQL                                |
| ORM        | Prisma                                    |
| Validation | Zod                                       |
| Testing    | `node:test` (no test-runner dependency)   |

## Getting Started

Both options need two secrets first — the app refuses to start without them
(fails loudly on boot rather than silently running unprotected):

```bash
openssl rand -hex 32                                        # -> AUTH_SECRET
node scripts/generate-password-hash.mjs "your-chosen-password"  # -> ADMIN_PASSWORD_HASH
```

### Option A: Docker Compose (recommended — one command)

```bash
AUTH_SECRET="<value from above>" ADMIN_PASSWORD_HASH="<value from above>" \
  docker compose up --build
```

(Or put both in a `.env` file next to `docker-compose.yml` — compose loads
it automatically, and it's the same file the app itself reads.)

This starts Postgres and the app together. The app container automatically
applies pending migrations on startup, then starts the server. Once it's up:

- App: http://localhost:3000 — you'll land on a login screen; sign in with
  the password you generated the hash from above.
- Postgres: `localhost:5432` (user/pass `postgres`/`postgres`, db `chess_tournament_db`)

> **Note on the auto-migrate entrypoint:** `docker-entrypoint.sh` runs
> `prisma migrate deploy` before starting the server, which is convenient for
> this single-instance setup. If you ever run multiple app replicas in
> production, move the migration step to a separate release step instead —
> applying migrations from every instance on every boot risks them racing
> each other.

### Option B: Local Node + your own Postgres

```bash
npm install
cp .env.example .env          # point DATABASE_URL at your Postgres instance,
                               # and fill in AUTH_SECRET / ADMIN_PASSWORD_HASH
npx prisma migrate dev --name init
npx prisma generate
npm run dev
```

The app will be at http://localhost:5173.

### Running tests

```bash
npm test
```

Runs `node:test` against the pure business logic (match engine, ranking,
and auth's password hashing / session token signing). No test-runner
package is installed — Node's built-in `--experimental-strip-types` flag
runs the TypeScript test files directly.

## Architecture

```
src/
  lib/
    components/        reusable UI (forms, dialogs, toasts, podium, nav)
    server/
      db.ts             Prisma client singleton (HMR-safe)
      services/         all business logic + Prisma access lives here
    validation/         Zod schemas — shared by client-rendered errors
                         and the server action's re-validation
    stores/             toast notification store
    utils/              small pure helpers (shuffle)
  routes/               file-based routing; +page.server.ts files stay
                        thin and delegate to lib/server/services
prisma/
  schema.prisma
```

**Routes call services, services call Prisma.** No route file talks to
Prisma directly — this is what makes the business logic (pairing algorithm,
result generation, ranking, points math) testable without spinning up a
database, and keeps route files focused on request/response plumbing rather
than domain logic.

**The match engine and ranking engine are deliberately framework-free.**
`match-engine.service.ts` and `ranking.service.ts` have zero dependency on
Prisma *or* SvelteKit's `$lib` path alias — they're plain TypeScript modules
that take plain data in and return plain data out. That's what let Milestone 9
test them with nothing but `node:test`, no database or mocking required.

**Forms use SvelteKit's native form actions**, not a client-side API layer —
`use:enhance` gives progressive enhancement (works without JS, upgrades to a
smooth no-full-reload experience with it) without hand-rolled fetch/JSON glue.

## Security

- **Single-admin password gate, not multi-user auth.** `hooks.server.ts`
  redirects any unauthenticated request to `/login`. There's no `User` table,
  no registration, no per-user permissions — one shared password protects
  the whole app, because this app has exactly one operator (the tournament
  organizer). A full user system would be solving a problem this app
  doesn't have; if that changes, that's the point to add a real `User` model.
- **Passwords are hashed with scrypt** (Node's built-in `crypto`, no
  dependency added), sessions are **stateless signed cookies** (HMAC, no
  session table) — verified with a constant-time comparison
  (`timingSafeEqual`) rather than `===`, since a naive string comparison on
  a signature leaks timing information an attacker can exploit.
- **The app fails to boot without `AUTH_SECRET`** — no silent fallback to a
  weak or empty secret. Same reasoning is why `docker-compose.yml`'s
  `AUTH_SECRET`/`ADMIN_PASSWORD_HASH` have no default values: a published
  default in a public file is just as forgeable as having no secret at all,
  for anyone who deploys without overriding it.
- **Login attempts are rate-limited** (5 per 15 minutes, per IP) — in-memory,
  which is correct for this app's actual deployment shape (single
  container). It would need a shared store (Redis) if this ever ran as
  multiple replicas behind a load balancer, since each instance would
  otherwise track its own separate attempt counts.
- **Not covered:** CSRF (SvelteKit's form actions same-origin-check this by
  default), XSS (Svelte auto-escapes template output; nothing in this
  codebase uses `{@html}`), and SQL injection (Prisma parameterizes every
  query) — none of these needed custom handling, but they're worth naming
  as "already handled by the framework" rather than silently unaddressed.

## Database Schema

```
Player            (id, name, email?, rating)
Tournament        (id, name, description?, status, totalRounds, currentRound)
TournamentPlayer  (tournamentId, playerId, points)  — join model, not implicit
                                                        many-to-many, since
                                                        points are scoped per
                                                        (player, tournament)
Match             (tournamentId, round, whitePlayerId, blackPlayerId?, result)
```

Key decisions worth knowing about:

- **`TournamentPlayer` is an explicit model, not Prisma's implicit many-to-many.**
  Swiss points belong to a specific tournament participation, not to the
  player globally — an implicit join table can't carry that extra field.
- **`Match.result` is non-nullable.** Pairing and result generation happen
  atomically in this system (there's no "match created, awaiting a played
  result" state) — this app doesn't support manual score entry.
- **`Tournament.totalRounds` is immutable after creation**, by design — it's
  fixed when the organizer creates the tournament and never edited.
- **Deleting a `Player` is restricted** (`onDelete: Restrict`) if they have
  match history, to avoid corrupting historical results. Deleting a
  `Tournament` cascades its participants and matches — it's the aggregate
  root that owns those records, unlike a `Player`.
- **Removing a player from a tournament is blocked** if they already have
  recorded matches in it, for the same reason as player deletion — standings
  and match history would otherwise silently disagree with each other.

## Known Simplifications

Documented directly rather than left for someone to discover the hard way:

- **Pairing is a simplified Swiss heuristic, not a full FIDE Dutch-system
  implementation.** It sorts by (points, rating) and greedily pairs each
  player with the next player down the list they haven't already faced. This
  gets similar-strength opponents and no-repeat pairings — the two properties
  that actually matter for a believable small tournament — without the
  optimal bipartite-matching and color-balancing logic a fully compliant
  implementation would need.
- **No color balance tracking** (a player could get white several rounds in
  a row).
- **Tiebreak is rating, not Buchholz** (sum of opponents' scores), by
  product decision. Buchholz is the "true" Swiss tiebreak standard.
- **`round.service.ts` and `tournament.service.ts` (the Prisma-dependent
  orchestration) have no automated tests** — only the pure `match-engine`
  and `ranking` logic do. Testing the orchestration properly would need a
  real test database or Prisma mocking, both a larger scope than this
  project currently calls for.

## Future Improvements

- Buchholz tiebreak as an option alongside the current rating tiebreak
- Soft-delete for players (`isActive` flag) instead of hard delete + restrict,
  if the current restriction becomes a real workflow friction point
- Bipartite-matching pairing algorithm if tournament sizes grow beyond what
  the greedy heuristic handles well
- Server-side search/pagination if player counts grow beyond what
  client-side filtering comfortably handles
- Integration tests for the Prisma-dependent service layer
