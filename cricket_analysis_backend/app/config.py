"""
Application Configuration Classes
"""

import os
from datetime import timedelta
from dotenv import load_dotenv

load_dotenv()

class Config:
    """Base configuration class"""
    
    # Basic Flask configuration - NEVER use defaults in production
    SECRET_KEY = os.environ.get('SECRET_KEY')
    DEBUG = False
    TESTING = False
    
    # Security configuration
    SESSION_COOKIE_SECURE = True
    SESSION_COOKIE_HTTPONLY = True
    SESSION_COOKIE_SAMESITE = 'Lax'
    PERMANENT_SESSION_LIFETIME = 1800  # 30 minutes

    # Rate limit configuration (requests, window in seconds)
    RATE_LIMITS = {
        'auth': {
            'requests': int(os.environ.get('RATE_LIMIT_AUTH_REQUESTS', 10)),
            'window': int(os.environ.get('RATE_LIMIT_AUTH_WINDOW', 300))
        },
        'upload': {
            'requests': int(os.environ.get('RATE_LIMIT_UPLOAD_REQUESTS', 5)),
            'window': int(os.environ.get('RATE_LIMIT_UPLOAD_WINDOW', 300))
        },
        'api': {
            'requests': int(os.environ.get('RATE_LIMIT_API_REQUESTS', 100)),
            'window': int(os.environ.get('RATE_LIMIT_API_WINDOW', 3600))
        },
        'default': {
            'requests': int(os.environ.get('RATE_LIMIT_DEFAULT_REQUESTS', 60)),
            'window': int(os.environ.get('RATE_LIMIT_DEFAULT_WINDOW', 3600))
        }
    }

    # Security Headers
    SECURITY_HEADERS = {
        'Strict-Transport-Security': 'max-age=31536000; includeSubDomains',
        'X-Content-Type-Options': 'nosniff',
        'X-Frame-Options': 'DENY',
        'X-XSS-Protection': '1; mode=block',
        'Content-Security-Policy': "default-src 'self'; script-src 'self' 'unsafe-inline'; style-src 'self' 'unsafe-inline'"
    }
    
    @staticmethod
    def validate_required_config():
        """Validate that all required configuration is present"""
        required_vars = ['SECRET_KEY', 'JWT_SECRET_KEY', 'MONGODB_URI']
        missing = [var for var in required_vars if not os.environ.get(var)]
        if missing:
            raise ValueError(f"Missing required environment variables: {', '.join(missing)}")
    
    # Database configuration
    MONGODB_URI = os.environ.get('MONGODB_URI')
    MONGODB_DB = os.environ.get('MONGODB_DB') or 'cricket_analysis'
    REDIS_URL = os.environ.get('REDIS_URL') or 'redis://localhost:6379/0'
    
    # Database security settings
    MONGODB_CONNECT_TIMEOUT = 5000
    MONGODB_SERVER_SELECTION_TIMEOUT = 3000
    MONGODB_MAX_POOL_SIZE = 100
    
    # JWT configuration - More secure settings
    JWT_SECRET_KEY = os.environ.get('JWT_SECRET_KEY')
    JWT_ACCESS_TOKEN_EXPIRES = int(os.environ.get('JWT_ACCESS_TOKEN_EXPIRES', 3600))  # 1 hour default
    JWT_REFRESH_TOKEN_EXPIRES = int(os.environ.get('JWT_REFRESH_TOKEN_EXPIRES', 604800))  # 1 week default
    JWT_ALGORITHM = 'HS256'
    JWT_BLACKLIST_ENABLED = True
    JWT_BLACKLIST_TOKEN_CHECKS = ['access', 'refresh']
    JWT_COOKIE_SECURE = True
    JWT_COOKIE_CSRF_PROTECT = True
    
    # File upload configuration
    UPLOAD_FOLDER = os.environ.get('UPLOAD_FOLDER') or 'uploads'
    MAX_CONTENT_LENGTH = int(os.environ.get('MAX_CONTENT_LENGTH', 16 * 1024 * 1024))  # 16MB
    ALLOWED_EXTENSIONS = os.environ.get('ALLOWED_EXTENSIONS', 'png,jpg,jpeg,gif,mp4,avi,mov').split(',')
    
    # AWS S3 configuration
    AWS_ACCESS_KEY_ID = os.environ.get('AWS_ACCESS_KEY_ID')
    AWS_SECRET_ACCESS_KEY = os.environ.get('AWS_SECRET_ACCESS_KEY')
    AWS_S3_BUCKET = os.environ.get('AWS_S3_BUCKET')
    AWS_S3_REGION = os.environ.get('AWS_S3_REGION', 'us-east-1')
    USE_S3 = os.environ.get('USE_S3', 'False').lower() == 'true'
    
    # AI model configuration
    MODEL_PATH = os.environ.get('MODEL_PATH') or 'models'
    POSE_CONFIDENCE_THRESHOLD = float(os.environ.get('POSE_CONFIDENCE_THRESHOLD', 0.5))
    SHOT_CLASSIFICATION_THRESHOLD = float(os.environ.get('SHOT_CLASSIFICATION_THRESHOLD', 0.7))
    
    # API configuration
    API_RATE_LIMIT = os.environ.get('API_RATE_LIMIT') or '100 per hour'
    CORS_ORIGINS = os.environ.get('CORS_ORIGINS', '*').split(',')
    
    # Logging configuration
    LOG_LEVEL = os.environ.get('LOG_LEVEL', 'INFO')
    LOG_FILE = os.environ.get('LOG_FILE') or 'logs/cricket_analysis.log'
    
    # Security configuration
    BCRYPT_LOG_ROUNDS = 12
    WTF_CSRF_ENABLED = True
    WTF_CSRF_TIME_LIMIT = None
    
    # Pagination
    POSTS_PER_PAGE = 10
    ANALYSES_PER_PAGE = 20
    
    # Celery configuration for asynchronous processing
    CELERY_ENABLED = os.environ.get('CELERY_ENABLED', 'False').lower() == 'true'
    CELERY_BROKER_URL = os.environ.get('REDIS_URL', 'redis://localhost:6379/0')
    CELERY_RESULT_BACKEND = os.environ.get('REDIS_URL', 'redis://localhost:6379/0')
    
    @staticmethod
    def init_app(app):
        pass

class DevelopmentConfig(Config):
    """Development configuration"""
    DEBUG = True
    BCRYPT_LOG_ROUNDS = 4
    WTF_CSRF_ENABLED = False
    # Disable HTTPS enforcement in development
    TESTING = True

class TestingConfig(Config):
    """Testing configuration"""
    TESTING = True
    DEBUG = True
    BCRYPT_LOG_ROUNDS = 4
    WTF_CSRF_ENABLED = False
    MONGODB_URI = os.environ.get('TEST_DATABASE_URL') or 'mongodb://localhost:27017/cricket_analysis_test'
    MONGODB_DB = 'cricket_analysis_test'

class ProductionConfig(Config):
    """Production configuration"""
    DEBUG = False
    
    @classmethod
    def init_app(cls, app):
        Config.init_app(app)
        
        # Log to syslog
        import logging
        from logging.handlers import SysLogHandler
        syslog_handler = SysLogHandler()
        syslog_handler.setLevel(logging.WARNING)
        app.logger.addHandler(syslog_handler)

# Create TestConfig alias for compatibility
TestConfig = TestingConfig

config = {
    'development': DevelopmentConfig,
    'testing': TestingConfig,
    'production': ProductionConfig,
    'default': DevelopmentConfig
}