# Dream Analytics - Deployment Guide

## 🚀 Quick Start

### Prerequisites
- Python 3.11+ OR Docker & Docker Compose
- Groq API Key
- Required data files (see Data Files section)

### 1. Clone & Setup
```bash
git clone <your-repo-url>
cd dreemz-stats-categories
cp .env.example .env
# Edit .env with your configuration
```

### 2. Deploy with One Command
```bash
./deploy.sh
```

## 📋 Requirements

### Environment Variables
Configure these in your `.env` file:

```bash
# Required
GROQ_API_KEY=your_groq_api_key_here

# Optional (for external database)
DB_NAME=your_database_name
DB_USERNAME=your_database_username
DB_PASSWORD=your_database_password
DB_HOST=your_database_host
DB_PORT=5432

# Flask settings
FLASK_ENV=production
PORT=5000
```

### Data Files
These files are required but excluded from git due to size:

- `dreams_complete.db` (107MB) - Main SQLite database
- `dreams_faiss_index.faiss` (473MB) - Vector similarity index
- `dreams_faiss_metadata.json` (3MB) - Index metadata

**Note**: Transfer these files manually to your deployment environment.

## 🐳 Docker Deployment (Recommended)

### Using Docker Compose
```bash
# Build and start
docker-compose up -d

# View logs
docker-compose logs -f

# Stop
docker-compose down
```

### Using Docker Only
```bash
# Build image
docker build -t dream-analytics .

# Run container
docker run -p 5000:5000 --env-file .env -v $(pwd)/dreams_complete.db:/app/dreams_complete.db:ro dream-analytics
```

## 🐍 Python Deployment

### Local Development
```bash
# Create virtual environment
python3 -m venv .venv
source .venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Run development server
python app.py
```

### Production with Gunicorn
```bash
# Install dependencies
pip install -r requirements.txt

# Run with gunicorn
gunicorn --bind 0.0.0.0:5000 --workers 2 --timeout 120 app:app
```

## ☁️ Cloud Deployment

### AWS/GCP/Azure
1. Use the Dockerfile for container deployment
2. Set up environment variables in your cloud provider
3. Configure load balancer for port 5000
4. Upload data files to persistent storage

### Render/Railway/Heroku
1. Connect your GitHub repository
2. Set environment variables in platform settings
3. Upload data files through platform interface
4. Deploy with Dockerfile

### VPS/Dedicated Server
```bash
# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sh get-docker.sh

# Clone and deploy
git clone <your-repo>
cd dreemz-stats-categories
cp .env.example .env
# Configure .env
./deploy.sh
```

## 🔧 Configuration

### Port Configuration
- Default port: 5000
- Change via `PORT` environment variable
- Update docker-compose.yml if using Docker

### Performance Tuning
- **Workers**: Adjust gunicorn workers based on CPU cores
- **Memory**: FAISS index requires ~500MB RAM
- **Storage**: Database requires ~600MB disk space

### Security
- Set `FLASK_ENV=production`
- Use strong database passwords
- Keep Groq API key secure
- Consider using secrets management

## 🏥 Health Checks

The application provides health endpoints:

- `GET /api/status` - Application status
- `GET /` - Dashboard availability

Docker includes automatic health checks.

## 🐛 Troubleshooting

### Common Issues

**1. Missing data files**
```bash
Error: dreams_complete.db not found
```
**Solution**: Transfer data files to deployment directory

**2. Groq API errors**
```bash
Error: GROQ_API_KEY not found
```
**Solution**: Configure GROQ_API_KEY in .env

**3. FAISS index loading fails**
```bash
Error loading FAISS index
```
**Solution**: Ensure dreams_faiss_index.faiss and metadata.json are present

**4. Port already in use**
```bash
Address already in use
```
**Solution**: Change PORT in .env or stop conflicting service

### Logs
```bash
# Docker Compose
docker-compose logs -f

# Docker
docker logs <container-id>

# Python
Check console output
```

## 📊 Monitoring

### Key Metrics
- Memory usage (should be ~500MB)
- Response time for /api/similarity-search
- Database connection health
- FAISS index load status

### Alerts
- Monitor /api/status endpoint
- Set up alerts for HTTP 500 errors
- Watch memory usage patterns

## 🔄 Updates

### Code Updates
```bash
git pull origin main
docker-compose build
docker-compose up -d
```

### Data Updates
1. Stop application
2. Replace data files
3. Restart application

## 📞 Support

For deployment issues:
1. Check logs for error messages
2. Verify all data files are present
3. Confirm environment variables are set
4. Test with minimal configuration first

## 🔗 Architecture

See `DREAM_ANALYTICS_ARCHITECTURE.md` for detailed technical documentation.