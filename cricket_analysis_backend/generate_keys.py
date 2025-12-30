#!/usr/bin/env python3
"""
Generate secure keys for Cricket Analysis Backend
"""

import secrets

def generate_secure_keys():
    """Generate cryptographically secure keys for the application"""
    
    secret_key = secrets.token_urlsafe(32)
    jwt_secret_key = secrets.token_urlsafe(32)
    
    print("🔐 Secure Keys Generated:")
    print("=" * 50)
    print(f"SECRET_KEY={secret_key}")
    print(f"JWT_SECRET_KEY={jwt_secret_key}")
    print("=" * 50)
    print("\n📝 Copy these keys to your .env file:")
    print("\n# Security Keys (REQUIRED)")
    print(f"SECRET_KEY={secret_key}")
    print(f"JWT_SECRET_KEY={jwt_secret_key}")
    
    # Create basic .env file
    env_content = f"""# Cricket Analysis Backend Configuration

# Security Keys (REQUIRED)
SECRET_KEY={secret_key}
JWT_SECRET_KEY={jwt_secret_key}

# Database Configuration (REQUIRED)
MONGODB_URI=mongodb://localhost:27017/cricket_analysis
MONGODB_DB=cricket_analysis

# Optional Configuration
REDIS_URL=redis://localhost:6379/0
JWT_ACCESS_TOKEN_EXPIRES=3600
JWT_REFRESH_TOKEN_EXPIRES=604800
UPLOAD_FOLDER=uploads
MAX_CONTENT_LENGTH=16777216
ALLOWED_EXTENSIONS=png,jpg,jpeg,gif,mp4,avi,mov
USE_S3=false
MODEL_PATH=models
POSE_CONFIDENCE_THRESHOLD=0.5
SHOT_CLASSIFICATION_THRESHOLD=0.7
API_RATE_LIMIT=100 per hour
CORS_ORIGINS=*
LOG_LEVEL=INFO
LOG_FILE=logs/cricket_analysis.log
CELERY_ENABLED=false
AUTO_CLEANUP_ENABLED=false
"""
    
    try:
        with open('.env', 'w') as f:
            f.write(env_content)
        print(f"\n✅ Created .env file with secure configuration")
        print("📍 Location: .env")
        print("\n🚀 You can now run the application with: python run.py")
    except Exception as e:
        print(f"\n❌ Could not create .env file: {e}")
        print("Please create it manually with the keys above.")

if __name__ == "__main__":
    generate_secure_keys()