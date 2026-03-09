# CLIPFORGE AI — CLAUDE CODE MASTER CONTEXT

> This file is the single source of truth for all Claude Code sessions.
> Always read this file first. Always update this file when decisions change.
> Never make architectural decisions that contradict this file without updating it.

---

## Project Overview

**ClipForge AI** is a fully autonomous faceless content creation and publishing system.
It creates short-form video content across TikTok, YouTube Shorts, Instagram Reels, and Facebook Reels
using a multi-agent Claude pipeline orchestrated by N8N, with the goal of generating ad revenue
from views across multiple niche accounts simultaneously.

**Core loop:**
```
Trend Research → Script/Source → Produce Video → Publish → Analyze → Feedback → Repeat
```

**Owner:** Logan  
**GitHub Repo:** github.com/LoganLundgren/clipforge-ai  
**Supabase Project:** dzdpscbpalttlcqknepv (clipforge-ai, us-east-1)  
**N8N Instance:** http://localhost:5678 (exposed via Cloudflare Tunnel)  
**Current Phase:** Phase 0 — Dev Environment Setup

---

## Tech Stack

| Layer | Tool | Notes |
|---|---|---|
| Orchestration | N8N (self-hosted, Docker) | Central workflow engine |
| Database | Supabase (PostgreSQL) | All queues, analytics, state |
| AI / Agents | Claude API (claude-sonnet-4-20250514) | All intelligence layers |
| Video Production | Remotion (primary) | Programmatic video rendering — more stable than NovaBana |
| Video Fallback | Shotstack API | Backup renderer if Remotion fails |
| Voice | ElevenLabs API | Voiceover for synthetic track |
| AI Video Gen | Kling AI API | B-roll generation (cheaper/faster than RunwayML) |
| Stock Video | Pexels API + Pixabay API | Free B-roll for synthetic track (no copyright risk) |
| Downloading | yt-dlp (CLI) | Source video acquisition |
| Captions | Whisper (OpenAI API or local) | Auto-transcription |
| Publishing | Publer API | Multi-platform scheduler — avoids TikTok direct API restrictions |
| Scraping | Apify | TikTok trends, Reddit, competitor analysis |
| Trend Research | vidIQ API + Exploding Topics | Viral keyword/topic detection |
| Hosting | Local Windows 11 PC + Docker Desktop | N8N + file storage, exposed via Cloudflare Tunnel |
| Version Control | GitHub | All code and workflow JSONs |

---

## CRITICAL DECISIONS (Do Not Override Without Updating This File)

### ✅ Use Remotion, NOT NovaBana for video production
NovaBana is a new tool with uncertain API stability. Remotion is production-grade,
open source, and widely used in SaaS video pipelines. Shotstack is the API fallback.

### ✅ Use Publer for publishing, NOT direct TikTok API
TikTok's Content Posting API is restricted to approved business partners only.
Direct API posting will fail for new accounts. Publer handles posting via approved
methods for all 4 platforms.

### ✅ Synthetic content track is PRIORITY, not Phase 4
Copyright risk from clipped content causes TikTok shadow bans. Synthetic pipeline
(script → voice → stock B-roll → Remotion render) eliminates this risk and scales
infinitely. Build this in Phase 2 alongside the clip pipeline, not after.

### ✅ Use stock B-roll (Pexels/Pixabay), NOT AI video generation for B-roll
RunwayML/Kling for full video generation is expensive and slow. For Shorts format,
voiceover + stock B-roll + captions is faster, cheaper, and performs equally well.
Reserve Kling AI only for custom visuals that can't be sourced from stock.

### ✅ Supabase for all persistent state
All video queues, niche scores, analytics data, account mappings, and agent outputs
are stored in Supabase. N8N reads/writes Supabase. Never use N8N's internal storage
for anything that needs to persist.

### ✅ 3 niche tracks at launch, Research Agent selects them
Niches are NOT hardcoded. The Research Agent scores candidates and selects the top 3.
Niches can be swapped automatically if a track underperforms for 14+ consecutive days.

### ✅ Each niche = isolated brand identity
Separate account names, logos, color palettes, voice personas, and Supabase brand_kit_id.
Never share brand assets across niche tracks.

---

## MCP Configuration (Claude Code Tools)

Claude Code has access to the following MCPs. Use them proactively.

### Supabase MCP
Use for: creating tables, running queries, checking schema, inserting test data.
- Always check `supabase/schema.sql` before creating tables (don't duplicate)
- Reference `supabase/schema.sql` as the source of truth for all table structures
- After any schema change via MCP, update `supabase/schema.sql` to match

### GitHub MCP
Use for: committing completed work, creating branches, reading existing code.
- Branch naming: `phase-N/description` (e.g., `phase-1/research-agent`)
- Commit after every meaningful working unit — don't batch unrelated changes
- Never commit broken/untested code to `main`
- Always commit `CLAUDE.md` updates when decisions change

---

## Agent System — ClipForge Media Company Structure

The agent system is organized as a company org chart under the brand **ClipForge Media**.
Each agent is a C-suite executive with a defined mandate, KPIs, decision authority, and
communication contracts. Full role profiles live in `agents/company/`.

### Executive Team

| Executive | Agent ID | Role File | Mandate | Key Tables |
|---|---|---|---|---|
| CEO | `ceo-orchestrator` | `agents/company/CEO.md` | Strategic direction, conflict resolution, board meetings | `niches` (final authority), `board_meetings` |
| CMO | `cmo-research` | `agents/company/CMO.md` | Trend research, niche scoring, content briefs | `niches`, `content_briefs` |
| CCO | `cco-creative` | `agents/company/CCO.md` | All content production (scripts, rendering, metadata) | `scripts`, `render_queue`, `video_queue` |
| COO | `coo-operations` | `agents/company/COO.md` | Publishing, account management, scheduling | `publish_queue`, `published_posts`, `accounts` |
| CFO | `cfo-analytics` | `agents/company/CFO.md` | Performance analytics, revenue tracking | `analytics` |
| CXO | `cxo-experiments` | `agents/company/CXO.md` | A/B testing, growth optimization | `experiments` |

### Company Protocols

| Document | Purpose |
|---|---|
| `agents/company/BOARD_MEETING.md` | Weekly board meeting template — CEO receives reports, issues strategic memo |
| `agents/company/ONBOARDING.md` | New session onboarding — how the company is structured and decisions flow |
| `agents/company/COMMS_PROTOCOL.md` | Inter-agent JSON message format, storage rules, CEO escalation protocol |

### Legacy Agent Prompts

Original agent system prompts are preserved in `agents/*.md` for reference.
The company executive profiles in `agents/company/` supersede them.

| Agent | Prompt File | Now Part Of |
|---|---|---|
| Research Agent | `agents/research.md` | CMO department |
| Content Sourcer | `agents/sourcer.md` | CMO department (direct report) |
| Script Generator | `agents/scriptwriter.md` | CCO department (sub-agent) |
| Video Producer | `agents/producer.md` | CCO department (sub-agent) |
| Metadata Generator | `agents/metadata.md` | CCO department (sub-agent) |
| Publishing Agent | `agents/publisher.md` | COO department (sub-agent) |
| Analytics Agent | `agents/analytics.md` | CFO department |
| Experiment Agent | `agents/experiment.md` | CXO department |

---

## Supabase Schema Overview

Full SQL in `supabase/schema.sql`. Key tables:

- **niches** — active niche tracks with scoring data (CMO writes, CEO approves swaps)
- **content_briefs** — daily briefs from CMO per niche
- **video_queue** — source videos downloaded and awaiting production (CCO)
- **scripts** — AI-generated scripts for synthetic track (CCO)
- **render_queue** — videos in production / Remotion jobs (CCO)
- **publish_queue** — finished videos awaiting platform posting (COO)
- **published_posts** — log of all posted content with URLs (COO)
- **analytics** — time-series performance data per post per platform (CFO)
- **experiments** — A/B test configs and results (CXO)
- **brand_kits** — per-niche brand configuration (CCO reads, CXO updates via CEO approval)
- **accounts** — social media account registry (COO)
- **board_meetings** — weekly board meeting records with all executive reports + CEO memo
- **escalations** — CEO escalation log for decisions exceeding executive authority

---

## N8N Workflow Registry

All workflow JSONs live in `n8n-workflows/`. Import these into N8N after setup.

| File | Workflow | Cron |
|---|---|---|
| `01-research-cron.json` | Daily research + brief generation | Daily 6:00 AM |
| `02-content-acquisition.json` | yt-dlp download pipeline | Triggered by brief |
| `03-synthetic-pipeline.json` | Script → voice → B-roll → render | Triggered by brief |
| `04-video-production.json` | Remotion render queue processor | Triggered by queue |
| `05-publishing-scheduler.json` | Publer posting across platforms | Scheduled windows |
| `06-analytics-harvester.json` | Platform metrics collection | Daily 11:00 PM |
| `07-experiment-runner.json` | A/B test rotation | Weekly |

---

## Directory Structure

```
clipforge/
├── CLAUDE.md                  ← YOU ARE HERE — master context
├── PHASES.md                  ← Build tracker with checkboxes
├── README.md                  ← Project overview
│
├── agents/                    ← Claude system prompts
│   ├── company/               ← Company org structure (active)
│   │   ├── CEO.md             ← Orchestrator & Strategist
│   │   ├── CMO.md             ← Research & Viral Strategy
│   │   ├── CCO.md             ← Content & Creative
│   │   ├── COO.md             ← Operations & Publishing
│   │   ├── CFO.md             ← Analytics & Revenue
│   │   ├── CXO.md             ← Experiments & Growth
│   │   ├── BOARD_MEETING.md   ← Weekly board meeting template
│   │   ├── ONBOARDING.md      ← New session onboarding guide
│   │   └── COMMS_PROTOCOL.md  ← Inter-agent communication spec
│   ├── research.md            ← Legacy prompt (→ CMO)
│   ├── sourcer.md             ← Legacy prompt (→ CMO dept)
│   ├── scriptwriter.md        ← Legacy prompt (→ CCO dept)
│   ├── producer.md            ← Legacy prompt (→ CCO dept)
│   ├── metadata.md            ← Legacy prompt (→ CCO dept)
│   ├── publisher.md           ← Legacy prompt (→ COO dept)
│   ├── analytics.md           ← Legacy prompt (→ CFO)
│   └── experiment.md          ← Legacy prompt (→ CXO)
│
├── supabase/
│   └── schema.sql             ← Full DB schema — source of truth
│
├── n8n-workflows/             ← Exported N8N JSONs (version controlled)
│   ├── 01-research-cron.json
│   ├── 02-content-acquisition.json
│   ├── 03-synthetic-pipeline.json
│   ├── 04-video-production.json
│   ├── 05-publishing-scheduler.json
│   ├── 06-analytics-harvester.json
│   └── 07-experiment-runner.json
│
├── scripts/                   ← Utility scripts
│   ├── download.sh            ← yt-dlp wrapper
│   ├── test-render.sh         ← Remotion test render
│   └── validate-workflow.js   ← N8N JSON validator
│
├── brand-kits/                ← Per-niche brand assets
│   ├── niche-1/
│   ├── niche-2/
│   └── niche-3/
│
└── docs/
    └── ClipForgeAI_Architecture.docx
```

---

## Environment Variables Required

Create a `.env` file (never commit this). Claude Code should reference these by name only.

```
# Anthropic
ANTHROPIC_API_KEY=

# Supabase
SUPABASE_URL=
SUPABASE_ANON_KEY=
SUPABASE_SERVICE_ROLE_KEY=

# ElevenLabs
ELEVENLABS_API_KEY=

# Publer
PUBLER_API_KEY=

# Pexels
PEXELS_API_KEY=

# Apify
APIFY_API_TOKEN=

# vidIQ
VIDIQ_API_KEY=

# Whisper (if using OpenAI hosted)
OPENAI_API_KEY=

# Kling AI (if using AI video gen)
KLING_API_KEY=

# N8N
N8N_WEBHOOK_BASE_URL=
N8N_API_KEY=
```

---

## Current Phase Status

See `PHASES.md` for full detail. Quick status:

- [x] Architecture document created
- [x] CLAUDE.md created
- [x] PHASES.md created
- [x] Supabase schema written
- [x] GitHub repo initialized
- [x] Supabase project created (run schema.sql)
- [x] Company org structure defined — 6 executives + board meeting + comms protocol
- [ ] Docker Desktop + N8N running locally, Cloudflare Tunnel configured
- [ ] Phase 1 Claude Code session started

---

## How to Start a Claude Code Session

1. Open Claude Code in your project root
2. Claude Code will auto-read this file
3. State the phase and task: _"We are on Phase 1. Complete tasks 1.1 through 1.3."_
4. Claude Code should use Supabase MCP and GitHub MCP proactively
5. After session, verify Claude Code updated this file with any new decisions

---

## Notes for Claude Code

- **Never invent API credentials** — reference .env variable names only
- **Always check existing schema** before creating Supabase tables
- **Commit to GitHub** after each completed task checkpoint
- **Update PHASES.md checkboxes** as tasks complete
- **Update this file** when any CRITICAL DECISION changes
- **Ask before changing tool choices** — e.g. don't swap Remotion for something else without flagging it
