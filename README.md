# Cricket Analysis Platform

> AI-powered cricket batting analysis system with pose detection, shot classification, and intelligent feedback generation

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Python 3.11+](https://img.shields.io/badge/python-3.11+-blue.svg)](https://www.python.org/downloads/)
[![Flutter](https://img.shields.io/badge/Flutter-3.0+-02569B.svg)](https://flutter.dev/)
[![React](https://img.shields.io/badge/React-18.3-61DAFB.svg)](https://reactjs.org/)

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Technology Stack](#technology-stack)
- [Architecture](#architecture)
- [Getting Started](#getting-started)
  - [Prerequisites](#prerequisites)
  - [Backend Setup](#backend-setup)
  - [Frontend Setup](#frontend-setup)
  - [Mobile App Setup](#mobile-app-setup)
- [Usage](#usage)
- [API Documentation](#api-documentation)
- [Project Structure](#project-structure)
- [Deployment](#deployment)
- [Testing](#testing)
- [Contributing](#contributing)
- [License](#license)

## Overview

Cricket Analysis Platform is a comprehensive full-stack application that leverages artificial intelligence and computer vision to analyze cricket batting techniques. The system provides real-time pose detection, shot classification, and generates intelligent feedback using Google's Gemini AI to help cricketers improve their technique.

### Key Highlights

- **Multi-Platform Support**: Web application, mobile app (iOS/Android), and REST API
- **Advanced AI/ML**: Pose detection with MediaPipe, shot classification with TensorFlow
- **Intelligent Feedback**: AI-powered coaching insights using Google Gemini
- **Real-time Analysis**: Process videos and images to analyze batting techniques
- **Scalable Architecture**: Microservices with Docker, async task processing with Celery
- **Secure & Production-Ready**: JWT authentication, role-based access, comprehensive logging

## Features

### Core Capabilities

- **Video & Image Analysis**
  - Upload batting videos or images for analysis
  - Real-time pose detection and skeletal tracking
  - Joint angle calculations for technique assessment
  - Frame-by-frame breakdown of batting motion

- **Shot Classification**
  - AI-powered recognition of cricket shots (cover drive, pull, cut, etc.)
  - Confidence scoring for shot predictions
  - Comparison with professional shot standards

- **Intelligent Coaching**
  - AI-generated personalized feedback using Google Gemini
  - Technique improvement suggestions
  - Common mistakes identification
  - Drill recommendations

- **Analytics Dashboard**
  - Performance metrics tracking
  - Shot accuracy statistics
  - Progress visualization with charts
  - Historical analysis comparison

- **User Management**
  - Secure authentication with JWT
  - User profiles and session management
  - Analysis history tracking
  - Personalized recommendations

### Platform-Specific Features

**Web Application**
- Responsive design with Tailwind CSS
- Interactive pose visualization
- Real-time video analysis
- Advanced analytics charts

**Mobile Application**
- Native iOS and Android support
- Camera integration for instant analysis
- Offline analysis capability
- Push notifications for feedback

## Technology Stack

### Backend

| Category | Technologies |
|----------|-------------|
| **Framework** | Flask 2.3+, Python 3.11+ |
| **Database** | MongoDB 5.0+ with MongoEngine ORM |
| **Caching** | Redis |
| **AI/ML** | TensorFlow 2.13+, MediaPipe, OpenCV, Google Gemini API |
| **Authentication** | JWT, bcrypt |
| **Task Queue** | Celery |
| **Storage** | AWS S3 / Local filesystem |
| **Web Server** | Gunicorn + Nginx |
| **Monitoring** | Prometheus, structlog |
| **Testing** | pytest, pytest-flask, pytest-cov |

### Frontend

| Category | Technologies |
|----------|-------------|
| **Framework** | React 18.3 with TypeScript |
| **Build Tool** | Vite 5.4 |
| **UI Library** | Tailwind CSS 3.4, HeadlessUI |
| **State Management** | Redux Toolkit, Zustand |
| **Forms** | React Hook Form, Formik |
| **Data Fetching** | React Query, Axios |
| **Charts** | ApexCharts, Recharts |
| **Validation** | Zod, Yup |
| **i18n** | i18next |
| **Testing** | Jest, React Testing Library |

### Mobile

| Category | Technologies |
|----------|-------------|
| **Framework** | Flutter 3.0+ (Dart) |
| **State Management** | Provider 6.1 |
| **API Client** | Dio with Retrofit |
| **Local Storage** | Hive, SharedPreferences |
| **Security** | flutter_secure_storage |
| **UI Components** | Material Design, Lottie |
| **Charts** | fl_chart |
| **Testing** | mockito, flutter_test |

## Architecture

The platform follows a microservices architecture with clean separation of concerns:

```
┌─────────────────┐      ┌─────────────────┐
│   Web Client    │      │  Mobile Client  │
│   (React)       │      │   (Flutter)     │
└────────┬────────┘      └────────┬────────┘
         │                        │
         └────────┬───────────────┘
                  │
         ┌────────▼────────┐
         │   REST API      │
         │   (Flask)       │
         └────────┬────────┘
                  │
    ┌─────────────┼─────────────┐
    │             │             │
┌───▼───┐    ┌───▼───┐    ┌───▼────┐
│MongoDB│    │ Redis │    │ Celery │
└───────┘    └───────┘    └────────┘
                               │
                          ┌────▼─────┐
                          │ AI/ML    │
                          │ Pipeline │
                          └──────────┘
```

### Key Components

1. **Backend API (Flask)**
   - RESTful endpoints for authentication, analysis, analytics
   - JWT-based authentication middleware
   - Async task processing with Celery
   - MongoDB for persistent storage
   - Redis for caching and session management

2. **AI/ML Pipeline**
   - MediaPipe for pose detection
   - TensorFlow for shot classification
   - Google Gemini for intelligent feedback generation
   - OpenCV for video/image processing

3. **Frontend (React)**
   - Component-based architecture
   - Redux for global state management
   - React Query for server state caching
   - Responsive design with Tailwind CSS

4. **Mobile App (Flutter)**
   - Clean architecture (domain/data/presentation layers)
   - Provider pattern for state management
   - Retrofit/Dio for API communication
   - Hive for local data persistence

## Getting Started

### Prerequisites

Before you begin, ensure you have the following installed:

- **Python 3.11+** - [Download](https://www.python.org/downloads/)
- **Node.js 18+** and npm - [Download](https://nodejs.org/)
- **MongoDB 5.0+** - [Download](https://www.mongodb.com/try/download/community)
- **Redis** (optional, for caching) - [Download](https://redis.io/download)
- **Flutter 3.0+** (for mobile app) - [Install](https://docs.flutter.dev/get-started/install)
- **Git** - [Download](https://git-scm.com/downloads)

### Backend Setup

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/cricket-analysis.git
   cd cricket-analysis
   ```

2. **Navigate to backend directory**
   ```bash
   cd cricket_analysis_backend
   ```

3. **Create and activate virtual environment**
   ```bash
   # Windows
   python -m venv venv
   venv\Scripts\activate

   # Linux/Mac
   python3 -m venv venv
   source venv/bin/activate
   ```

4. **Install dependencies**
   ```bash
   # For full ML capabilities
   pip install -r requirements.txt

   # For basic setup without heavy ML dependencies
   pip install -r requirements-basic.txt

   # For development
   pip install -r requirements-dev.txt
   ```

5. **Configure environment variables**
   ```bash
   # Copy the example environment file
   cp .env.example .env

   # Edit .env and fill in your values
   # Required: SECRET_KEY, JWT_SECRET_KEY, MONGODB_URI, GEMINI_API_KEY
   ```

6. **Set up MongoDB**
   - Ensure MongoDB is running locally or use MongoDB Atlas
   - Update `MONGODB_URI` in `.env` with your connection string

7. **Create necessary directories**
   ```bash
   mkdir -p uploads logs models
   ```

8. **Run the backend server**
   ```bash
   # Development mode
   python run.py

   # Production mode with Gunicorn
   gunicorn -c gunicorn.conf.py run:app
   ```

   The API will be available at `http://localhost:5000`

### Frontend Setup

1. **Navigate to frontend directory**
   ```bash
   cd frontend
   ```

2. **Install dependencies**
   ```bash
   npm install
   ```

3. **Configure environment**
   ```bash
   # Copy the example file
   cp .env.example .env

   # Update VITE_API_BASE_URL if backend runs on different port
   ```

4. **Start development server**
   ```bash
   npm run dev
   ```

   The web app will be available at `http://localhost:3000`

5. **Build for production**
   ```bash
   npm run build
   ```

### Mobile App Setup

1. **Navigate to mobile app directory**
   ```bash
   cd mobile_app
   ```

2. **Install Flutter dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure API endpoint**
   - Edit `lib/core/constants/api_constants.dart`
   - Update `baseUrl` to point to your backend API

4. **Run the app**
   ```bash
   # For Android
   flutter run -d android

   # For iOS (requires Mac)
   flutter run -d ios

   # For web
   flutter run -d chrome
   ```

5. **Build release version**
   ```bash
   # Android APK
   flutter build apk --release

   # iOS (requires Mac with Xcode)
   flutter build ios --release
   ```

## Usage

### Web Application

1. **Register/Login**
   - Navigate to `http://localhost:3000`
   - Create an account or log in with existing credentials

2. **Upload Video/Image**
   - Click on "New Analysis" button
   - Select a cricket batting video or image
   - Wait for the AI to process

3. **View Analysis**
   - See pose detection overlay
   - Check shot classification results
   - Read AI-generated feedback
   - View angle measurements

4. **Track Progress**
   - Navigate to Dashboard
   - View analytics charts
   - Compare historical performance

### API Endpoints

#### Authentication
```http
POST /api/auth/register
POST /api/auth/login
POST /api/auth/refresh
GET  /api/auth/profile
```

#### Analysis
```http
POST /api/analysis/upload
GET  /api/analysis/:id
GET  /api/analysis/user/:userId
DELETE /api/analysis/:id
```

#### Analytics
```http
GET  /api/analytics/overview
GET  /api/analytics/shots
GET  /api/analytics/progress
```

For detailed API documentation, see [API_DOCS.md](./API_DOCS.md) (coming soon)

## Project Structure

```
cricket-analysis/
│
├── cricket_analysis_backend/     # Flask REST API
│   ├── app/
│   │   ├── routes/               # API endpoints
│   │   ├── models/               # Database models
│   │   ├── ai/                   # ML/AI processing
│   │   ├── services/             # Business logic
│   │   ├── middleware/           # Request middleware
│   │   └── utils/                # Utilities
│   ├── models/                   # Trained ML models
│   ├── uploads/                  # User uploads
│   ├── tests/                    # Backend tests
│   ├── requirements.txt          # Python dependencies
│   ├── Dockerfile                # Docker configuration
│   └── run.py                    # Application entry point
│
├── frontend/                     # React web application
│   ├── src/
│   │   ├── components/           # React components
│   │   ├── pages/                # Page components
│   │   ├── hooks/                # Custom hooks
│   │   └── redux/                # State management
│   ├── public/                   # Static assets
│   ├── package.json              # Node dependencies
│   └── vite.config.ts            # Build configuration
│
├── mobile_app/                   # Flutter mobile app
│   ├── lib/
│   │   ├── core/                 # Core utilities
│   │   ├── data/                 # Data layer
│   │   ├── domain/               # Business logic
│   │   └── presentation/         # UI layer
│   ├── assets/                   # App assets
│   └── pubspec.yaml              # Flutter dependencies
│
├── .gitignore                    # Git ignore rules
├── docker-compose.yml            # Docker orchestration
└── README.md                     # This file
```

## Deployment

### Docker Deployment

1. **Using Docker Compose** (Recommended)
   ```bash
   docker-compose up -d
   ```

   This will start:
   - Backend API (Flask + Gunicorn)
   - MongoDB
   - Redis
   - Nginx reverse proxy

2. **Build individual containers**
   ```bash
   # Backend
   cd cricket_analysis_backend
   docker build -t cricket-backend .
   docker run -p 5000:5000 cricket-backend

   # Frontend
   cd frontend
   docker build -t cricket-frontend .
   docker run -p 3000:3000 cricket-frontend
   ```

### Cloud Deployment

#### Backend (Heroku/AWS/GCP)
```bash
# Example for Heroku
heroku create cricket-analysis-api
heroku addons:create mongolab
heroku config:set SECRET_KEY=your_secret_key
git push heroku main
```

#### Frontend (Vercel/Netlify)
```bash
# Vercel (already configured with vercel.json)
vercel deploy

# Or connect your GitHub repo to Vercel for automatic deployments
```

#### Mobile App
- **Android**: Upload APK to Google Play Console
- **iOS**: Submit to App Store via Xcode

## Testing

### Backend Tests

```bash
cd cricket_analysis_backend

# Run all tests
pytest

# Run with coverage
pytest --cov=app --cov-report=html

# Run specific test file
pytest tests/test_auth.py
```

### Frontend Tests

```bash
cd frontend

# Run all tests
npm test

# Run with coverage
npm run test:coverage

# Run in watch mode
npm run test:watch
```

### Mobile Tests

```bash
cd mobile_app

# Run unit tests
flutter test

# Run integration tests
flutter test integration_test/
```

## Contributing

We welcome contributions! Please follow these guidelines:

1. **Fork the repository**
2. **Create a feature branch** (`git checkout -b feature/amazing-feature`)
3. **Commit your changes** (`git commit -m 'Add amazing feature'`)
4. **Push to the branch** (`git push origin feature/amazing-feature`)
5. **Open a Pull Request**

### Development Guidelines

- Follow PEP 8 for Python code
- Use ESLint/Prettier for JavaScript/TypeScript
- Write unit tests for new features
- Update documentation as needed
- Ensure all tests pass before submitting PR

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- **Google MediaPipe** - For pose detection capabilities
- **TensorFlow** - For machine learning framework
- **Google Gemini** - For intelligent feedback generation
- **Flutter Team** - For the amazing cross-platform framework
- **React Community** - For the robust frontend ecosystem

## Support

For issues, questions, or suggestions:

- **GitHub Issues**: [Report a bug](https://github.com/yourusername/cricket-analysis/issues)
- **Email**: support@cricketanalysis.com
- **Documentation**: [Wiki](https://github.com/yourusername/cricket-analysis/wiki)

---

**Made with ❤️ by Cricket Enthusiasts**

*Improving batting techniques, one frame at a time.*
