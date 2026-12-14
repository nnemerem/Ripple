# Instagram Parity — PRD + Roadmap

**Purpose:** maintain the 25-module implementation tracker: verified code already present, what still blocks parity, and what needs real-device/backend validation. This is a scope tracker, not a claim of full Instagram parity.

**Verification note:** statuses below are source-level estimates, not end-to-end certification. Supabase schema/deployment, third-party credentials, device behavior, and production operations must be verified against the active Sparrow project before a feature is called complete.

**Levels:**

- **Level 1 — Visual:** screens, navigation, interaction states, accessibility, responsive behavior.
- **Level 2 — Functional:** complete, tested user journeys backed by the active database and policies.
- **Level 3 — Platform:** production moderation, recommendations, analytics, media processing, operations, and scale.

Percentages are intentionally omitted until the full checklist can be verified against a running backend and devices.

---

## Honest status by module

> Sources: `lib/presentation/**`, `lib/services/**`, `lib/core/**`, `lib/config/**`, `web/`, `.github/workflows/**`, `supabase/migrations/**`, `pubspec.yaml`, and `test/`. Code presence is not proof that the active backend has migrations applied.

| # | Module | Est. status | What exists today (verified) | What's missing |
|---|---|---|---|---|
| 01 | Authentication & Accounts | **🟡 ~65%** | Email/password sign-up and login; dedicated email-confirmation screen with resend cooldown; unconfirmed-login recovery; password reset email; profile creation deferred until an authenticated session and repaired only when missing after confirmed login; guest mode; session restore; auth guards; mapped backend errors. | Real-project end-to-end auth verification; OAuth providers; MFA/passkeys; trusted-device and session controls; password-reset deep-link completion; server-backed account deactivation/deletion. |
| 02 | User Profiles | **🟡 ~70%** | Avatar, username, display name, bio, website, profile tabs/edit/share, up to three pinned Chirps on profiles, private-account setting, blocked/restricted account screens, profile reviews/ratings with helpful votes and reviewer-owned edit/delete controls, and profile navigation. | QR codes; reliable public web profile URLs; complete followers/following management and requests; device/backend verification. |
| 03 | Home Feed | **🟡 ~60%** | Following/Favorites feeds, pull-to-refresh, infinite scroll, paginated posts (10/page), unread-notification badge, story bar (one ring per user, viewed dimming, hide-on-report), shimmer skeleton loaders, empty state. | Suggested posts, algorithmic ranking, sponsored posts, hide-post, "not interested", full "suggested" feed. |
| 04 | Posts & Publishing | **🟡 ~70%** | Photo/carousel/video chirps, captions, hashtag suggestions, deletion, device-local Chirp drafts (auto-save, resume, delete, media retention), owner editing for captions, locations and per-media accessibility descriptions, threaded reply service/UI, saved collections and collection UI, guest guard. | People tagging, cross-posting, audience controls, structured geolocation; verify media upload and database policies on active project. |
| 05 | Stories | **🟡 ~65%** | Photo/video/text stories, drawing/text/emoji elements, 24-hour expiry, paced viewer, viewed state, story creation and viewer list, story replies delivered to DMs, poll voting with live vote distribution, question responses with owner inbox/notifications, Close Friends audience selector, quick emoji reactions with owner notifications. | Mentions, location/music stickers, highlights; apply story-response and audience migrations and validate privacy policies end-to-end. |
| 06 | Reels | **🟡 ~40%** | Reels feed (PageView), reel detail, like/save, thumbnails, video playback with aspect-ratio centering, comments list (count on reels), contextual search prompt on reels linked to prefilled search, creator-selected reel cover images. | Video trimming/editing, audio library, original audio, voiceovers, speed controls, effects/filters, transitions, captions burn-in, cover images (thumbnail exists — need to verify 2nd-pass upload path), Remix, collaboration, insights. |
| 07 | Interactions | **🟡 ~85%** | Like/unlike, double-tap like (animated heart burst), comments + add comments, share links, save/bookmark, comments count preview, comment deletion, comment-reply schema + service layer, reply UI on post + reel detail, contextual related-search chips in Chirp/Reel comment composers, custom realtime comment-typing indicators, saved collections, comment likes/reactions, mentions, pinning and reposts; selectable newest/top-liked/oldest comment ordering with local preference persistence. | Apply comment-typing migration; verify realtime, RLS, notifications and all interaction flows against an active backend/device. |
| 08 | Direct Messaging | **🟡 ~65%** | 1:1 text/image chat, realtime updates, read receipts, reactions, replies, edit/delete, typing indicators with custom text, emoji, color, animated dots/pulse styles, conversation list and guest guard. | Groups/admin, voice/video notes, forwarding, disappearing messages, online status, message requests, pinned chats, search; apply the custom typing migration and verify RLS/realtime on active project. |
| 09 | Explore & Search | **🟢 ~80%** | Explore page (For You / Following / Reels tabs, grid layout with 2/3 columns toggle), search users, posts, reels (`ilike`), follow/unfollow from results, skeletons, **search by hashtag, location, audio**, **suggested accounts**, **trending posts**, **recent searches** with clear-all. | Hashtag/location/audio result deep-links; trending ranking signals; location/audio result detail pages. |
| 10 | Notifications | **🟡 ~65%** | In-app likes/comments/follows/mentions/reactions notifications, unread badge/list, searchable category filters, individual and bulk read controls, paginated history, refresh without implicitly clearing unread state, deep links and per-category preference UI/persistence. | Device push delivery and permission/token lifecycle; message/live notifications; retention policy; verify server-side notification creation policies. |
| 11 | Following | **🟡 ~50%** | Follow/unfollow, private-account follow requests with pending/cancel/accept/reject flows and request inbox, remove follower, Close Friends list management, Favorites list with a dedicated prioritized feed, follower/following counts and profile stats. | Mutual-follower surfacing, activity-status controls; apply social migrations to the active project and validate RLS. |
| 12 | Audio & Music | **🔴 ~10%** | Music title/artist text attached to reels (stored, not used for discovery). | Music discovery, audio search, trending sounds, save audio, use audio in reels with attribution, audio pages. |
| 13 | Live Streaming | **🔴 ~0%** | — | Start/join live, live comments, reactions, guests, moderation, viewers, replay, notifications. |
| 14 | Shopping & Monetization | **🔴 ~0%** | — | Product tagging, shopping catalog, subscriptions, partnerships, branded content, gifts, monetization, payouts. |
| 15 | Privacy & Safety | **🟡 ~70%** | Reports/appeals UI and schema, hide story, auth/guest guards, private account, block/restrict, hidden words and comment filters with screens/services. | Moderation operations and enforcement, message/mention/tag controls, sensitive-content controls, account security checks; validate all RLS rules against deployed schema. |
| 16 | Settings & Preferences | **🟡 ~70%** | App preferences persisted locally (theme, notification categories), profile/settings flows, private account, data export UI, privacy/safety and legal screens, logout. | Device push wiring, localization/accessibility/data-usage controls, account center; backend-backed preference sync and account actions. |
| 17 | Content Moderation | **🟡 ~45%** | Report, moderation queue, appeals screens, report/appeal schema and service methods. | Production moderator authorization/workflow, enforcement actions, spam detection, audit trail and user-removal notifications; screens alone are not a live moderation system. |
| 18 | Creator & Professional Tools | **🟡 ~50%** | Dashboard, insights, scheduled-content and account-switching screens/routes. | Replace demo/static data with production metrics; server-side scheduling/publishing, authorization and analytics pipeline. |
| 19 | Video & Media Infrastructure | **🟡 ~40%** | Media delivery layer (`MediaService` with `supabase`/`cloudflare`/`cloudinary` providers, build-time dart-define), `cached_network_image` for avatars + posts, Cloudinary/Cloudflare target architecture documented (`docs/MEDIA_PIPELINE.md`). | Cloudinary transforms not wired server-side, video transcoding, adaptive streaming, upload retry, upload progress, CDN delivery (target architecture documented). Uploads still go through Supabase Storage. |
| 20 | Backend & Database | **🟡 ~45%** | Versioned SQL migrations, core social tables/policies, moderation/privacy/message-reaction schemas, Supabase auth/realtime services. | Confirm migrations are applied to the active Sparrow project; audit RLS/indexes, backup/restore, migration automation, search and realtime delivery. |
| 21 | Performance & Scalability | **🟡 ~40%** | Paginated feeds/search/reels, image caching, connectivity monitor, local offline database/queue foundations, loading/error states. | Wire queue replay to user actions; retry/backoff, profiling, rate limits, query/index tuning, load testing and production observability. |
| 22 | Interface & Experience | **🟡 ~70%** | Dark/light/system theme, responsive scroll surfaces, skeletons/empty/error states, accessibility work on key settings/preferences, native/PWA branding. | Full accessibility/keyboard audit, responsive desktop validation, remaining screen semantics, reduced-motion and localization checks. |
| 23 | Web App & PWA | **🟡 ~50%** | Flutter web shell, manifest/icons, service worker with app-shell/offline fallback, theme configuration. | Verify install/offline behavior on browsers; responsive desktop parity, push, universal links, shareable web routes, history and keyboard navigation. |
| 24 | Administration & Operations | **🔴 ~0%** | — | Admin dashboard, user/content management, report/ban management, analytics, system health, audit logs, feature flags. |
| 25 | Testing & QA | **🟡 ~45%** | Flutter test suite and CI analyze/test workflows exist; auth configuration and core services have targeted tests; release CI verifies Supabase dart-defines and URL/key consistency. | Reliable green full CI; widget/integration tests for auth and core flows; test on real Android/iOS/web devices and active Supabase project. |

**Overall:** the app has broad Level 1/2 feature coverage, but parity is still partial and is not production-certified. Prioritize the remaining Level 2 gaps and verify each against the active Supabase project and real devices before calling the checklist complete.

---

## Recommended development order (prioritized from current gaps)

**Phase 0 — Foundation (current gate)**
- Apply and verify the Sparrow project migrations, tables, RLS, and storage policies.
- Verify authentication end-to-end: sign-up with confirmation on/off, resend, confirmed login/profile repair, reset password, session restore, guest restrictions, and logout.
- Keep the existing Flutter test/CI harness green; add integration coverage for real auth and backend policies.
- Resolve critical auth/backend errors before starting additional feature work.

**Phase 1 — Core social (remaining)**
- Post editing, drafts, alt text, people/location tagging, audience controls, and cross-posting.
- Finish mutual-follower surfacing, profile URLs, and verified hashtag/location/audio deep links.
- Close remaining message-request/group-chat gaps and verify realtime/RLS behavior.

**Phase 2 — Media experience**
- Story stickers (polls, questions, location, music), story replies, viewers list, story highlights.
- Reels trimming/music attribution; scheduled posts.
- Image compression + upload progress indicator; media caching.

**Phase 3 — Discovery & creator tooling**
- Suggested accounts + feed ranking (heuristic: recency × engagement, follow-relative).
- Profile insights (followers gained, reach).
- Verified badges.
- Professional dashboard + account switching.

**Phase 4 — Platform-level**
- Recommendation engine; media pipeline; moderation; privacy engine (block/hide/report folders); analytics engine.
- PWA/offline fallback; accessibility pass; admin dashboard.

---

## Schema and operations verification checklist

Before any new feature lands, define in SQL:
- Replies, comment likes/pinning, reactions, privacy controls, message reactions, and moderation have versioned migrations in `supabase/migrations/`; verify they are applied to the active Sparrow project and match deployed policies.
- Collections: schema, service methods, and UI exist; verify create/add/remove/list against the active project. Profile pins: apply migration `20260101000018_profile_pinned_chirps.sql` before enabling pin/unpin and verify the three-pin database cap.
- Saved-post collections: `saved_posts` remains the default list; custom collections layer on top.
- Storage buckets: confirm bucket creation, ownership policies, path scoping and signed/public URL choices in the active project; do not assume commented SQL policies are deployed.
- Indexes: audit query plans and add feed/time-order indexes for posts/reels/stories/messages and unread notifications where needed.

## Known blockers / non-goals

- **No legal/compliance flags** (EU Digital Services Act moderation regime, Teen accounts).
- **No app store distribution** (Android via GitHub, not Play Store).
- **No monetization** of any kind.

## Bottom line

This tracker is not “finished” by marking every feature complete: it records both implemented surfaces and honest gaps. The immediate gate is **authentication + active-project schema verification**, followed by the remaining Level 2 user journeys. Treat each item as complete only after its backend migration, RLS policy, UI flow, automated test, and device behavior are verified.
