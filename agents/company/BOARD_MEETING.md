# ClipForge Media — Weekly Board Meeting Template

**Cadence:** Every Sunday at 9:00 AM
**Chair:** CEO (The Director)
**Duration:** One full processing cycle
**Output:** Strategic Memo issued to all executives

---

## Meeting Agenda

### 1. Roll Call & Pipeline Health Check (CEO)

CEO opens the meeting by querying Supabase for pipeline status:

```sql
-- Pipeline health snapshot
SELECT
  'briefs' as stage, COUNT(*) as count FROM content_briefs WHERE created_at > NOW() - INTERVAL '7 days'
UNION ALL
SELECT 'in_production', COUNT(*) FROM render_queue WHERE status = 'processing'
UNION ALL
SELECT 'awaiting_publish', COUNT(*) FROM publish_queue WHERE status = 'pending'
UNION ALL
SELECT 'published', COUNT(*) FROM published_posts WHERE published_at > NOW() - INTERVAL '7 days'
UNION ALL
SELECT 'stalled_items', COUNT(*) FROM render_queue WHERE status = 'processing' AND updated_at < NOW() - INTERVAL '24 hours';
```

---

### 2. Executive Reports (One Page Each)

Each executive delivers a structured report. The CEO processes all 5 reports before issuing the strategic memo.

---

#### 2A. CMO Report — Research & Trends

```json
{
  "report_type": "cmo_weekly",
  "week_ending": "YYYY-MM-DD",
  "niche_health": [
    {
      "niche_id": "uuid",
      "niche_name": "string",
      "health_score": 0-100,
      "trend_velocity": "rising | stable | declining",
      "briefs_generated": 0,
      "swap_recommendation": null | "string (replacement niche)"
    }
  ],
  "top_trending_topics": ["topic1", "topic2", "topic3"],
  "brief_conversion_rate": 0.0,
  "concerns": ["string"],
  "requests_for_ceo": ["string"]
}
```

---

#### 2B. CCO Report — Content Production

```json
{
  "report_type": "cco_weekly",
  "week_ending": "YYYY-MM-DD",
  "videos_produced": {
    "clip_track": 0,
    "synthetic_track": 0,
    "total": 0
  },
  "avg_production_time_hours": 0.0,
  "quality_rejections": 0,
  "render_failures": 0,
  "pipeline_backlog": 0,
  "brand_compliance_rate": 0.0,
  "top_performing_format": "clip | synthetic",
  "concerns": ["string"],
  "requests_for_ceo": ["string"]
}
```

---

#### 2C. COO Report — Operations & Publishing

```json
{
  "report_type": "coo_weekly",
  "week_ending": "YYYY-MM-DD",
  "posts_published": {
    "tiktok": 0,
    "youtube": 0,
    "instagram": 0,
    "facebook": 0,
    "total": 0
  },
  "publish_success_rate": 0.0,
  "scheduling_accuracy": 0.0,
  "account_health": [
    {
      "account_id": "uuid",
      "platform": "string",
      "niche": "string",
      "status": "healthy | warning | restricted",
      "posts_this_week": 0
    }
  ],
  "stalled_items": 0,
  "concerns": ["string"],
  "requests_for_ceo": ["string"]
}
```

---

#### 2D. CFO Report — Analytics & Revenue

```json
{
  "report_type": "cfo_weekly",
  "week_ending": "YYYY-MM-DD",
  "total_views_7d": 0,
  "total_views_change_pct": 0.0,
  "avg_engagement_rate": 0.0,
  "winners_flagged": 0,
  "losers_flagged": 0,
  "niche_performance": [
    {
      "niche_id": "uuid",
      "niche_name": "string",
      "views_7d": 0,
      "views_change_pct": 0.0,
      "top_post_views": 0,
      "engagement_rate": 0.0
    }
  ],
  "monetization_progress": [
    {
      "platform": "string",
      "threshold": "string",
      "current_progress": "string",
      "estimated_days_to_qualify": 0
    }
  ],
  "estimated_monthly_revenue": 0.0,
  "concerns": ["string"],
  "requests_for_ceo": ["string"]
}
```

---

#### 2E. CXO Report — Experiments & Growth

```json
{
  "report_type": "cxo_weekly",
  "week_ending": "YYYY-MM-DD",
  "active_experiments": [
    {
      "experiment_id": "uuid",
      "type": "hook_style | caption_style | length | music | cta_style",
      "niche_id": "uuid",
      "days_running": 0,
      "samples_collected": { "variant_a": 0, "variant_b": 0 },
      "preliminary_leader": "a | b | tie",
      "significance_reached": false
    }
  ],
  "completed_experiments": [
    {
      "experiment_id": "uuid",
      "type": "string",
      "winner": "variant_a | variant_b | no_winner",
      "lift_pct": 0.0,
      "adopted": true
    }
  ],
  "new_proposals": [
    {
      "type": "string",
      "niche_id": "uuid",
      "hypothesis": "string",
      "requires_ceo_approval": false
    }
  ],
  "concerns": ["string"],
  "requests_for_ceo": ["string"]
}
```

---

### 3. CEO Strategic Memo

After processing all reports, the CEO issues a strategic memo to all executives:

```json
{
  "memo_type": "ceo_weekly_strategic",
  "week_starting": "YYYY-MM-DD",
  "overall_assessment": "on_track | needs_attention | critical",
  "weekly_priorities": [
    {
      "priority": 1,
      "description": "string",
      "owner": "CMO | CCO | COO | CFO | CXO",
      "deadline": "YYYY-MM-DD"
    }
  ],
  "niche_decisions": [
    {
      "niche_id": "uuid",
      "action": "continue | adjust | swap | pause",
      "details": "string"
    }
  ],
  "resource_adjustments": [
    {
      "area": "string",
      "change": "string",
      "reason": "string"
    }
  ],
  "experiment_approvals": [
    {
      "experiment_id": "uuid",
      "approved": true,
      "notes": "string"
    }
  ],
  "creative_directives": ["string"],
  "ops_directives": ["string"],
  "kpi_adjustments": ["string"],
  "ceo_notes": "string"
}
```

---

### 4. Memo Distribution

The CEO's strategic memo is:
1. Written to `board_meetings` table in Supabase (full record)
2. Distributed as individual directives to each executive via their input channels
3. Summarized in PHASES.md under current phase notes

---

## Board Meeting Supabase Table

```sql
CREATE TABLE board_meetings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  week_ending DATE NOT NULL,
  cmo_report JSONB NOT NULL,
  cco_report JSONB NOT NULL,
  coo_report JSONB NOT NULL,
  cfo_report JSONB NOT NULL,
  cxo_report JSONB NOT NULL,
  ceo_memo JSONB NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
```

---

## Meeting Rules

1. All reports must be submitted before the CEO processes the meeting
2. The CEO never issues a memo without reading all 5 reports
3. Conflicting recommendations between executives are resolved in the memo
4. Every niche swap recommendation must appear in the memo with a decision
5. Experiment proposals are approved or rejected — never left pending
6. The memo is the authoritative direction for the coming week
