# Dream Analytics Dashboard

A comprehensive dream analytics platform that processes, normalizes, categorizes, and analyzes large datasets of user-submitted dreams using AI/LLM technology, vector similarity search, and interactive web visualization.

## Features

- **AI-Powered Dream Normalization**: Convert Hebrew/mixed language dreams to normalized English
- **Vector Similarity Search**: FAISS-based semantic similarity with 115K+ dream vectors
- **Interactive Dashboard**: React-based analytics interface
- **Category Analysis**: Hierarchical dream categorization with statistics
- **Real-time Search**: Hybrid similarity search combining vector + string matching
- **Administrative Tools**: Dream title merging and data management

## Quick Start

### 1. Clone and Setup
```bash
git clone <your-repo-url>
cd dreemz-stats-categories
cp .env.example .env
# Edit .env with your Groq API key
```

### 2. Deploy
```bash
./deploy.sh
```

Choose from:
- Docker Compose (recommended)
- Direct Python deployment
- Docker image only

### 3. Access
Open http://localhost:5000 in your browser

## Requirements

### Environment Variables
- `GROQ_API_KEY` - Required for AI processing
- `PORT` - Optional, defaults to 5000

### Data Files
Transfer these files manually (excluded from git due to size):
- `dreams_complete.db` (107MB) - Main database
- `dreams_faiss_index.faiss` (473MB) - Vector index
- `dreams_faiss_metadata.json` (3MB) - Index metadata

## Architecture

- **Backend**: Flask API with SQLite database
- **AI Service**: Groq LLaMA-3.3-70B for Hebrew→English processing
- **Search**: FAISS vector similarity + string matching
- **Frontend**: React dashboard with Material-UI
- **Deployment**: Docker, Docker Compose, or native Python

## Documentation

- [`DEPLOYMENT.md`](./DEPLOYMENT.md) - Comprehensive deployment guide
- [`DREAM_ANALYTICS_ARCHITECTURE.md`](./DREAM_ANALYTICS_ARCHITECTURE.md) - Technical architecture documentation

## API Endpoints

- `GET /` - React dashboard
- `GET /api/status` - System status
- `GET /api/unique-dreams` - Dream listings with filters
- `POST /api/similarity-search` - Vector similarity search
- `GET /api/categories-analysis` - Category statistics
- `POST /api/merge-titles` - Administrative title merging

## Development

### Frontend Development
```bash
cd frontend
npm install
npm run dev  # Watch mode
npm run build  # Production build
```

### Backend Development
```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
python app.py
```

## Production Deployment

### Docker (Recommended)
```bash
docker-compose up -d
```

### Cloud Platforms
- AWS/GCP/Azure: Use Dockerfile
- Render/Railway/Heroku: Connect GitHub repo
- VPS: Use deploy.sh script

## Technology Stack

- **Backend**: Python, Flask, SQLite, FAISS, NumPy
- **AI**: Groq API (LLaMA-3.3-70B)
- **Frontend**: React, Material-UI, Recharts, Webpack
- **Deployment**: Docker, Gunicorn, Health checks

## License

MIT License