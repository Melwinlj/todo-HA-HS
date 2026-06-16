# Tasky — HA/Scalable Deployment on AWS ECS

Same app, same design. Production-ready infrastructure.

## Architecture

```
Internet
   │
   ▼
[ ALB ] ── /todos* ──► [ ECS Backend (Fargate, 2-6 tasks, 2 AZs) ]
   │                              │
   └── /* ──────────► [ ECS Frontend (Fargate, 2-6 tasks, 2 AZs) ]
                                  │
                       [ RDS PostgreSQL Multi-AZ ]
```

- **ALB** routes `/todos*` to the Flask backend, everything else to the React/Nginx frontend
- **ECS Fargate** runs tasks in 2 private subnets across 2 AZs — no single point of failure
- **Auto Scaling** scales both services on CPU (target 60%) and ALB request count
- **RDS Multi-AZ** provides automatic failover; `pool_pre_ping=True` handles reconnects
- **Deployment circuit breaker** auto-rolls back broken deploys

## Deploy

```bash
# 1. Set your DB password
export TF_VAR_db_password="your-strong-password"

# 2. Deploy everything (builds images, pushes to ECR, applies Terraform)
./deploy.sh <aws-account-id> us-east-1 $TF_VAR_db_password
```

## What was NOT changed

- All React components (Header, TodoForm, FilterBar, TodoList, TodoItem)
- All CSS files
- App.jsx logic
- Flask routes and SQLAlchemy models
- todos.json seed data

## What changed

| File | Change |
|------|--------|
| `backend/app.py` | Added `pool_pre_ping`, `pool_recycle`, `/health` checks DB |
| `backend/Dockerfile` | Gunicorn with 4 workers + proper logging |
| `frontend/Dockerfile` | Multi-stage build → Nginx (replaces Vite dev server) |
| `frontend/nginx.conf` | Serves SPA, proxies `/todos` to backend via ALB |
| `terraform/` | Full AWS ECS + ALB + RDS + Auto Scaling infrastructure |
| `deploy.sh` | One-command build + push + deploy |
