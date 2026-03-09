# ClipForge Media — Communications Protocol

> Defines how executives communicate, what format messages use,
> what gets stored in Supabase vs. passed directly, and how
> escalation to the CEO works.

---

## 1. Message Format Standard

All inter-executive communication uses a standardized JSON envelope:

```json
{
  "message_id": "uuid-v4",
  "timestamp": "ISO-8601",
  "from": "ceo | cmo | cco | coo | cfo | cxo",
  "to": "ceo | cmo | cco | coo | cfo | cxo",
  "message_type": "string (see Message Types below)",
  "priority": "routine | urgent | escalation",
  "requires_response": true | false,
  "payload": { },
  "context": {
    "niche_id": "uuid | null",
    "brief_id": "uuid | null",
    "video_id": "uuid | null",
    "experiment_id": "uuid | null"
  }
}
```

### Field Definitions

| Field | Required | Description |
|---|---|---|
| `message_id` | Yes | Unique identifier for this message |
| `timestamp` | Yes | When the message was created |
| `from` | Yes | Sending executive's agent_id |
| `to` | Yes | Receiving executive's agent_id |
| `message_type` | Yes | Categorizes the message (see below) |
| `priority` | Yes | `routine` = normal flow, `urgent` = needs attention within 1 hour, `escalation` = CEO decision needed |
| `requires_response` | Yes | Whether the sender expects a reply |
| `payload` | Yes | The actual message content (structure varies by message_type) |
| `context` | No | Links this message to specific entities for traceability |

---

## 2. Message Types Registry

### CEO Messages
| Type | Direction | Description |
|---|---|---|
| `weekly_strategic_memo` | CEO → All | Weekly direction from board meeting |
| `niche_directive` | CEO → CMO | Approve/reject niche swaps, adjust research focus |
| `creative_directive` | CEO → CCO | Format priorities, style adjustments |
| `ops_directive` | CEO → COO | Posting cadence changes, platform shifts |
| `experiment_approval` | CEO → CXO | Approve/reject experiment proposals |
| `escalation_response` | CEO → Any | Decision on an escalated issue |

### CMO Messages
| Type | Direction | Description |
|---|---|---|
| `niche_health_report` | CMO → CEO | Daily niche scores and swap recommendations |
| `content_brief` | CMO → CCO | New content brief for production |
| `source_request` | CMO → Content Sourcer | Request to find source URLs |

### CCO Messages
| Type | Direction | Description |
|---|---|---|
| `production_status` | CCO → CEO | Daily production summary |
| `render_complete` | CCO → COO | Finished video ready for publishing |
| `platform_metadata` | CCO → COO | Platform-specific metadata for a video |
| `variant_production_status` | CCO → CXO | Status of experiment variant production |

### COO Messages
| Type | Direction | Description |
|---|---|---|
| `publishing_report` | COO → CEO | Daily publishing summary |
| `published_post_log` | COO → CFO | Log of posts published with URLs |

### CFO Messages
| Type | Direction | Description |
|---|---|---|
| `performance_dashboard` | CFO → CEO | Daily/weekly performance overview |
| `niche_performance_data` | CFO → CMO | Per-niche analytics for research tuning |
| `content_performance` | CFO → CCO | Format and hook performance data |
| `platform_performance` | CFO → COO | Platform-level analytics |
| `experiment_metrics` | CFO → CXO | A/B test variant performance data |

### CXO Messages
| Type | Direction | Description |
|---|---|---|
| `experiment_brief` | CXO → CEO | Weekly experiment status and proposals |
| `winning_formats` | CXO → CMO | Experiment results to influence briefs |
| `experiment_config` | CXO → CCO | New experiment parameters for production |
| `brand_kit_updates` | CXO → CCO | Recommended brand kit changes from wins |

---

## 3. Storage Rules: Supabase vs. Direct Pass

### Stored in Supabase (persistent, queryable)

These messages create or update records in Supabase tables because they represent durable state:

| Message Type | Supabase Table | Reason |
|---|---|---|
| `content_brief` | `content_briefs` | Briefs are the starting point for the entire pipeline; must be tracked |
| `render_complete` | `render_queue` (status update) | Production status is pipeline state |
| `published_post_log` | `published_posts` | Permanent record of all published content |
| `performance_dashboard` | `analytics` | Time-series performance data |
| `experiment_config` | `experiments` | Experiment definitions must persist across runs |
| `experiment_metrics` | `experiments` (results update) | Results must be stored for historical analysis |
| `weekly_strategic_memo` | `board_meetings` | Board decisions are the company's institutional memory |
| `niche_health_report` | `niches` (score updates) | Niche scores must persist for trend analysis |
| `brand_kit_updates` | `brand_kits` (updates) | Brand identity changes are persistent |

### Passed Directly (ephemeral, in-workflow)

These messages are passed through N8N workflow connections and do not need Supabase storage:

| Message Type | Reason |
|---|---|
| `niche_directive` | One-time instruction, effect is captured in subsequent actions |
| `creative_directive` | One-time instruction, effect is captured in production output |
| `ops_directive` | One-time instruction, effect is captured in publishing behavior |
| `experiment_approval` | One-time decision, captured in experiment record |
| `escalation_response` | One-time decision, context is in the escalation record |
| `source_request` | Transient request within the content acquisition workflow |
| `production_status` | Daily summary, superseded by next day's report |
| `publishing_report` | Daily summary, superseded by next day's report |
| `platform_performance` | Derivative of analytics data already stored |
| `content_performance` | Derivative of analytics data already stored |
| `winning_formats` | Derivative of experiment data already stored |
| `variant_production_status` | Transient status within production workflow |

---

## 4. CEO Escalation Protocol

### When to Escalate

An executive MUST escalate to the CEO when:

| Condition | Escalating Executive | Example |
|---|---|---|
| Decision exceeds authority (per role profile) | Any | CMO wants to swap a niche without CFO data consensus |
| Cross-department conflict | Any | CMO brief rejected by CCO as unproducible |
| Pipeline stall > 12 hours | COO | Render queue stuck, Publer API down |
| Account health issue | COO | Shadow ban detected on any account |
| Budget threshold exceeded | Any | Unexpected API costs from Kling AI usage |
| Quality gate failure rate > 10% | CCO | Multiple videos failing quality checks |
| Niche health score < 30 | CMO/CFO | Critical underperformance requiring immediate action |
| Experiment requires brand identity change | CXO | Winning variant changes logo placement or color palette |
| Legal/copyright risk detected | Any | Copyrighted content in pipeline |

### Escalation Message Format

```json
{
  "message_id": "uuid",
  "timestamp": "ISO-8601",
  "from": "agent_id",
  "to": "ceo-orchestrator",
  "message_type": "escalation",
  "priority": "escalation",
  "requires_response": true,
  "payload": {
    "escalation_type": "authority_exceeded | conflict | pipeline_stall | account_health | budget | quality | niche_critical | brand_change | legal",
    "description": "Clear description of the issue",
    "options": [
      {
        "option": "A",
        "description": "string",
        "risk": "low | medium | high",
        "impact": "string"
      },
      {
        "option": "B",
        "description": "string",
        "risk": "low | medium | high",
        "impact": "string"
      }
    ],
    "recommendation": "A | B",
    "urgency": "immediate | within_24h | next_board_meeting",
    "data": { }
  },
  "context": {
    "niche_id": "uuid | null",
    "brief_id": "uuid | null",
    "video_id": "uuid | null",
    "experiment_id": "uuid | null"
  }
}
```

### CEO Response Time SLA

| Urgency | Expected Response |
|---|---|
| `immediate` | Within the current processing cycle (minutes) |
| `within_24h` | Before the next daily check-in |
| `next_board_meeting` | Addressed in the weekly strategic memo |

### Escalation Storage

All escalations are stored in Supabase for audit:

```sql
CREATE TABLE escalations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  message_id UUID NOT NULL,
  from_agent TEXT NOT NULL,
  escalation_type TEXT NOT NULL,
  urgency TEXT NOT NULL,
  description TEXT NOT NULL,
  options JSONB,
  recommendation TEXT,
  ceo_decision TEXT,
  ceo_response_at TIMESTAMPTZ,
  resolved BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
```

---

## 5. Communication Flow Diagram

```
Daily Flow:

  CMO ──content_brief──→ CCO ──render_complete──→ COO ──published_post_log──→ CFO
   │                      │                        │                           │
   │                      │                        │                           │
   └──niche_health_report─┤    production_status───┤    publishing_report──────┤
                          │                        │                           │
                          └────────────────────────┴───────────────────────────┘
                                           │
                                    performance_dashboard
                                           │
                                           ▼
                                         CEO
                                           │
                          ┌────────────────┼────────────────┐
                          ▼                ▼                ▼
                    Directives      Approvals        Escalation
                    (as needed)     (as needed)      Responses

Weekly Flow:

  CMO ─┐
  CCO ─┤
  COO ─┼──executive_reports──→ CEO ──strategic_memo──→ All Executives
  CFO ─┤
  CXO ─┘

Experiment Flow:

  CXO ──experiment_config──→ CCO (produces variants)
  COO publishes both variants
  CFO ──experiment_metrics──→ CXO (evaluates)
  CXO ──winning_formats──→ CMO + CCO (adopt changes)
```

---

## 6. N8N Implementation Notes

Each message type maps to an N8N workflow node or webhook:

- **Direct passes** are handled as data flowing between nodes within a single workflow
- **Stored messages** trigger a Supabase insert/update node before continuing
- **Escalations** trigger a dedicated escalation sub-workflow that pauses execution until the CEO agent processes the decision
- **Board meeting** is a scheduled workflow that collects reports, runs the CEO agent, and distributes the memo

All message envelopes should be logged at DEBUG level in N8N for troubleshooting, even if not stored in Supabase.
