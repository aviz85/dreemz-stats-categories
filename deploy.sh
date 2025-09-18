#!/bin/bash
# Dream Analytics Deployment Script

set -e

echo "🚀 Dream Analytics Deployment Script"
echo "======================================"

# Check if .env exists
if [ ! -f ".env" ]; then
    echo "❌ .env file not found!"
    echo "📝 Please copy .env.example to .env and configure your environment variables"
    echo "   cp .env.example .env"
    echo "   nano .env"
    exit 1
fi

# Check if required data files exist
echo "📊 Checking required data files..."
REQUIRED_FILES=("dreams_complete.db" "dreams_faiss_index.faiss" "dreams_faiss_metadata.json")
MISSING_FILES=()

for file in "${REQUIRED_FILES[@]}"; do
    if [ ! -f "$file" ]; then
        MISSING_FILES+=("$file")
    fi
done

if [ ${#MISSING_FILES[@]} -gt 0 ]; then
    echo "❌ Missing required data files:"
    for file in "${MISSING_FILES[@]}"; do
        echo "   - $file"
    done
    echo "💡 Please ensure all data files are present before deployment"
    echo "   These files are excluded from git due to size constraints"
    exit 1
fi

# Choose deployment method
echo ""
echo "🎯 Choose deployment method:"
echo "1) Docker Compose (recommended)"
echo "2) Direct Python (development)"
echo "3) Build Docker image only"
echo ""
read -p "Enter choice (1-3): " choice

case $choice in
    1)
        echo "🐳 Starting Docker Compose deployment..."
        docker-compose down 2>/dev/null || true
        docker-compose build
        docker-compose up -d
        echo "✅ Application deployed with Docker Compose"
        echo "🌐 Access the dashboard at: http://localhost:5000"
        ;;
    2)
        echo "🐍 Starting direct Python deployment..."

        # Create virtual environment if it doesn't exist
        if [ ! -d ".venv" ]; then
            echo "📦 Creating virtual environment..."
            python3 -m venv .venv
        fi

        # Activate virtual environment
        source .venv/bin/activate

        # Install dependencies
        echo "📦 Installing dependencies..."
        pip install -r requirements.txt

        # Run with gunicorn
        echo "🚀 Starting application with gunicorn..."
        gunicorn --bind 0.0.0.0:5000 --workers 2 --timeout 120 app:app
        ;;
    3)
        echo "🔨 Building Docker image..."
        docker build -t dream-analytics .
        echo "✅ Docker image built successfully"
        echo "🚀 To run: docker run -p 5000:5000 --env-file .env dream-analytics"
        ;;
    *)
        echo "❌ Invalid choice"
        exit 1
        ;;
esac

echo ""
echo "🎉 Deployment completed successfully!"
echo "📚 View logs: docker-compose logs -f (for Docker deployment)"