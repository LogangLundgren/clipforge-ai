# ClipForge Media — Daily Runbook

> The exact sequence of operations that runs each day. Each step maps to
> an N8N workflow node or trigger. Build your N8N workflows directly from
> this document.

---

## Schedule Overview

```
 6:00 AM  ─── CMO: Research + Brief Generation ─────────────────────┐
 6:15 AM  ─── CMO → CCO handoff: Briefs dispatched ────────────────┐│
 6:20 AM  ─── CCO: Source Acquisition (clip track) ─────────────────┤│
 6:20 AM  ─── CCO: Script + Voice + B-roll (synthetic track) ──────┤│
 ~7:00 AM ─── CCO: Remotion Render Queue processing ───────────────┤│
 ~8:00 AM ─── CCO → COO handoff: Rendered videos + metadata ───────┤│
                                                                    ││
 POSTING WINDOWS (COO executes throughout the day):                 ││
  7-9 AM   ─── TikTok primary, Instagram primary                   ││
  12-3 PM  ─── YouTube primary, TikTok secondary, Instagram sec.   ││
  1-4 PM   ─── Facebook primary                                    ││
  5-7 PM   ─── Instagram primary window 2                          ││
  7-11 PM  ─── TikTok primary window 2, YouTube secondary          ││
                                                                    ││
 8:00 PM  ─── COO: Daily publishing report to CEO ─────────────────┤│
 9:00 AM  ─── COO: Account health check ───────────────────────────┘│
11:00 PM  ─── CFO: Analytics Harvest ────────────────────────────────┘
11:30 PM  ─── CFO: Performance reports to all executives

WEEKLY (Sunday):
 10:00 AM ─── CXO: Experiment review + proposals
 12:00 PM ─── CEO: Board Meeting (collect reports, issue memo)
```

---

## Step-by-Step Operations

### Step 1: CMO — Research + Brief Generation
**Trigger:** Cron at 6:00 AM daily
**N8N Workflow:** `01-research-cron.json`

1. **Read active niches** from Supabase `niches` table (status = 'active')
2. **Read latest intelligence summary** from `intelligence_summaries` table
3. **Call Apify scrapers:**
   - TikTok trending topics scraper → returns top 50 trending topics
   - Reddit scraper for niche-relevant subreddits → returns hot posts
4. **Call vidIQ API** for viral keyword velocity in each niche
5. **Run CMO agent** (Claude API call with `agents/company/CMO.md` system prompt):
   - Input: active niches, trends data, intelligence summary, today's date
   - Output: JSON array of content briefs (one per niche)
6. **Write briefs to Supabase** `content_briefs` table (status = 'pending')
7. **Update niche scores** in `niches` table if CMO adjusted them
8. **Trigger Step 2** for each brief

**Supabase writes:**
| Table | Operation | Fields |
|---|---|---|
| `content_briefs` | INSERT | niche_id, brand_kit_id, topic, format, hook_ideas, source_keywords, source_urls, trend_score |
| `niches` | UPDATE | score_* fields, underperform_days, notes |

---

### Step 2: CCO — Content Acquisition (Clip Track)
**Trigger:** On brief creation where format = 'clip'
**N8N Workflow:** `02-content-acquisition.json`

1. **Run Content Sourcer sub-agent** (Claude API):
   - Input: content brief, source_keywords, source_urls
   - Output: ranked list of 3-5 source URLs with clip windows
2. **Execute yt-dlp** for the top source URL:
   ```bash
   yt-dlp -f 'bestvideo[height<=1080]+bestaudio' --merge-output-format mp4 -o '/data/downloads/%(id)s.%(ext)s' URL
   ```
3. **Write to Supabase** `video_queue` table (status = 'downloaded')
4. **Run Producer sub-agent** (Claude API):
   - Input: video metadata, brief, brand_kit config
   - Output: clip window (start/end seconds), render_config
5. **Write to Supabase** `render_queue` table (status = 'pending')
6. **Trigger Step 4** (Render)

**Supabase writes:**
| Table | Operation |
|---|---|
| `video_queue` | INSERT (status = 'downloaded') |
| `render_queue` | INSERT (status = 'pending') |
| `content_briefs` | UPDATE status → 'sourcing' |

---

### Step 3: CCO — Synthetic Pipeline
**Trigger:** On brief creation where format = 'synthetic'
**N8N Workflow:** `03-synthetic-pipeline.json`

1. **Read brand_kit** from Supabase for this niche
2. **Run Scriptwriter sub-agent** (Claude API):
   - Input: brief, target duration, voice persona from brand_kit, any experiment variant config
   - Output: script JSON (hook, body, cta, full_script, b_roll_prompts)
3. **Write script to Supabase** `scripts` table (status = 'pending')
4. **Call ElevenLabs API** — text-to-speech:
   - Input: full_script text, voice_id from brand_kit
   - Output: MP3 audio file → save to local storage
   - Update `scripts` table: audio_path, status → 'voiced'
5. **Search Pexels API** for each b_roll_prompt:
   - GET `https://api.pexels.com/videos/search?query={prompt}&per_page=3&orientation=portrait`
   - Select best match (highest resolution 9:16 video)
   - Download video files to local storage
   - Update `scripts` table: broll_paths, status → 'broll_ready'
6. **Write to Supabase** `render_queue` table (status = 'pending')
7. **Trigger Step 4** (Render)

**Supabase writes:**
| Table | Operation |
|---|---|
| `scripts` | INSERT, then UPDATE (audio_path, broll_paths, status progression) |
| `render_queue` | INSERT (status = 'pending', source_type = 'synthetic') |
| `content_briefs` | UPDATE status → 'producing' |

---

### Step 4: CCO — Remotion Render
**Trigger:** On render_queue item with status = 'pending'
**N8N Workflow:** `04-video-production.json`

1. **Read render_queue item** + associated script/video_queue data + brand_kit
2. **Build Remotion props** JSON:
   ```json
   {
     "type": "synthetic | clip",
     "audioPath": "/path/to/voiceover.mp3",
     "brollPaths": ["/path/to/clip1.mp4", "/path/to/clip2.mp4"],
     "brandKit": { "colorPrimary": "#1A1A2E", "font": "Arial", ... },
     "captionStyle": { ... },
     "duration": 45,
     "hook": "text overlay for first 3 seconds"
   }
   ```
3. **Execute Remotion render:**
   ```bash
   npx remotion render src/index.tsx ShortVideo --props='...' --output=/data/renders/{id}.mp4 --width=1080 --height=1920
   ```
4. **Update render_queue** → status = 'done', output_path, duration, rendered_at
5. **Run Metadata Generator sub-agent** (Claude API):
   - Input: script/brief, brand_kit, niche
   - Output: platform-specific titles, descriptions, hashtags for all 4 platforms
6. **Write to Supabase** `publish_queue` table with all metadata
7. **Send render_complete + platform_metadata to COO** (triggers Step 5)

**Supabase writes:**
| Table | Operation |
|---|---|
| `render_queue` | UPDATE (status → 'done', output_path, rendered_at) |
| `publish_queue` | INSERT (all platform metadata, scheduled_at) |
| `content_briefs` | UPDATE status → 'done' |

---

### Step 5: COO — Publishing
**Trigger:** Posting windows (scheduled) + on new publish_queue items
**N8N Workflow:** `05-publishing-scheduler.json`

1. **Read publish_queue** items where scheduled_at ≤ NOW() and status = 'pending'
2. **For each item, for each platform:**
   a. Check account status in `accounts` table (must be 'active')
   b. Verify no post to same account in last 4 hours
   c. Verify warm-up limits not exceeded for new accounts
3. **Call Publer API** to create and schedule post:
   ```
   POST https://publer.io/api/v1/posts
   {
     "profile_ids": ["tiktok_profile_id"],
     "text": "caption",
     "media_url": "video_file_url",
     "scheduled_at": "2026-03-08T19:00:00Z"
   }
   ```
4. **Write to Supabase** `published_posts` table
5. **Update publish_queue** platform status → 'posted'
6. **Send published_post_log to CFO**

**Supabase writes:**
| Table | Operation |
|---|---|
| `published_posts` | INSERT (per platform per post) |
| `publish_queue` | UPDATE (per-platform status → 'posted') |

---

### Step 6: CFO — Analytics Harvest
**Trigger:** Cron at 11:00 PM daily
**N8N Workflow:** `06-analytics-harvester.json`

1. **Read all published_posts** from last 30 days
2. **For each platform, collect metrics via API:**
   - TikTok: views, likes, comments, shares (via Apify scraper or business API)
   - YouTube: views, likes, comments, watch time (via YouTube Data API)
   - Instagram: views, likes, comments, shares (via Meta Graph API or Apify)
   - Facebook: views, likes, comments, shares (via Meta Graph API)
3. **Write to Supabase** `analytics` table (time-series append)
4. **Run CFO agent** (Claude API with `agents/company/CFO.md`):
   - Input: 7-day analytics data, niche list, experiment data
   - Output: performance dashboard, winner/loser flags, niche health assessments
5. **Flag winners/losers** → update `published_posts` (is_winner, is_loser)
6. **Update niche health** → update `niches` table (underperform_days)
7. **Generate intelligence summary** → insert into `intelligence_summaries`
8. **Send reports:**
   - performance_dashboard → CEO
   - niche_performance_data → CMO
   - content_performance → CCO
   - platform_performance → COO
   - experiment_metrics → CXO

**Supabase writes:**
| Table | Operation |
|---|---|
| `analytics` | INSERT (new data points) |
| `published_posts` | UPDATE (is_winner, is_loser flags) |
| `niches` | UPDATE (underperform_days, health status) |
| `intelligence_summaries` | INSERT |

---

### Step 7 (Weekly): CXO — Experiment Review
**Trigger:** Cron at 10:00 AM Sunday
**N8N Workflow:** `07-experiment-runner.json`

1. **Read running experiments** from `experiments` table
2. **Read experiment_metrics** from CFO (analytics data for experiment variants)
3. **Run CXO agent** (Claude API):
   - Evaluate running experiments: declare winners if significant
   - Design new experiments for any niche with < 2 active experiments
4. **Write experiment results** → update `experiments` table
5. **If winners found:**
   - Send winning_formats → CMO
   - Send brand_kit_updates → CCO (via Supabase `brand_kits` update)
6. **Submit new experiment proposals** → experiment_brief to CEO

---

### Step 8 (Weekly): CEO — Board Meeting
**Trigger:** Cron at 12:00 PM Sunday
**N8N Workflow:** (part of orchestrator, manual or scheduled)

1. **Collect executive reports:**
   - CMO: niche health, briefs produced, swap recommendations
   - CCO: videos produced, quality scores, pipeline bottlenecks
   - COO: posts published, scheduling accuracy, account health
   - CFO: views/revenue/engagement summary, winner/loser patterns
   - CXO: experiments running, completed, proposed
2. **Run CEO agent** (Claude API with `agents/company/CEO.md`):
   - Input: all 5 executive reports + last week's memo + escalation log
   - Output: strategic memo with updated priorities
3. **Write board meeting record** → `board_meetings` table
4. **Distribute strategic memo** → all executives
5. **Process any pending escalations** → update `escalations` table

---

## Error Handling

| Error Type | Detected By | Action |
|---|---|---|
| Apify scraper fails | CMO workflow | Retry 2x, then use cached trends + flag |
| yt-dlp download fails | CCO workflow | Try next source URL, skip if all fail |
| ElevenLabs API error | CCO workflow | Retry 2x, then skip to next brief |
| Remotion render fails | CCO workflow | Retry 1x, then fall back to Shotstack API |
| Pexels returns no results | CCO workflow | Broaden query, try Pixabay as fallback |
| Publer posting fails | COO workflow | Retry 3x over 1 hour, then escalate to CEO |
| Analytics API returns partial data | CFO workflow | Log gaps, proceed with available data |
| Any pipeline stall > 12h | COO monitors | Escalate to CEO immediately |

---

## Data Flow Summary

```
CMO                CCO                     COO               CFO          CXO
 │                  │                       │                  │            │
 │ content_briefs   │                       │                  │            │
 ├─────────────────→│                       │                  │            │
 │                  │ scripts (synthetic)    │                  │            │
 │                  │ video_queue (clip)     │                  │            │
 │                  │ render_queue           │                  │            │
 │                  │                       │                  │            │
 │                  │ publish_queue          │                  │            │
 │                  ├──────────────────────→│                  │            │
 │                  │                       │ published_posts   │            │
 │                  │                       ├─────────────────→│            │
 │                  │                       │                  │ analytics   │
 │ intelligence     │ content_performance   │ platform_perf    │            │
 │←────────────────│←─────────────────────│←─────────────────│            │
 │                  │                       │                  │ exp metrics │
 │                  │                       │                  ├───────────→│
 │ winning_formats  │ experiment_config     │                  │            │
 │←────────────────│←────────────────────────────────────────────────────│
 │                  │ brand_kit_updates     │                  │            │
 │                  │←────────────────────────────────────────────────────│
```
