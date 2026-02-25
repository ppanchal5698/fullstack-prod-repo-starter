# 🚀 Quick Start Guide

Get your Docker fullstack application running in 3 minutes!

## Prerequisites

- Docker (v20.10+)
- Docker Compose (v2.0+)

## 1. Setup Environment (30 seconds)

```bash
# Copy environment template
cp .env.example .env

# Edit with your settings (optional for local development)
nano .env
```

For local development, the defaults in `.env.example` work fine!

## 2. Start Services (2 minutes)

```bash
# Build and start all services
docker-compose up --build

# Or run in background
docker-compose up -d --build
```

## 3. Access Your Application

- **Frontend**: http://localhost:3000
- **Backend API**: http://localhost:8000
- **API Docs**: http://localhost:8000/docs
- **Database**: localhost:5432
- **Redis**: localhost:6379

## Verify Everything Works

```bash
# Check all services are healthy
docker-compose ps

# Test backend health
curl http://localhost:8000/health

# View logs
docker-compose logs -f
```

## Common Commands

```bash
# Stop services
docker-compose down

# Restart a service
docker-compose restart backend

# View logs for specific service
docker-compose logs -f frontend

# Execute commands in container
docker-compose exec backend bash
docker-compose exec frontend sh

# Clean restart (removes volumes)
docker-compose down -v
docker-compose up --build
```

## Production Deployment

```bash
# Edit .env with production values
nano .env

# Build and start production
docker-compose -f docker-compose.yml -f docker-compose.prod.yml up -d --build
```

## Troubleshooting

### Port Already in Use
```bash
# Kill processes on ports
lsof -ti:3000 | xargs kill -9
lsof -ti:8000 | xargs kill -9
```

### Database Won't Connect
```bash
# Check database health
docker-compose ps db
docker-compose logs db

# Restart database
docker-compose restart db
```

### Clean Rebuild
```bash
docker-compose down -v
docker-compose build --no-cache
docker-compose up
```

## Next Steps

1. ✅ Application is running
2. Add your frontend pages in `frontend/src/`
3. Add your API routes in `backend/app/`
4. Configure database models
5. Deploy to production

## Need Help?

- 📖 Full documentation: `README.md`
- 🔧 Fixes applied: `FIXES_SUMMARY.md`
- ✅ Verify setup: `bash infra/scripts/verify-setup.sh`

---

**That's it! You're ready to build! 🎉**
