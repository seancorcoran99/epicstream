# EpicStream platform architecture

## Free-first prototype architecture

The first milestone must remain usable at $0:

- **Web:** Next.js + TypeScript, statically exported to `out/` and deployable on Cloudflare Pages Free.
- **Backend:** optional Supabase Free project for Auth + PostgreSQL. The web UI works in demo mode without it.
- **Source control:** private GitHub Free repository.
- **Media testing:** local files and authorised direct playback URLs; no cloud video bucket or transcoding in this milestone.
- **Metadata:** hand-authored demo records until a provider's API terms, attribution, and free usage limits are reviewed.

The static web client talks directly to Supabase using only the public anon/publishable key and RLS. Do not add server-only Next.js features to this deployment. Privileged workflows are postponed until a free-compatible design is chosen.

## Later platform clients

All clients should share identity, API contracts, catalogue IDs, library permissions, and watch-progress records:

- **Android / Android TV:** Kotlin + Jetpack Compose / Compose for TV, Media3.
- **iOS / iPadOS:** SwiftUI + AVKit.
- **Apple TV:** SwiftUI for tvOS + AVKit.
- **Web:** Next.js + TypeScript.

## Service boundaries

1. Identity and profiles.
2. Catalogue and metadata.
3. Source resolver / integration adapters.
4. Library and sharing permissions.
5. Upload orchestration.
6. Playback session and watch progress.
7. Administration and moderation.

## Playback source contract (future)

Each integration adapter should return a normalised result:

- `sourceId`
- `mediaId`
- `providerName`
- `playbackType` (`hls`, `dash`, `mp4`, `native`)
- `playbackUri` (short-lived signed URL or provider SDK reference)
- `expiresAt`
- `requiresDrm`
- `drmScheme` (if applicable and licensed)
- `subtitleTracks`
- `audioTracks`
- `rights/territory metadata`

Never persist long-lived signed playback URLs. Resolve sources server-side and return short-lived playback sessions after checking user entitlement and territory. This service is not part of the static $0 milestone.

## Add-on compatibility (disabled in prototype)

A future Stremio-compatible adapter must fetch manifests and responses through a hardened server-side proxy, enforce timeouts and response-size limits, block private/link-local IP ranges, validate redirects and content types, and maintain an administrator allow-list. Validate rights before surfacing or playing any result. Compatibility does not confer distribution rights. Do not proxy add-ons from the static browser app.

## Upload pipeline (postponed)

Cloud uploads are intentionally disabled. A future upload service will need authenticated upload sessions, quota/MIME/size checks, private object storage, processing state, secure delivery, and content-rights checks. Cloudflare Stream and R2 are not enabled during $0 development.

## Security requirements

- RLS on all user-owned database records.
- Admin/service-role secrets server-side only.
- Short-lived signed URLs for private assets.
- Explicit invitation acceptance for shared libraries.
- SSRF protections for external URLs and add-on manifests.
- Rate limits and upload quotas.
- Malware/content scanning where appropriate.
- Audit logs for administrative actions.
- Rights, takedown and privacy workflows before public launch.

## Upgrade decision

Do not enable a paid service automatically. Before any upgrade, document the feature requirement, free alternatives, expected usage, maximum monthly budget, and obtain explicit owner approval.
