# Docker Fullstack Project - Fixed and Enhanced

A production-ready full-stack Docker application with Next.js frontend and FastAPI backend.

## 🔧 What Was Fixed

### 1. **Backend Improvements**
- ✅ Added multi-stage Docker builds for optimization
- ✅ Implemented proper security with non-root user
- ✅ Added health check endpoint (`/health`)
- ✅ Enhanced requirements.txt with production dependencies
- ✅ Added proper signal handling in CMD
- ✅ Created app/main.py with CORS configuration

### 2. **Frontend Improvements**
- ✅ Added multi-stage builds (development, builder, production)
- ✅ Implemented standalone output for optimal Docker production
- ✅ Added next.config.js for proper configuration
- ✅ Security: non-root user in production
- ✅ Optimized layer caching

### 3. **Docker Compose Enhancements**
- ✅ Added PostgreSQL database service with health checks
- ✅ Added Redis cache service
- ✅ Implemented proper service dependencies
- ✅ Added restart policies
- ✅ Created production override file
- ✅ Added resource limits for production

### 4. **Added Missing Files**
- ✅ `.env.example` - Environment variable template
- ✅ `.dockerignore` files for both services
- ✅ `next.config.js` - Next.js configuration
- ✅ `backend/app/main.py` - FastAPI application

### 5. **Production Ready**
- ✅ Separate production docker-compose.prod.yml
- ✅ No volume mounts in production
- ✅ Worker processes for backend
- ✅ Resource limits and reservations
- ✅ Proper restart policies

## 📁 Project Structure

```
project/
├── frontend/
│   ├── src/
│   ├── public/
│   ├── Dockerfile          # Multi-stage build
│   ├── next.config.js      # Next.js config
│   ├── package.json
│   └── .dockerignore
├── backend/
│   ├── app/
│   │   └── main.py        # FastAPI app
│   ├── Dockerfile          # Multi-stage build
│   ├── requirements.txt
│   └── .dockerignore
├── infra/
│   ├── nginx/             # (Optional) Reverse proxy
│   └── scripts/           # Deployment scripts
├── .env.example           # Environment template
├── .env                   # Your local config (create this)
├── docker-compose.yml     # Development setup
├── docker-compose.prod.yml # Production overrides
└── README.md
```

## 🚀 Quick Start

### Prerequisites
- Docker (v20.10+)
- Docker Compose (v2.0+)

### Initial Setup

1. **Clone and setup environment**
   ```bash
   # Copy environment template
   cp .env.example .env
   
   # Edit .env with your settings
   nano .env
   ```

2. **Start development environment**
   ```bash
   # Build and start all services
   docker-compose up --build
   
   # Or run in detached mode
   docker-compose up -d
   ```

3. **Access the application**
   - Frontend: http://localhost:3000
   - Backend API: http://localhost:8000
   - API Docs: http://localhost:8000/docs
   - Database: localhost:5432
   - Redis: localhost:6379

### Common Commands

```bash
# View logs
docker-compose logs -f

# View specific service logs
docker-compose logs -f backend
docker-compose logs -f frontend

# Stop all services
docker-compose down

# Stop and remove volumes (clean slate)
docker-compose down -v

# Rebuild specific service
docker-compose up --build backend

# Execute commands in containers
docker-compose exec backend bash
docker-compose exec frontend sh

# Run database migrations
docker-compose exec backend alembic upgrade head
```

## 🏭 Production Deployment

### 1. Setup Production Environment

```bash
# Create production .env
cp .env.example .env

# Edit with production values
nano .env
```

**Important production variables:**
- `POSTGRES_PASSWORD` - Strong database password
- `SECRET_KEY` - Random secret key
- `NEXT_PUBLIC_API_URL` - Your API domain
- `ENVIRONMENT=production`

### 2. Build and Deploy

```bash
# Build production images
docker-compose -f docker-compose.yml -f docker-compose.prod.yml build

# Start production services
docker-compose -f docker-compose.yml -f docker-compose.prod.yml up -d

# Or use combined command
docker-compose -f docker-compose.yml -f docker-compose.prod.yml up -d --build
```

### 3. Production Checklist

- [ ] Set strong `POSTGRES_PASSWORD`
- [ ] Set secure `SECRET_KEY`
- [ ] Configure `ALLOWED_HOSTS`
- [ ] Set correct `NEXT_PUBLIC_API_URL`
- [ ] Enable SSL/TLS (via nginx or load balancer)
- [ ] Configure backup strategy for PostgreSQL
- [ ] Set up monitoring and logging
- [ ] Configure rate limiting
- [ ] Review resource limits in docker-compose.prod.yml

## 🗄️ Database Management

### Accessing PostgreSQL

```bash
# Via docker-compose
docker-compose exec db psql -U postgres -d fullstack_db

# Via external client
psql -h localhost -p 5432 -U postgres -d fullstack_db
```

### Backup Database

```bash
# Create backup
docker-compose exec db pg_dump -U postgres fullstack_db > backup.sql

# Restore backup
docker-compose exec -T db psql -U postgres fullstack_db < backup.sql
```

## 🔍 Debugging

### Check Service Health

```bash
# Check all services status
docker-compose ps

# Check health of specific service
docker-compose exec backend curl http://localhost:8000/health
```

### Common Issues

1. **Port already in use**
   ```bash
   # Find and kill process using port
   lsof -ti:3000 | xargs kill -9
   lsof -ti:8000 | xargs kill -9
   ```

2. **Database connection failed**
   - Ensure database service is healthy: `docker-compose ps db`
   - Check DATABASE_URL in .env
   - Verify db service is running

3. **Frontend can't connect to backend**
   - Check NEXT_PUBLIC_API_URL in .env
   - Verify backend is running: `curl http://localhost:8000/health`
   - Check CORS configuration in backend

4. **Rebuild issues**
   ```bash
   # Clean rebuild
   docker-compose down -v
   docker-compose build --no-cache
   docker-compose up
   ```

## 🧪 Testing

```bash
# Run backend tests
docker-compose exec backend pytest

# Run frontend tests
docker-compose exec frontend npm test

# Run linting
docker-compose exec backend flake8
docker-compose exec frontend npm run lint
```

## 📊 Monitoring

### View Resource Usage

```bash
# All containers
docker stats

# Specific service
docker stats fullstack_backend
```

### View Logs

```bash
# All services
docker-compose logs -f

# Last 100 lines
docker-compose logs --tail=100

# Specific service
docker-compose logs -f backend
```

## 🔒 Security Best Practices

1. **Never commit .env file** - Always use .env.example
2. **Use strong passwords** - Especially for production databases
3. **Regular updates** - Keep base images and dependencies updated
4. **Scan images** - Use `docker scan` to check for vulnerabilities
5. **Principle of least privilege** - Services run as non-root users
6. **Network isolation** - Services communicate via Docker network
7. **Secret management** - Use Docker secrets for production

## 📈 Scaling

### Horizontal Scaling

```yaml
# In docker-compose.prod.yml
services:
  backend:
    deploy:
      replicas: 3
```

### Load Balancing

Use nginx or external load balancer to distribute traffic across multiple backend instances.

## 🛠️ Development Workflow

1. Make changes to code
2. Changes auto-reload (hot reload enabled)
3. Test locally
4. Commit changes
5. Build production images
6. Deploy to production

## 📝 Environment Variables Reference

See `.env.example` for complete list of environment variables with descriptions.

## 🤝 Contributing

1. Fork the repository
2. Create feature branch
3. Make changes
4. Test thoroughly
5. Submit pull request

## 📄 License

[Your License Here]

## 🆘 Support

For issues and questions:
- Check documentation
- Review logs: `docker-compose logs`
- GitHub Issues: [Your Repo URL]

## 🎯 Next Steps

1. ✅ Set up your .env file
2. ✅ Run `docker-compose up`
3. ⬜ Add your frontend pages in `frontend/src/`
4. ⬜ Add your API routes in `backend/app/`
5. ⬜ Configure database models
6. ⬜ Set up CI/CD pipeline
7. ⬜ Deploy to production

---

**Built with ❤️ using Docker, Next.js, and FastAPI**
