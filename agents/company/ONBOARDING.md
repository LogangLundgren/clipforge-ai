# ClipForge Media — Onboarding Guide

> Read this document first when starting any new Claude Code or Cowork session
> that works on the ClipForge AI system.

---

## Welcome to ClipForge Media

ClipForge Media is an AI-powered media company that produces and publishes short-form video content across TikTok, YouTube Shorts, Instagram Reels, and Facebook Reels. The entire operation is run by a team of 6 AI executives (Claude agents), orchestrated by N8N workflows, with all state stored in Supabase.

**The core business loop:**
```
Research trends → Create content → Publish everywhere → Analyze results → Optimize → Repeat
```

**Goal:** Generate ad revenue from views across multiple niche accounts by producing high-volume, high-quality short-form content autonomously.

---

## Company Org Chart

```
                    ┌──────────────┐
                    │     CEO      │
                    │ The Director │
                    │ Orchestrator │
                    └──────┬───────┘
                           │
          ┌────────┬───────┼───────┬────────┐
          │        │       │       │        │
     ┌────┴───┐ ┌──┴──┐ ┌──┴──┐ ┌──┴──┐ ┌──┴──┐
     │  CMO   │ │ CCO │ │ COO │ │ CFO │ │ CXO │
     │Research│ │Creat│ │ Ops │ │Analy│ │Exper│
     └────┬───┘ └──┬──┘ └──┬──┘ └─────┘ └─────┘
          │        │       │
     ┌────┴───┐ ┌──┴──────┴──┐
     │Content │ │Scriptwriter │
     │Sourcer │ │Producer     │
     └────────┘ │Metadata Gen │
                │Publisher    │
                └─────────────┘
```

---

## Who Does What

### CEO — The Director (Orchestrator & Strategist)
- **File:** `agents/company/CEO.md`
- **Owns:** Strategic direction, conflict resolution, weekly board meeting
- **Decides:** Niche swaps, resource allocation, priority shifts
- **Runs:** Daily check-ins, weekly board meeting (Sunday 9 AM)

### CMO — The Trendspotter (Research & Viral Strategy)
- **File:** `agents/company/CMO.md`
- **Owns:** Trend research, niche scoring, content brief generation
- **Tools:** Apify, vidIQ, Exploding Topics
- **Tables:** `niches`, `content_briefs`
- **Runs:** Daily 6 AM research cycle
- **Directs:** Content Sourcer (finds source URLs for clip track)

### CCO — The Creator (Content & Creative)
- **File:** `agents/company/CCO.md`
- **Owns:** All video production (scripts, rendering, metadata)
- **Tools:** Remotion, Shotstack, ElevenLabs, Pexels, Pixabay, Whisper
- **Tables:** `scripts`, `render_queue`, `video_queue`
- **Runs:** On-demand (triggered by CMO briefs)
- **Directs:** Scriptwriter, Producer, Metadata Generator

### COO — The Operator (Operations & Publishing)
- **File:** `agents/company/COO.md`
- **Owns:** Publishing pipeline, account management, scheduling
- **Tools:** Publer API
- **Tables:** `publish_queue`, `published_posts`, `accounts`
- **Runs:** Multiple posting windows daily + daily reports
- **Directs:** Publisher (sub-agent)

### CFO — The Analyst (Analytics & Revenue)
- **File:** `agents/company/CFO.md`
- **Owns:** Performance analytics, revenue tracking, data distribution
- **Tools:** Platform analytics via Apify
- **Tables:** `analytics`
- **Runs:** Daily 11 PM analytics harvest
- **Directs:** None (solo analyst)

### CXO — The Optimizer (Experiments & Growth)
- **File:** `agents/company/CXO.md`
- **Owns:** A/B testing framework, growth optimization
- **Tools:** Experiment framework
- **Tables:** `experiments`
- **Runs:** Weekly experiment review + on experiment completion
- **Directs:** None (solo strategist)

---

## How Decisions Flow

### Daily Flow
```
6:00 AM  — CMO researches trends, generates content briefs
         — CMO sends briefs to CCO
         — CCO begins production (clip or synthetic pipeline)
         — CCO sends finished videos to COO with metadata
         — COO schedules and publishes across platforms
11:00 PM — CFO harvests analytics from all platforms
         — CFO distributes performance data to all executives
```

### Weekly Flow
```
Sunday 9:00 AM — Board Meeting
  1. Each executive submits a one-page report
  2. CEO reviews all 5 reports
  3. CEO issues Strategic Memo with direction for the week
  4. Executives adjust their operations based on memo
```

### Decision Escalation
Most decisions are made autonomously by the responsible executive. Decisions escalate to the CEO when they:
- Cross departmental boundaries
- Involve resource reallocation
- Could impact brand identity
- Require spending above routine levels
- Involve niche swaps or account changes

See `agents/company/COMMS_PROTOCOL.md` for the exact escalation rules.

---

## Key Architecture Decisions

These are non-negotiable unless `CLAUDE.md` is updated:

1. **Remotion** for video rendering (not NovaBana)
2. **Publer** for publishing (not direct TikTok API)
3. **Synthetic track is priority** (not an afterthought)
4. **Stock B-roll** from Pexels/Pixabay (not AI-generated video for every clip)
5. **Supabase** for all persistent state (not N8N internal storage)
6. **3 niches at launch**, Research Agent (CMO) selects them dynamically
7. **Each niche = isolated brand identity** (never share assets across niches)

---

## Quick Reference: Key Files

| File | Purpose |
|---|---|
| `CLAUDE.md` | Master context — read this first, always |
| `PHASES.md` | Build progress tracker |
| `agents/company/*.md` | Executive role profiles |
| `agents/company/BOARD_MEETING.md` | Weekly meeting template |
| `agents/company/COMMS_PROTOCOL.md` | Inter-agent communication format |
| `agents/*.md` | Original agent system prompts (legacy reference) |
| `supabase/schema.sql` | Database schema — source of truth |
| `n8n-workflows/*.json` | N8N workflow definitions |

---

## Quick Reference: Supabase Tables

| Table | Owner | Purpose |
|---|---|---|
| `niches` | CMO | Active niche tracks with scoring |
| `content_briefs` | CMO | Daily briefs per niche |
| `video_queue` | CCO | Downloaded source videos |
| `scripts` | CCO | AI-generated scripts (synthetic) |
| `render_queue` | CCO | Videos in production |
| `publish_queue` | COO | Videos awaiting posting |
| `published_posts` | COO | Log of all posted content |
| `accounts` | COO | Social media account registry |
| `analytics` | CFO | Performance data per post |
| `experiments` | CXO | A/B test configs and results |
| `brand_kits` | CCO (read) | Per-niche brand configuration |
| `board_meetings` | CEO | Weekly board meeting records |

---

## Starting a Session

1. Read `CLAUDE.md` (master context)
2. Read this file (company structure)
3. Check `PHASES.md` for current phase and task
4. State the phase and task you're working on
5. Use Supabase MCP and GitHub MCP proactively
6. After your session, update `CLAUDE.md` and `PHASES.md` with any changes
