# EpicStream — $0 development and testing plan

## Cost rule

Keep the project at **$0** while building and testing. Do not enable paid plans, paid add-ons, paid domains, paid video processing, paid email, paid analytics, or paid storage. If a provider asks for a card or offers an upgrade, stop and review before proceeding. Revisit costs only after the prototype is proven and the owner explicitly chooses a launch budget.

## Free-first stack

| Need | Development choice | Cost target | Notes |
|---|---|---:|---|
| Source control | GitHub Free private repository | $0 | Keep the repository private; Free supports private repositories. |
| Web development | Next.js + TypeScript on the local device/computer | $0 | `npm run dev` runs locally. |
| Web preview hosting | Cloudflare Pages Free, static export | $0 | Deploy the generated `out/` directory. No server-side Next.js features in this milestone. |
| Database and authentication | Supabase Free | $0 | Optional until configured. Keep data small; free projects may pause after inactivity. |
| Video storage/transcoding | None in this milestone | $0 | Do not enable Cloudflare Stream or another paid transcoding service. |
| Upload testing | Local sample files only | $0 | Do not upload large media files to cloud storage during the free prototype. |
| Playback testing | Public-domain sample videos or media the developer owns/has permission to use | $0 | Use direct playback URLs only when the source explicitly permits embedding/hotlinking. |
| Metadata | Hand-authored demo catalogue initially | $0 | Add a third-party catalogue only after checking its API terms and attribution rules. |
| Native apps | Defer native build/distribution | $0 now | Android/iOS/tvOS development can be planned later; store publishing and some developer services may cost money. |

## Supabase Free guardrails

The current Supabase Free plan lists 500 MB database size, 50,000 monthly active users, 1 GB file storage, and pausing after one week of inactivity. These are plan quotas, not a promise of production capacity. Keep this prototype's database limited to accounts, metadata, library records, and watch progress. Do not use Supabase Storage for movie/TV libraries or video delivery.

- Do not upgrade the Supabase organisation.
- Do not add paid compute, add-ons, custom domains, or paid support.
- Check usage before importing datasets or running bulk tests.
- Keep a local export/backup of schema and non-sensitive test data.
- A paused free project can be resumed from the Supabase dashboard; inactivity pause is expected during development.

## Cloudflare Pages Free guardrails

The web app is configured with Next.js static export (`output: "export"`). Build locally with `npm run build`; the output is `out/`. Cloudflare Pages can serve this static output. Do not add Next.js server routes, server actions, image optimisation, or other server-only features to this static milestone. If those become necessary, stop and choose a free-compatible architecture before deploying.

## Explicitly postponed

- Cloudflare Stream and all paid video transcoding/delivery.
- Cloudflare R2 and any cloud video bucket; even a free allowance can become billable if usage exceeds the allowance or billing terms change.
- Always-on backend servers, paid databases, paid email/SMS, paid analytics, paid domains, and paid monitoring.
- Public launch, large-scale uploads, multi-user high-volume streaming, and commercial provider integrations.

## Product limitations during the $0 prototype

This milestone is a functional web UI and optional Supabase-backed metadata/account foundation, not a production streaming service. Local sample playback and authorised external playback can be tested. Cloud video uploads, transcoding, DRM-protected commercial services, and add-on proxying are not enabled. Add-on compatibility does not grant rights to content; only integrate catalogues and playback sources the user/platform is authorised to access.

## Upgrade decision gate

Before any paid service is enabled, record: (1) the exact feature that requires it, (2) free alternatives considered, (3) expected monthly storage and delivered minutes, (4) the maximum monthly budget, and (5) explicit owner approval. Until that approval, the deployment remains on free/local services.
