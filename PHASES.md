# CLIPFORGE AI — PHASES BUILD TRACKER

> Check off tasks as they complete. Claude Code should update this file after each session.
> Current phase is always the first phase with unchecked boxes.

---

## PHASE 0 — Dev Environment Setup
**Goal:** Repo, Supabase, and N8N ready. Zero product code written yet.

- [x] Architecture document created (`docs/ClipForgeAI_Architecture.docx`)
- [x] CLAUDE.md written
- [x] PHASES.md written
- [x] Supabase schema written (`supabase/schema.sql`)
- [x] Agent system prompts written (`agents/*.md`)
- [x] GitHub repo initialized at `github.com/LoganLundgren/clipforge-ai`
- [x] All files committed to `main` branch
- [x] Supabase project created (free tier — project ID: dzdpscbpalttlcqknepv)
- [x] Schema applied via Supabase MCP (12 tables, all RLS enabled)
- [x] `.env.example` created with placeholder keys (`.env` in .gitignore)
- [x] Local Windows 11 PC designated as host (replaces VPS)
- [ ] Docker Desktop for Windows installed
- [ ] N8N running via Docker Compose on Windows
- [ ] Cloudflare Tunnel installed and exposing N8N publicly
- [ ] N8N accessible via browser (localhost + tunnel URL)
- [ ] Supabase connection tested from N8N

**Exit criteria:** N8N is live (locally via Docker + Cloudflare Tunnel), Supabase schema is applied, repo has all foundation files.

---

## PHASE 0.5 — Company Org Structure
**Goal:** Agent system restructured as a company org chart with defined roles, communication protocols, and governance.

- [x] Company org structure defined — 6 executive agents with role profiles
- [x] CEO (Orchestrator & Strategist) — `agents/company/CEO.md`
- [x] CMO (Research & Viral Strategy) — `agents/company/CMO.md`
- [x] CCO (Content & Creative) — `agents/company/CCO.md`
- [x] COO (Operations & Publishing) — `agents/company/COO.md`
- [x] CFO (Analytics & Revenue) — `agents/company/CFO.md`
- [x] CXO (Experiments & Growth) — `agents/company/CXO.md`
- [x] Board meeting template created — `agents/company/BOARD_MEETING.md`
- [x] Onboarding guide created — `agents/company/ONBOARDING.md`
- [x] Communications protocol defined — `agents/company/COMMS_PROTOCOL.md`
- [x] CLAUDE.md updated to reference company structure
- [x] PHASES.md updated with Phase 0.5

**Exit criteria:** All 6 executive role profiles written with KPIs, decision authority, and I/O contracts. Board meeting template, onboarding doc, and comms protocol complete. CLAUDE.md references new structure.

---

## PHASE 1 — Research Agent + Content Acquisition
**Goal:** Research Agent running daily, yt-dlp downloading source videos, clip queue populating Supabase.

### 1.1 Research Agent
- [ ] `agents/research.md` system prompt finalized and tested
- [ ] N8N workflow `01-research-cron.json` built
- [ ] Apify scraper configured for TikTok trends
- [ ] vidIQ API key obtained and tested
- [ ] Research Agent produces valid `content_briefs` rows in Supabase
- [ ] Cron running at 6AM daily
- [ ] Test run: verify 3 briefs generated (one per niche track)

### 1.2 Content Sourcer (Clip Track)
- [ ] `agents/sourcer.md` system prompt finalized
- [ ] yt-dlp installed on Windows, `scripts/download.sh` working
- [ ] N8N workflow `02-content-acquisition.json` built
- [ ] Sourcer Agent reads brief from Supabase, returns source URLs
- [ ] N8N executes yt-dlp download, stores file path + metadata in `video_queue`
- [ ] Test run: 5 videos downloaded and queued correctly

### 1.3 Brand Kits x3
- [ ] 3 niche tracks selected (Research Agent output or manual seed for first run)
- [ ] Brand identity created for Niche 1: name, color hex, font, voice style
- [ ] Brand identity created for Niche 2
- [ ] Brand identity created for Niche 3
- [ ] Brand kit rows inserted into `brand_kits` Supabase table
- [ ] `brand-kits/niche-1/`, `niche-2/`, `niche-3/` folders created with assets

### 1.4 Manual Validation
- [ ] Manually download 5 test source videos
- [ ] Confirm video metadata stored correctly in Supabase
- [ ] Confirm brief → source → queue flow works end to end

**Exit criteria:** Every morning, 3 content briefs are generated and source videos are in the queue automatically.

---

## PHASE 2 — Synthetic Pipeline + Video Production
**Goal:** Both pipelines (clip + synthetic) producing finished MP4s ready to publish.
**Note:** Synthetic track runs in parallel with clip track — NOT after it.

### 2.1 Synthetic Pipeline — Script
- [ ] `agents/scriptwriter.md` system prompt finalized
- [ ] Script generator produces 30–60s scripts with hook, body, CTA
- [ ] Scripts stored in `scripts` Supabase table
- [ ] N8N workflow `03-synthetic-pipeline.json` — script step built

### 2.2 Synthetic Pipeline — Voice
- [ ] ElevenLabs API key obtained
- [ ] Voice personas created: one per niche track
- [ ] ElevenLabs node in N8N generating voiceover audio from script
- [ ] Audio files stored locally with path saved to `scripts` table

### 2.3 Synthetic Pipeline — B-roll
- [ ] Pexels API key obtained
- [ ] B-roll fetcher: script keywords → Pexels search → download clips
- [ ] B-roll clips stored locally, paths saved to render job record

### 2.4 Remotion Setup
- [ ] Remotion installed locally (`npm install @remotion/cli`)
- [ ] Base video template created: 9:16, 1080x1920, 30fps
- [ ] Caption component built (word-by-word highlight style)
- [ ] Hook overlay component built (first 2s text overlay)
- [ ] Watermark/branding component built (per brand_kit_id)
- [ ] `scripts/test-render.sh` working — renders a test video

### 2.5 Clip Track — Video Production
- [ ] N8N workflow `04-video-production.json` built
- [ ] Remotion renders clipped source video with captions + branding
- [ ] `agents/producer.md` — selects best clip window from source
- [ ] Finished MP4s stored locally, path logged to `render_queue`

### 2.6 Synthetic Track — Full Assembly
- [ ] Remotion renders: B-roll + voiceover + captions + branding
- [ ] Synthetic output joins same `render_queue` table
- [ ] Both tracks produce identical output format (interchangeable from here)

### 2.7 Metadata Generation
- [ ] `agents/metadata.md` system prompt finalized
- [ ] Metadata Agent generates per-platform: title, description, hashtags, thumbnail prompt
- [ ] Metadata stored in `publish_queue` table linked to render

**Exit criteria:** Both pipelines producing finished, platform-ready 9:16 MP4s with metadata. No manual editing needed.

---

## PHASE 3 — Publishing + Accounts
**Goal:** Fully automated posting across all 4 platforms via Publer. Accounts live and growing.

### 3.1 Account Setup
- [ ] Create account set for Niche 1 (TikTok, YouTube, Instagram, Facebook)
- [ ] Create account set for Niche 2
- [ ] Create account set for Niche 3
- [ ] All accounts registered in `accounts` Supabase table
- [ ] Unique email addresses per account group
- [ ] Profile images, bios, branding applied to all accounts

### 3.2 Publer Setup
- [ ] Publer account created
- [ ] All 12 social accounts connected to Publer (3 niches × 4 platforms)
- [ ] Publer API key obtained, stored in `.env`
- [ ] Test post via Publer API confirmed working

### 3.3 Publishing Agent
- [ ] `agents/publisher.md` system prompt finalized
- [ ] N8N workflow `05-publishing-scheduler.json` built
- [ ] Posting windows configured per platform (see CLAUDE.md)
- [ ] Publisher reads from `publish_queue`, posts via Publer, logs to `published_posts`
- [ ] Test: 1 video posted to all 4 platforms successfully

### 3.4 Posting Ramp-Up
- [ ] Week 1: 1 post/day per account (manual check each day)
- [ ] Week 2: 2 posts/day per account
- [ ] Week 3+: Full automation, 2–3 posts/day

**Exit criteria:** Content posting automatically to all 12 accounts on schedule. Zero manual uploads.

---

## PHASE 4 — Analytics + Intelligence Loop
**Goal:** System self-optimizes. Winners replicated. Losers cut. Niches auto-swap.

### 4.1 Analytics Harvester
- [ ] Platform analytics APIs connected (YouTube Analytics, TikTok, Meta)
- [ ] N8N workflow `06-analytics-harvester.json` built
- [ ] `agents/analytics.md` system prompt finalized
- [ ] Daily metrics collected and stored in `analytics` table
- [ ] Winner/loser flagging working (>50% above avg = winner)

### 4.2 Research Feedback Loop
- [ ] Analytics Agent writes weekly intelligence summary to Supabase
- [ ] Research Agent reads intelligence summary in next daily run
- [ ] Research Agent adjusts niche scoring based on real performance data
- [ ] Test: confirm Research Agent brief changes after injecting mock analytics data

### 4.3 Winner Amplification
- [ ] N8N trigger: when `analytics` flags a winner, auto-create 3 follow-up briefs on same topic
- [ ] Follow-up briefs fed into production pipeline immediately

### 4.4 Niche Auto-Swap
- [ ] N8N monitors niche performance: flag if avg views < threshold for 14 days
- [ ] Research Agent scores next candidate niche
- [ ] Swap executes: new brand_kit_id, new accounts, new brief direction

### 4.5 Performance Dashboard
- [ ] Supabase dashboard view (or simple HTML page) showing:
  - Views per niche per day (7d, 30d)
  - Top 10 videos all-time
  - Current niche scores
  - Revenue progress vs monetization thresholds

**Exit criteria:** System detects its own winners and replicates them without manual input.

---

## PHASE 5 — A/B Experimentation + Scale
**Goal:** Systematic format testing. Expand to 5+ niches. Monetization programs unlocked.

### 5.1 Experiment Agent
- [ ] `agents/experiment.md` system prompt finalized
- [ ] Experiment configs in `experiments` Supabase table (hook style, length, caption style)
- [ ] N8N workflow `07-experiment-runner.json` — rotates variants weekly
- [ ] Analytics Agent reports per-variant performance
- [ ] Winning variants become new defaults in brand_kit configs

### 5.2 Thumbnail Agent
- [ ] Thumbnail generation added to metadata pipeline
- [ ] Auto-generated thumbnails applied to YouTube and Facebook posts

### 5.3 Monetization Applications
- [ ] Apply for YouTube Partner Program (1,000 subs + 10M Shorts views)
- [ ] Apply for TikTok Creativity Program (10K followers + 100K views)
- [ ] Track progress per channel in `accounts` table

### 5.4 Scale to 5 Niches
- [ ] Research Agent running with history — selects 2 new niches
- [ ] New brand kits created
- [ ] New accounts created and connected to Publer
- [ ] New niche tracks enter full pipeline

### 5.5 Long-Term Options
- [ ] Explore Pinterest Video + Snapchat Spotlight as additional platforms
- [ ] Evaluate packaging this as a SaaS product for other creators
- [ ] Consider residential proxy rotation if account safety becomes an issue

**Exit criteria:** Multiple monetization programs active. System running with minimal intervention. Revenue incoming.

---

## DECISION LOG

| Date | Decision | Reason |
|---|---|---|
| 2026-03-06 | Use Remotion over NovaBana | NovaBana API stability risk; Remotion is production-grade OSS |
| 2026-03-06 | Use Publer over direct TikTok API | TikTok Content Posting API restricted to approved partners only |
| 2026-03-06 | Synthetic track moves to Phase 2 | Copyright/shadow ban risk from clipped content too high to defer |
| 2026-03-06 | Stock B-roll over AI video gen | Cheaper, faster, equivalent quality for Shorts format |
| 2026-03-06 | Add Experiment Agent | A/B testing is how you compound growth — most farms skip this |
| 2026-03-06 | Local Windows PC replaces VPS | Stable home internet + Cloudflare Tunnel; eliminates $6/mo VPS cost |
| 2026-03-08 | Agent system restructured as company org chart | 6 C-suite executives with KPIs, decision authority, board meetings, and comms protocol — clearer ownership and escalation paths |
