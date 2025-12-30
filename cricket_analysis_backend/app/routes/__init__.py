"""
Routes Package
"""

# Import blueprints to ensure they are registered
from .auth import auth_bp
from .user import user_bp
from .analysis import analysis_bp
from .analytics import analytics_bp
from .shots import shots_bp

__all__ = ['auth_bp', 'user_bp', 'analysis_bp', 'analytics_bp', 'shots_bp']