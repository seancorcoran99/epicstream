# EpicStream

EpicStream is a cross-platform streaming-platform prototype. This repository starts with a responsive web client and a shared Supabase schema, designed so Android, Android TV, iOS, Apple TV, and web clients can eventually use the same identity, catalogue, libraries, and watch-progress records.

## Current milestone: $0 development and testing

The project is deliberately configured for a free-first workflow:

- Local Next.js + TypeScript development.
- Static web export for Cloudflare Pages Free hosting.
- Optional Supabase Free database/authentication; the UI still runs without credentials.
- No paid video processing, no paid streaming delivery, and no cloud video uploads in this milestone.
- Local test media and explicitly authorised external playback sources only.

Read [`docs/FREE_DEVELOPMENT_PLAN.md`](docs/FREE_DEVELOPMENT_PLAN.md) before connecting services. Do not upgrade a provider or enable a paid feature without an explicit budget decision.

## Requirements

- Node.js 20 or newer
- npm
- Optional: a free Supabase account when you want to test real authentication/database features

## Run locally

```bash
npm install
cp .env.example .env.local
npm run dev
```

Open http://localhost:3000. The interface runs in demo mode without Supabase credentials.

Check TypeScript:

```bash
npm run typecheck
```

Build the static website:

```bash
npm run build
```

The static website is generated in `out/`. Preview it locally with a static file server, for example:

```bash
npx serve out
```

## Optional Supabase Free setup

1. Create a Supabase project on the Free plan.
2. Open **SQL Editor** in the Supabase dashboard.
3. Run `supabase/migrations/0001_initial_schema.sql`.
4. Copy the project URL and public anon/publishable key into `.env.local`.
5. Restart the development server.

```env
NEXT_PUBLIC_SUPABASE_URL=https://YOUR_PROJECT.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=YOUR_PUBLIC_ANON_KEY
```

Never put a Supabase service-role key in a `NEXT_PUBLIC_*` variable or in browser code. Keep Row Level Security enabled. Supabase Free projects may pause after inactivity and have usage limits; this is suitable for a prototype, not a production streaming workload.

## Free web hosting with Cloudflare Pages

This project uses Next.js static export. Build it with `npm run build`, then configure a Cloudflare Pages project to deploy the `out` directory. Use the Free plan and do not add paid products. The static export does not support Next.js server routes, server actions, or server-side rendering; future backend work should use Supabase's RLS-protected APIs or be designed separately before implementation.

## Project layout

```text
epicstream/
├── app/                         # Next.js web application
├── lib/                         # Supabase client and shared types
├── supabase/migrations/          # Shared PostgreSQL schema and RLS policies
└── docs/
    ├── FREE_DEVELOPMENT_PLAN.md  # $0 service choices and guardrails
    ├── PLATFORM_ARCHITECTURE.md
    └── PLATFORM_MATRIX.md
```

## Platform roadmap

- Web: current prototype.
- Android / Android TV: Kotlin + Jetpack Compose / Compose for TV, Media3.
- iOS / iPadOS: SwiftUI + AVKit.
- Apple TV: SwiftUI for tvOS + AVKit.
- Shared data: Supabase Auth + PostgreSQL during prototype.

Native applications and store distribution are later milestones. Do not sign up for paid developer programmes until the owner chooses to prepare a release.

## Content rights and security

- Only play media the user or platform is authorised to access.
- Stremio-compatible add-ons are integrations, not a guarantee that streams are licensed. Require review, allow-listing, and rights checks before enabling them.
- Do not bypass DRM, subscriptions, provider authentication, geo-restrictions, or access controls.
- External URLs and add-on manifests need server-side validation and SSRF protections before they are fetched by any backend service.
- Never expose provider tokens, service-role keys, or other secrets in the client.

## Not included yet

This is not yet a deployed production streaming service. Authentication UI, real catalogue integrations, secure upload orchestration, add-on proxying, native clients, and playback session services remain future milestones. Cloud uploads and transcoding are intentionally disabled to keep development at $0.
