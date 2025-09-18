# Dream Analytics Dashboard - Technical Architecture & Mechanism Analysis

## Overview

This is a comprehensive dream analytics platform that processes, normalizes, categorizes, and analyzes large datasets of user-submitted dreams using AI/LLM technology, vector similarity search, and interactive web visualization. The system handles Hebrew and English dream titles, performs semantic analysis, and provides real-time insights through a React-based dashboard.

## System Architecture

### High-Level Components

```mermaid
graph TD
    A[Raw Dream Data TSV] --> B[Groq AI Service]
    B --> C[Data Processing Pipeline]
    C --> D[SQLite Database]
    C --> E[FAISS Vector Index]
    D --> F[Flask API Server]
    E --> F
    F --> G[React Frontend Dashboard]
    G --> H[Interactive Analytics UI]
```

## Core Components

### 1. Data Processing Pipeline

The system implements a multi-stage data processing pipeline that transforms raw dream data into structured, searchable, and analyzable format:

#### Stage 1: Data Normalization (`step1_normalize.py`)
- **Purpose**: Convert Hebrew dream titles to normalized English format
- **Technology**: Groq AI Service with LLaMA-3.3-70B-Versatile model
- **Process**:
  - Loads raw dreams from `full_results.tsv`
  - Batch processes dreams (10 at a time to avoid API timeouts)
  - Uses checkpoint system for resumable processing
  - Rate-limited API calls (0.05s delay between requests)
  - Saves progress to `normalized_dreams.json`

#### Stage 2: Dream Grouping (`step2_group.py`)
- **Purpose**: Group identical normalized dreams together
- **Process**:
  - Groups dreams by exact normalized text match
  - Creates unique group IDs for each cluster
  - Generates `grouped_dreams.json` and `groups.json`
  - Tracks member counts and representatives

#### Stage 3: Similarity Analysis (`step3_similarity.py`)
- **Purpose**: Merge semantically similar groups using AI
- **Technology**: Advanced similarity matching algorithms
- **Output**: Refined groups with semantic clustering

#### Stage 4: Category Classification (`step4_taxonomy.py`)
- **Purpose**: Classify dreams into hierarchical categories
- **Technology**: AI-powered categorization
- **Output**: Dreams with main categories and subcategories

#### Stage 5: Export & Indexing (`step5_export.py`)
- **Purpose**: Generate final datasets and search indices
- **Output**: Database population and FAISS index creation

### 2. AI Processing Service (`groq_service.py`)

The core AI component that handles all natural language processing tasks:

#### Configuration
- **Model**: LLaMA-3.3-70B-Versatile via Groq API
- **Temperature**: 0.1 (low randomness for consistent results)
- **Max Tokens**: 100+ for content extraction
- **Fallback**: Reasoning field extraction when content is empty

#### Key Methods
- `normalize_dream()`: Converts Hebrew/mixed language dreams to English
- `call_api()`: Direct API interface with error handling
- `extract_from_reasoning()`: Fallback content extraction

#### Error Handling
- Graceful API failure handling
- Automatic fallback to original text
- Rate limiting and timeout management

### 3. Database Schema (`dreams_complete.db`)

Comprehensive SQLite database with multiple related tables:

#### Primary Tables

**dreams** (Main dream data)
- `dream_id`: Unique identifier
- `title`: Original dream title
- `normalized_title_v3`: Latest normalized version
- `age_at_dream`: User age when dream occurred
- `category_1`, `category_2`, `category_3`: Hierarchical categories
- `subcategory_1`, `subcategory_2`, `subcategory_3`: Detailed subcategories
- Multiple normalization versions for evolution tracking

**clusters** (Dream groupings)
- `cluster_id`: Unique cluster identifier
- `cluster_name`: Representative title
- `dream_count`: Number of dreams in cluster
- `main_category`, `subcategory`: Classification

**categories** (Category statistics)
- `main_category`, `subcategory`: Category information
- `total_dreams`: Count of dreams in category
- `avg_confidence`: Classification confidence

**users** (User analytics)
- User demographics and dream statistics
- Most common categories per user

#### Advanced Tables
- **intents**: Natural language intent analysis
- **llm_intents**: LLM-based intent classification
- Various pipeline state tables for processing management

### 4. Vector Similarity Search System

#### FAISS Implementation
- **Index Type**: High-dimensional vector search
- **Vectors**: 115,624 embedded dream titles
- **Metadata**: `dreams_faiss_metadata.json` with titles and counts
- **Embedding Source**: Pre-processed dream text via external embedding service

#### SimilaritySearchSystem Class (`app.py:17-196`)

**Core Methods:**

1. **`load_index()`** (`app.py:24-44`)
   - Loads FAISS index from disk
   - Loads metadata (titles, counts)
   - Validates data integrity

2. **`search_similar()`** (`app.py:70-100`)
   - Hybrid search combining FAISS + string similarity
   - Filters out merged/deleted titles
   - Returns ranked similarity results

3. **`_faiss_similarity_search()`** (`app.py:103-159`)
   - Primary vector-based similarity search
   - Converts FAISS distances to similarity percentages
   - Formula: `similarity = max(0, min(100, (2 - distance) * 50))`
   - Applies threshold filtering

4. **`_string_similarity_search()`** (`app.py:161-195`)
   - Fallback string-based similarity
   - Uses Jaccard similarity + SequenceMatcher
   - Combined score: `(jaccard * 0.6 + string_similarity * 0.4) * 100`

#### Search Process Flow
1. Query title validation against current database
2. FAISS vector search with k*3 results for diversity
3. String similarity fallback if insufficient results
4. Deduplication and ranking
5. JSON serialization with proper type conversion

### 5. Flask API Server (`app.py`)

REST API providing data access and search functionality:

#### API Endpoints

**Core Endpoints:**
- `GET /`: Serves React dashboard
- `GET /api/status`: System status and database stats
- `GET /api/unique-dreams`: Paginated dream listings with filters
- `GET /api/dream-details/<title>`: Detailed dream information
- `POST /api/similarity-search`: Vector similarity search
- `GET /api/all-titles`: Complete title listings for autocomplete

**Analytics Endpoints:**
- `GET /api/categories-analysis`: Category distribution statistics
- `GET /api/subcategories-analysis`: Subcategory breakdowns
- `GET /api/category-dreams`: Dreams filtered by category

**Management Endpoints:**
- `POST /api/merge-titles`: Administrative title merging

#### Database Query Patterns
- Parameterized queries for security
- Age-based filtering throughout
- Statistical aggregations with GROUP BY
- Efficient indexing for large datasets

### 6. React Frontend Dashboard

#### Architecture
- **Framework**: React (bundled in `static/bundle.js`)
- **Styling**: Gradient background, modern UI components
- **State Management**: Component-based state
- **API Integration**: RESTful communication with Flask backend

#### Core Features
- **Dream Search & Filtering**: Age range, text search, pagination
- **Similarity Search Interface**: Real-time vector search with results
- **Category Analytics**: Interactive charts and statistics
- **Dream Details View**: Comprehensive dream information
- **Title Management**: Administrative merging capabilities

#### User Interface Components
- Responsive design with mobile support
- Real-time status updates
- Interactive data visualizations
- Autocomplete search functionality

## Data Flow Architecture

### Processing Flow
```
Raw Dreams (TSV)
    ↓ [Groq AI Normalization]
Normalized Dreams (JSON)
    ↓ [Exact Grouping]
Dream Groups (JSON)
    ↓ [Similarity Merging]
Refined Groups
    ↓ [AI Categorization]
Categorized Dreams
    ↓ [Database Population + FAISS Indexing]
Searchable Dream Database + Vector Index
```

### Search Flow
```
User Query
    ↓ [Frontend Interface]
API Request
    ↓ [Flask Router]
Database Query + FAISS Search
    ↓ [Similarity Calculation]
Ranked Results
    ↓ [JSON Serialization]
Frontend Display
```

## Key Technical Features

### 1. Scalability & Performance
- **Batch Processing**: Handles large datasets via chunked processing
- **Vector Search**: Sub-second similarity search across 115K+ vectors
- **Database Optimization**: Indexed queries for fast retrieval
- **Caching**: Metadata caching for improved response times

### 2. Multilingual Support
- **Hebrew to English**: AI-powered translation and normalization
- **Text Cleaning**: Unicode handling, special character processing
- **Embedding Preparation**: Cleaned text concatenation for vector embedding

### 3. Error Handling & Reliability
- **Checkpoint System**: Resumable processing for large datasets
- **API Resilience**: Graceful degradation on AI service failures
- **Type Safety**: Proper JSON serialization with type conversion
- **Database Integrity**: Transaction-based updates

### 4. Analytics Capabilities
- **Age Demographics**: Age-based dream analysis
- **Category Trends**: Hierarchical category distribution
- **Similarity Clustering**: Semantic grouping of related dreams
- **Statistical Aggregation**: Real-time metrics and counts

## Configuration & Deployment

### Environment Setup
- **Python Dependencies**: Flask, SQLite, FAISS, NumPy, Groq SDK
- **AI Service**: Groq API key required (`.env` configuration)
- **Frontend**: Pre-built React bundle
- **Database**: SQLite for simplicity and portability

### Production Considerations
- **Security**: API key management, parameterized queries
- **Performance**: FAISS index optimization, database indexing
- **Monitoring**: Error logging, API rate limiting
- **Backup**: Database and index file backup strategies

## Advanced Features

### 1. Similarity Search Algorithm
The system implements a sophisticated hybrid similarity search:

**FAISS Component:**
- High-dimensional vector similarity using cosine distance
- Configurable threshold filtering
- Distance to similarity conversion using custom formula

**String Component:**
- Jaccard coefficient for word overlap similarity
- Sequence matching for character-level similarity
- Weighted combination for balanced results

### 2. Real-time Title Merging
Administrative functionality for data quality management:
- Merge similar titles into canonical forms
- Update all references in database
- Recalculate statistics and counts
- Maintain data integrity across related tables

### 3. Multi-version Normalization
The system tracks evolution of dream normalization:
- `normalized_title_v2`: Previous normalization
- `normalized_title_v3`: Current normalization
- Timestamps for tracking changes
- Ability to compare normalization quality over time

This architecture enables comprehensive dream analytics with high performance, multilingual support, and sophisticated AI-powered insights while maintaining data integrity and user experience quality.