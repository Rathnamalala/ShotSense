"""
Cricket Analysis Backend Application Factory
"""

import os
import logging
from datetime import timedelta
from flask import Flask
from flask_cors import CORS
from flask_jwt_extended import JWTManager
from flask_limiter import Limiter
from flask_limiter.util import get_remote_address
from mongoengine import connect

def create_app(config_name=None):
    """Application factory pattern"""
    app = Flask(__name__)
    
    # Configuration
    from app.config import Config, DevelopmentConfig, ProductionConfig, TestConfig
    
    if config_name == 'production':
        app.config.from_object(ProductionConfig)
    elif config_name == 'testing':
        app.config.from_object(TestConfig)
    else:
        app.config.from_object(DevelopmentConfig)
    
    # Validate required configuration
    try:
        Config.validate_required_config()
    except ValueError as e:
        app.logger.error(f"Configuration validation failed: {e}")
        # In development, continue with warnings
        if not app.config.get('TESTING'):
            app.logger.warning("Continuing with incomplete configuration for development")
    
    # Initialize extensions
    setup_extensions(app)
    
    # Register blueprints
    register_blueprints(app)
    
    # Setup security middleware
    setup_security_middleware(app)
    
    # Setup error handlers
    setup_error_handlers(app)
    
    # Setup logging
    setup_logging(app)
    
    # Create upload directories
    ensure_directories(app)
    
    return app

def setup_extensions(app):
    """Initialize Flask extensions"""
    # Secure CORS Configuration
    cors_origins = app.config.get('CORS_ORIGINS', [
        'http://localhost:3000',
        'http://127.0.0.1:3000',
        'http://localhost:5173',  # Vite default port
        'http://localhost:5174',  # Alternative Vite port
        'http://localhost:5175',  # Alternative Vite port
        'http://127.0.0.1:5173',
        'http://127.0.0.1:5174',
        'http://127.0.0.1:5175'
    ])
    
    # Ensure cors_origins is a list
    if isinstance(cors_origins, str):
        cors_origins = cors_origins.split(',')
    
    # Clean and remove wildcard in production
    cors_origins = [origin.strip() for origin in cors_origins]
    if app.config.get('ENV') == 'production':
        cors_origins = [origin for origin in cors_origins if origin != '*']
    
    CORS(app, resources={
        r"/api/*": {
            "origins": cors_origins,
            "methods": ["GET", "POST", "PUT", "DELETE", "OPTIONS"],
            "allow_headers": [
                "Content-Type", 
                "Authorization", 
                "X-Requested-With",
                "X-CSRF-Token"
            ],
            "expose_headers": ["X-Total-Count", "X-Rate-Limit-Remaining"],
            "supports_credentials": True,
            "max_age": 86400  # 24 hours preflight cache
        }
    })
    
    # JWT
    jwt = JWTManager(app)
    app.config['JWT_ACCESS_TOKEN_EXPIRES'] = timedelta(
        seconds=int(app.config.get('JWT_ACCESS_TOKEN_EXPIRES', 86400))
    )
    
    # Rate limiting DISABLED for development
    # try:
    #     # Use Redis for rate limiting if available
    #     redis_url = app.config.get('REDIS_URL', 'redis://localhost:6379/1')
    #     limiter = Limiter(
    #         key_func=get_remote_address,
    #         default_limits=[app.config.get('API_RATE_LIMIT', '100 per hour')],
    #         storage_uri=redis_url
    #     )
    #     limiter.init_app(app)
    #     app.limiter = limiter
    #     app.logger.info("Rate limiting configured with Redis backend")
    # except Exception as e:
    #     # Fallback to in-memory rate limiting
    #     limiter = Limiter(
    #         key_func=get_remote_address,
    #         default_limits=[app.config.get('API_RATE_LIMIT', '100 per hour')]
    #     )
    #     limiter.init_app(app)
    #     app.limiter = limiter
    #     app.logger.warning(f"Rate limiting fallback to memory backend: {e}")
    
    app.logger.info("Rate limiting DISABLED for development")
    
    # MongoDB connection with retry logic
    try:
        from mongoengine import connect, disconnect
        
        # Disconnect any existing connections
        disconnect()
        
        # Connect with proper configuration
        connect(
            db=app.config.get('MONGODB_DB', 'cricket_analysis'),
            host=app.config.get('MONGODB_URI', 'mongodb://localhost:27017/cricket_analysis'),
            serverSelectionTimeoutMS=app.config.get('MONGODB_SERVER_SELECTION_TIMEOUT', 3000),
            connectTimeoutMS=app.config.get('MONGODB_CONNECT_TIMEOUT', 5000),
            maxPoolSize=app.config.get('MONGODB_MAX_POOL_SIZE', 100),
            retryWrites=True,
            w='majority'
        )
        
        # Test the connection
        from mongoengine.connection import get_db
        db = get_db()
        db.command('ping')
        
        app.logger.info("Connected to MongoDB successfully")
    except Exception as e:
        app.logger.error(f"Failed to connect to MongoDB: {e}")
        # Don't fail startup, but log the error
        app.logger.warning("Application starting without MongoDB connection")

def register_blueprints(app):
    """Register application blueprints"""
    from app.routes.auth import auth_bp
    from app.routes.user import user_bp
    from app.routes.analysis import analysis_bp
    from app.routes.analytics import analytics_bp
    from app.routes.shots import shots_bp
    from app.routes.health import health_bp
    from app.routes.secure_media import secure_media_bp
    from app.routes.monitoring import monitoring_bp
    
    app.register_blueprint(auth_bp, url_prefix='/api/auth')
    app.register_blueprint(user_bp, url_prefix='/api/users')
    app.register_blueprint(analysis_bp, url_prefix='/api/analysis')
    app.register_blueprint(analytics_bp, url_prefix='/api/analytics')
    app.register_blueprint(shots_bp, url_prefix='/api/shots')
    app.register_blueprint(health_bp, url_prefix='/api')
    app.register_blueprint(secure_media_bp, url_prefix='/api/secure-media')
    app.register_blueprint(monitoring_bp, url_prefix='/api/monitoring')

def setup_security_middleware(app):
    """Setup security middleware"""
    try:
        from app.middleware.security_middleware import SecurityMiddleware
        security_middleware = SecurityMiddleware()
        security_middleware.init_app(app)
        app.logger.info("Security middleware enabled")
    except ImportError:
        app.logger.warning("Security middleware not available")
    except Exception as e:
        app.logger.error(f"Failed to setup security middleware: {e}")
        if not app.config.get('DEBUG'):
            raise

def setup_error_handlers(app):
    """Setup global error handlers"""
    from app.utils.error_handlers import register_error_handlers
    register_error_handlers(app)

def setup_logging(app):
    """Setup application logging"""
    if not app.debug:
        log_file = app.config.get('LOG_FILE', 'logs/cricket_analysis.log')
        os.makedirs(os.path.dirname(log_file), exist_ok=True)
        
        file_handler = logging.FileHandler(log_file)
        file_handler.setFormatter(logging.Formatter(
            '%(asctime)s %(levelname)s: %(message)s [in %(pathname)s:%(lineno)d]'
        ))
        file_handler.setLevel(logging.INFO)
        app.logger.addHandler(file_handler)
        app.logger.setLevel(logging.INFO)
        app.logger.info('Cricket Analysis Backend startup')

def ensure_directories(app):
    """Ensure required directories exist"""
    directories = [
        app.config.get('UPLOAD_FOLDER', 'uploads'),
        'logs',
        'models'
    ]
    for directory in directories:
        os.makedirs(directory, exist_ok=True)