# CLIPFORGE AI — PHASE 0 SETUP GUIDE

Complete this guide before your first Claude Code session.
Everything runs on your local Windows 11 PC with Docker Desktop.

---

## Step 1 — Install Docker Desktop for Windows

1. Download Docker Desktop from docker.com/products/docker-desktop
2. Run the installer — enable WSL 2 backend when prompted
3. Restart your PC after installation
4. Open Docker Desktop and confirm it starts without errors

Verify in PowerShell or terminal:
```bash
docker --version
docker compose version
```

---

## Step 2 — Run N8N via Docker Compose on Windows

Create the N8N directory:
```bash
mkdir -p ~/clipforge-n8n && cd ~/clipforge-n8n
```

Create `docker-compose.yml`:
```yaml
version: "3"
services:
  n8n:
    image: n8nio/n8n
    restart: always
    ports:
      - "5678:5678"
    environment:
      - N8N_HOST=0.0.0.0
      - N8N_PORT=5678
      - N8N_PROTOCOL=http
      - NODE_ENV=production
      - WEBHOOK_URL=https://YOUR_TUNNEL_DOMAIN/
      - GENERIC_TIMEZONE=America/New_York
    volumes:
      - n8n_data:/home/node/.n8n
      - C:/clipforge/videos:/videos  # shared video storage
volumes:
  n8n_data:
```

Start N8N:
```bash
docker compose up -d
```

Access N8N at: `http://localhost:5678`

---

## Step 3 — Install Cloudflare Tunnel to Expose N8N Publicly

Cloudflare Tunnel provides a secure public URL for N8N without port forwarding.

1. Sign up at cloudflare.com if you don't have an account
2. Add a domain or use a free Cloudflare-managed subdomain
3. Install `cloudflared` on Windows:
   - Download from https://developers.cloudflare.com/cloudflare-one/connections/connect-networks/downloads/
   - Or install via winget: `winget install Cloudflare.cloudflared`
4. Authenticate:
   ```bash
   cloudflared tunnel login
   ```
5. Create a tunnel:
   ```bash
   cloudflared tunnel create clipforge-n8n
   ```
6. Configure the tunnel — create `~/.cloudflared/config.yml`:
   ```yaml
   tunnel: clipforge-n8n
   credentials-file: C:\Users\YOUR_USER\.cloudflared\TUNNEL_ID.json

   ingress:
     - hostname: n8n.yourdomain.com
       service: http://localhost:5678
     - service: http_status:404
   ```
7. Route DNS:
   ```bash
   cloudflared tunnel route dns clipforge-n8n n8n.yourdomain.com
   ```
8. Run the tunnel:
   ```bash
   cloudflared tunnel run clipforge-n8n
   ```
9. (Optional) Install as a Windows service so it starts on boot:
   ```bash
   cloudflared service install
   ```

After setup, update `WEBHOOK_URL` in your `docker-compose.yml` to your tunnel URL
(e.g., `https://n8n.yourdomain.com/`), then restart N8N:
```bash
docker compose down && docker compose up -d
```

Verify N8N is accessible at `https://n8n.yourdomain.com`

---

## Step 4 — Install yt-dlp + FFmpeg on Windows

```bash
# yt-dlp (via winget or pip)
winget install yt-dlp
# or: pip install yt-dlp

# FFmpeg (via winget or download from ffmpeg.org)
winget install Gyan.FFmpeg

# Test
yt-dlp --version
ffmpeg -version
```

Make sure both are on your system PATH.

---

## Step 5 — Create Supabase Project

1. Go to supabase.com → New Project
2. Name: `clipforge-ai`
3. Database password: save this securely
4. Region: closest to you

After creation, run the schema:
1. Go to SQL Editor in Supabase dashboard
2. Paste contents of `supabase/schema.sql`
3. Click Run
4. Verify all tables appear in Table Editor

Save these credentials to your `.env`:
- `SUPABASE_URL` — from Project Settings → API
- `SUPABASE_ANON_KEY` — from Project Settings → API
- `SUPABASE_SERVICE_ROLE_KEY` — from Project Settings → API (keep secret)

---

## Step 6 — Initialize GitHub Repo

On your local machine:
```bash
# Create repo on github.com first, then:
git clone https://github.com/LoganLundgren/clipforge-ai.git
cd clipforge-ai

# Copy all files from this dev package into the repo
# Then:
git add .
git commit -m "Phase 0: Foundation files — CLAUDE.md, PHASES.md, schema, agent prompts"
git push origin main
```

---

## Step 7 — Connect Supabase MCP to N8N

In N8N:
1. Settings → Credentials → Add Credential
2. Search "Supabase"
3. Enter your `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY`
4. Test connection — should show green

---

## Step 8 — Verify Phase 0 Complete

Check each item:
- [ ] Docker Desktop running on Windows
- [ ] N8N accessible at `http://localhost:5678`
- [ ] Cloudflare Tunnel active — N8N accessible via public URL
- [ ] yt-dlp works: `yt-dlp --version`
- [ ] Supabase project created, schema applied (12 tables visible)
- [ ] GitHub repo initialized with all Phase 0 files
- [ ] `.env` file created locally with Supabase credentials

When all checked: update `PHASES.md` Phase 0 checkboxes and start your first Claude Code session.

---

## First Claude Code Session Command

Open Claude Code in your project root and say:

```
Read CLAUDE.md and PHASES.md. We are starting Phase 1.
Complete tasks 1.1 (Research Agent) and 1.2 (Content Sourcer).
Use the Supabase MCP to verify the schema is applied before writing any code.
Commit completed work to GitHub using branch phase-1/research-agent.
Update PHASES.md checkboxes as tasks complete.
```

---

## API Keys to Obtain (in order of Phase priority)

| Phase | Key | Where to get |
|---|---|---|
| Phase 1 | Apify API Token | apify.com → Settings → Integrations |
| Phase 1 | vidIQ API Key | developer.vidiq.com |
| Phase 2 | ElevenLabs API Key | elevenlabs.io → Profile → API |
| Phase 2 | Pexels API Key | pexels.com/api |
| Phase 3 | Publer API Key | publer.io → Settings → API |
| Phase 3 | YouTube Data API | console.cloud.google.com |
| Phase 4 | OpenAI API Key (Whisper) | platform.openai.com |
| Phase 5 | Kling AI API Key | klingai.com |

Get Phase 1 keys before your first Claude Code session.
