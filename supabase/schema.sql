-- ============================================================
-- CLIPFORGE AI — SUPABASE SCHEMA
-- Source of truth for all database tables
-- Run this in Supabase SQL editor or via MCP to initialize
-- ============================================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ────────────────────────────────────────────────────────────
-- BRAND KITS (per-niche brand identity)
-- ────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS brand_kits (
  id            UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  niche_name    TEXT NOT NULL,
  niche_slug    TEXT NOT NULL UNIQUE,        -- e.g. 'finance-clips', 'motivational'
  color_primary TEXT NOT NULL,              -- hex e.g. '#1A1A2E'
  color_accent  TEXT NOT NULL,
  font_name     TEXT NOT NULL DEFAULT 'Arial',
  voice_persona TEXT,                       -- ElevenLabs voice name
  watermark_url TEXT,                       -- path to watermark image
  caption_style JSONB,                      -- caption config (color, size, position)
  music_style   TEXT,                       -- 'upbeat', 'calm', 'dramatic'
  active        BOOLEAN NOT NULL DEFAULT TRUE,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ────────────────────────────────────────────────────────────
-- NICHES (active niche tracks with scoring)
-- ────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS niches (
  id                   UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  brand_kit_id         UUID REFERENCES brand_kits(id),
  name                 TEXT NOT NULL,
  status               TEXT NOT NULL DEFAULT 'active', -- 'active', 'paused', 'swapped'
  score_monetization   NUMERIC(4,2),   -- 0-10 score
  score_availability   NUMERIC(4,2),
  score_competition    NUMERIC(4,2),
  score_trend_velocity NUMERIC(4,2),
  score_evergreen      NUMERIC(4,2),
  score_total          NUMERIC(4,2),   -- weighted composite
  underperform_days    INTEGER DEFAULT 0,  -- consecutive days below threshold
  notes                TEXT,
  created_at           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at           TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ────────────────────────────────────────────────────────────
-- CONTENT BRIEFS (Research Agent daily output)
-- ────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS content_briefs (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  niche_id        UUID REFERENCES niches(id),
  brand_kit_id    UUID REFERENCES brand_kits(id),
  topic           TEXT NOT NULL,
  format          TEXT NOT NULL,          -- 'clip', 'synthetic', 'reaction'
  hook_ideas      JSONB,                  -- array of hook options
  source_keywords TEXT[],                 -- search terms for sourcing
  source_urls     TEXT[],                 -- suggested source URLs
  trend_score     NUMERIC(4,2),
  brief_date      DATE NOT NULL DEFAULT CURRENT_DATE,
  status          TEXT NOT NULL DEFAULT 'pending', -- 'pending','sourcing','producing','done'
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ────────────────────────────────────────────────────────────
-- VIDEO QUEUE (downloaded source clips awaiting production)
-- ────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS video_queue (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  brief_id        UUID REFERENCES content_briefs(id),
  niche_id        UUID REFERENCES niches(id),
  source_url      TEXT NOT NULL,
  file_path       TEXT,                    -- local VPS path
  source_title    TEXT,
  source_channel  TEXT,
  source_duration INTEGER,                 -- seconds
  source_views    BIGINT,
  downloaded_at   TIMESTAMPTZ,
  status          TEXT NOT NULL DEFAULT 'pending', -- 'pending','downloaded','in_production','done','failed'
  error_message   TEXT,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ────────────────────────────────────────────────────────────
-- SCRIPTS (AI-generated for synthetic track)
-- ────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS scripts (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  brief_id        UUID REFERENCES content_briefs(id),
  niche_id        UUID REFERENCES niches(id),
  brand_kit_id    UUID REFERENCES brand_kits(id),
  hook            TEXT NOT NULL,           -- first 2-3 seconds
  body            TEXT NOT NULL,
  cta             TEXT,                    -- call to action
  full_script     TEXT NOT NULL,
  target_duration INTEGER,                 -- target seconds
  voice_persona   TEXT,                    -- ElevenLabs voice used
  audio_path      TEXT,                    -- VPS path to rendered audio
  broll_paths     TEXT[],                  -- VPS paths to B-roll clips
  status          TEXT NOT NULL DEFAULT 'pending', -- 'pending','voiced','broll_ready','rendering','done'
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ────────────────────────────────────────────────────────────
-- RENDER QUEUE (Remotion jobs)
-- ────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS render_queue (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  source_type     TEXT NOT NULL,           -- 'clip' or 'synthetic'
  video_queue_id  UUID REFERENCES video_queue(id),  -- if clip track
  script_id       UUID REFERENCES scripts(id),       -- if synthetic track
  niche_id        UUID REFERENCES niches(id),
  brand_kit_id    UUID REFERENCES brand_kits(id),
  render_config   JSONB,                   -- Remotion props
  output_path     TEXT,                    -- VPS path to finished MP4
  duration        INTEGER,                 -- seconds
  status          TEXT NOT NULL DEFAULT 'pending', -- 'pending','rendering','done','failed'
  error_message   TEXT,
  rendered_at     TIMESTAMPTZ,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ────────────────────────────────────────────────────────────
-- PUBLISH QUEUE (finished videos with platform metadata)
-- ────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS publish_queue (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  render_id       UUID REFERENCES render_queue(id),
  niche_id        UUID REFERENCES niches(id),
  -- Per-platform metadata
  tiktok_title        TEXT,
  tiktok_description  TEXT,
  tiktok_hashtags     TEXT[],
  youtube_title       TEXT,
  youtube_description TEXT,
  youtube_tags        TEXT[],
  instagram_caption   TEXT,
  instagram_hashtags  TEXT[],
  facebook_caption    TEXT,
  -- Scheduling
  scheduled_at        TIMESTAMPTZ,
  -- Status per platform
  tiktok_status       TEXT DEFAULT 'pending',
  youtube_status      TEXT DEFAULT 'pending',
  instagram_status    TEXT DEFAULT 'pending',
  facebook_status     TEXT DEFAULT 'pending',
  -- Posting
  posted_at           TIMESTAMPTZ,
  created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ────────────────────────────────────────────────────────────
-- ACCOUNTS (social media account registry)
-- ────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS accounts (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  niche_id        UUID REFERENCES niches(id),
  brand_kit_id    UUID REFERENCES brand_kits(id),
  platform        TEXT NOT NULL,           -- 'tiktok','youtube','instagram','facebook'
  handle          TEXT NOT NULL,
  account_email   TEXT,
  publer_id       TEXT,                    -- Publer workspace/profile ID
  status          TEXT NOT NULL DEFAULT 'active', -- 'active','warming','banned','inactive'
  followers       INTEGER DEFAULT 0,
  total_views     BIGINT DEFAULT 0,
  monetized       BOOLEAN DEFAULT FALSE,
  monetized_at    TIMESTAMPTZ,
  notes           TEXT,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ────────────────────────────────────────────────────────────
-- PUBLISHED POSTS (log of all posted content)
-- ────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS published_posts (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  publish_queue_id UUID REFERENCES publish_queue(id),
  account_id      UUID REFERENCES accounts(id),
  niche_id        UUID REFERENCES niches(id),
  platform        TEXT NOT NULL,
  post_url        TEXT,
  platform_post_id TEXT,                   -- platform's own ID for the post
  title           TEXT,
  posted_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  is_winner       BOOLEAN DEFAULT FALSE,   -- flagged by Analytics Agent
  is_loser        BOOLEAN DEFAULT FALSE,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ────────────────────────────────────────────────────────────
-- ANALYTICS (time-series performance per post per platform)
-- ────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS analytics (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  post_id         UUID REFERENCES published_posts(id),
  account_id      UUID REFERENCES accounts(id),
  niche_id        UUID REFERENCES niches(id),
  platform        TEXT NOT NULL,
  collected_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  views           BIGINT DEFAULT 0,
  likes           INTEGER DEFAULT 0,
  comments        INTEGER DEFAULT 0,
  shares          INTEGER DEFAULT 0,
  watch_time_sec  BIGINT DEFAULT 0,        -- total watch time seconds
  followers_gained INTEGER DEFAULT 0,
  ctr             NUMERIC(5,4),            -- click-through rate
  engagement_rate NUMERIC(5,4)             -- (likes+comments+shares)/views
);

-- ────────────────────────────────────────────────────────────
-- EXPERIMENTS (A/B test configs and results)
-- ────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS experiments (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  niche_id        UUID REFERENCES niches(id),
  experiment_type TEXT NOT NULL,           -- 'hook_style','caption_style','length','music'
  variant_a       JSONB NOT NULL,          -- config for variant A
  variant_b       JSONB NOT NULL,          -- config for variant B
  start_date      DATE NOT NULL DEFAULT CURRENT_DATE,
  end_date        DATE,
  winner          TEXT,                    -- 'A', 'B', or NULL if running
  winner_metric   TEXT,                    -- which metric determined winner
  result_notes    TEXT,
  status          TEXT NOT NULL DEFAULT 'running', -- 'running','complete'
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ────────────────────────────────────────────────────────────
-- INTELLIGENCE SUMMARIES (Analytics Agent weekly reports)
-- Consumed by Research Agent in next daily run
-- ────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS intelligence_summaries (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  summary_date    DATE NOT NULL DEFAULT CURRENT_DATE,
  niche_id        UUID REFERENCES niches(id),
  top_formats     JSONB,                   -- formats with best avg views
  top_topics      JSONB,                   -- topics with best avg views
  winner_patterns TEXT,                    -- Claude's analysis of winners
  recommendations TEXT,                   -- what to do differently
  niche_health    TEXT,                    -- 'strong','neutral','declining'
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ────────────────────────────────────────────────────────────
-- INDEXES for performance
-- ────────────────────────────────────────────────────────────
CREATE INDEX IF NOT EXISTS idx_content_briefs_niche ON content_briefs(niche_id);
CREATE INDEX IF NOT EXISTS idx_content_briefs_date ON content_briefs(brief_date);
CREATE INDEX IF NOT EXISTS idx_video_queue_status ON video_queue(status);
CREATE INDEX IF NOT EXISTS idx_render_queue_status ON render_queue(status);
CREATE INDEX IF NOT EXISTS idx_publish_queue_scheduled ON publish_queue(scheduled_at);
CREATE INDEX IF NOT EXISTS idx_published_posts_platform ON published_posts(platform, posted_at);
CREATE INDEX IF NOT EXISTS idx_analytics_post ON analytics(post_id, collected_at);
CREATE INDEX IF NOT EXISTS idx_analytics_niche ON analytics(niche_id, collected_at);

-- ────────────────────────────────────────────────────────────
-- ROW LEVEL SECURITY (enable, then add policies as needed)
-- ────────────────────────────────────────────────────────────
ALTER TABLE brand_kits ENABLE ROW LEVEL SECURITY;
ALTER TABLE niches ENABLE ROW LEVEL SECURITY;
ALTER TABLE content_briefs ENABLE ROW LEVEL SECURITY;
ALTER TABLE video_queue ENABLE ROW LEVEL SECURITY;
ALTER TABLE scripts ENABLE ROW LEVEL SECURITY;
ALTER TABLE render_queue ENABLE ROW LEVEL SECURITY;
ALTER TABLE publish_queue ENABLE ROW LEVEL SECURITY;
ALTER TABLE accounts ENABLE ROW LEVEL SECURITY;
ALTER TABLE published_posts ENABLE ROW LEVEL SECURITY;
ALTER TABLE analytics ENABLE ROW LEVEL SECURITY;
ALTER TABLE experiments ENABLE ROW LEVEL SECURITY;
ALTER TABLE intelligence_summaries ENABLE ROW LEVEL SECURITY;

-- Service role bypass (for N8N and Claude Code access via service_role key)
CREATE POLICY "service_role_all" ON brand_kits FOR ALL USING (auth.role() = 'service_role');
CREATE POLICY "service_role_all" ON niches FOR ALL USING (auth.role() = 'service_role');
CREATE POLICY "service_role_all" ON content_briefs FOR ALL USING (auth.role() = 'service_role');
CREATE POLICY "service_role_all" ON video_queue FOR ALL USING (auth.role() = 'service_role');
CREATE POLICY "service_role_all" ON scripts FOR ALL USING (auth.role() = 'service_role');
CREATE POLICY "service_role_all" ON render_queue FOR ALL USING (auth.role() = 'service_role');
CREATE POLICY "service_role_all" ON publish_queue FOR ALL USING (auth.role() = 'service_role');
CREATE POLICY "service_role_all" ON accounts FOR ALL USING (auth.role() = 'service_role');
CREATE POLICY "service_role_all" ON published_posts FOR ALL USING (auth.role() = 'service_role');
CREATE POLICY "service_role_all" ON analytics FOR ALL USING (auth.role() = 'service_role');
CREATE POLICY "service_role_all" ON experiments FOR ALL USING (auth.role() = 'service_role');
CREATE POLICY "service_role_all" ON intelligence_summaries FOR ALL USING (auth.role() = 'service_role');
