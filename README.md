# shigoto_demo

Demo Nova app showcasing [Shigoto](https://github.com/Taure/shigoto) background jobs with the [shigoto_board](https://github.com/Taure/shigoto_board) live dashboard.

## Quick start

```bash
# Start PostgreSQL
docker compose up -d

# Start the app
rebar3 shell --sname demo

# Open the dashboard
open http://localhost:8080/shigoto

# Start the traffic simulator
python3 scripts/simulate.py
```

## What it demonstrates

- **4 queues**: default, emails, reports, webhooks
- **5 workers**: email (fast), report (slow + progress), webhook (20% failure), cleanup (cron), batch callback
- **Live dashboard**: Real-time job counts, queue stats, retry/cancel actions
- **Circuit breaker**: Webhook bursts trip the breaker, visible in dashboard
- **Batches**: Email batch creates 5 jobs with completion callback
- **Cron**: Cleanup runs every 5 minutes

## API

| Method | Path | Description |
|--------|------|-------------|
| POST | /api/email | Enqueue email job |
| POST | /api/report | Enqueue report job |
| POST | /api/webhook | Enqueue webhook job |
| POST | /api/batch | Create batch of 5 email jobs |
| GET | /api/stats | Job counts |

## Dashboard

Browse to `http://localhost:8080/shigoto` for the live dashboard with:
- Overview: job counts, queue stats, worker stats
- Queues: pause/resume
- Jobs: recent failures, retry/cancel
- Batches: progress bars
- Cron: scheduled entries

## Local development

Uses `_checkouts/` symlinks for local dependencies:
- arizona_core, arizona_nova, shigoto, shigoto_board

Changes to any of these are picked up immediately on recompile.
