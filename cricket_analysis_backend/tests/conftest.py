"""
Test Configuration and Fixtures
"""

import pytest
import tempfile
import os
from mongoengine import connect, disconnect
from app import create_app
from app.models.user import User
from app.models.analysis import Analysis

@pytest.fixture(scope='session')
def app():
    """Create application for testing"""
    # Create temporary database
    app = create_app('testing')
    
    with app.app_context():
        yield app

@pytest.fixture(scope='session')
def client(app):
    """Create test client"""
    return app.test_client()

@pytest.fixture(scope='function')
def db():
    """Setup test database"""
    # Connect to test database
    connect('cricket_analysis_test', host='mongomock://localhost')
    yield
    # Cleanup
    disconnect()

@pytest.fixture
def test_user(db):
    """Create test user"""
    user = User(
        email='test@example.com',
        username='testuser',
        first_name='Test',
        last_name='User'
    )
    user.set_password('testpassword123')
    user.save()
    return user

@pytest.fixture
def auth_headers(client, test_user):
    """Get authentication headers for test user"""
    response = client.post('/api/auth/login', json={
        'email': 'test@example.com',
        'password': 'testpassword123'
    })
    
    token = response.json['user']['access_token']
    return {'Authorization': f'Bearer {token}'}

@pytest.fixture
def sample_image():
    """Create sample image file for testing"""
    # Create a small test image
    import io
    from PIL import Image
    
    img = Image.new('RGB', (100, 100), color='red')
    img_bytes = io.BytesIO()
    img.save(img_bytes, format='JPEG')
    img_bytes.seek(0)
    
    return img_bytes