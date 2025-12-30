"""
Authentication Tests
"""

import pytest
from app.services.auth_service import AuthService

class TestAuthService:
    """Test authentication service"""
    
    def test_register_user_success(self, db):
        """Test successful user registration"""
        user_data = {
            'email': 'newuser@example.com',
            'username': 'newuser',
            'password': 'securepassword123',
            'first_name': 'New',
            'last_name': 'User'
        }
        
        success, message, user = AuthService.register_user(user_data)
        
        assert success is True
        assert 'successfully' in message.lower()
        assert user is not None
        assert user['email'] == 'newuser@example.com'
    
    def test_register_user_duplicate_email(self, db, test_user):
        """Test registration with duplicate email"""
        user_data = {
            'email': 'test@example.com',  # Already exists
            'username': 'anotheruser',
            'password': 'securepassword123',
            'first_name': 'Another',
            'last_name': 'User'
        }
        
        success, message, user = AuthService.register_user(user_data)
        
        assert success is False
        assert 'already exists' in message.lower()
        assert user is None
    
    def test_authenticate_user_success(self, db, test_user):
        """Test successful authentication"""
        success, message, user_data = AuthService.authenticate_user(
            'test@example.com', 
            'testpassword123'
        )
        
        assert success is True
        assert 'successful' in message.lower()
        assert user_data is not None
        assert 'access_token' in user_data
    
    def test_authenticate_user_invalid_credentials(self, db, test_user):
        """Test authentication with invalid credentials"""
        success, message, user_data = AuthService.authenticate_user(
            'test@example.com', 
            'wrongpassword'
        )
        
        assert success is False
        assert 'invalid' in message.lower()
        assert user_data is None

class TestAuthRoutes:
    """Test authentication routes"""
    
    def test_register_endpoint(self, client, db):
        """Test registration endpoint"""
        response = client.post('/api/auth/register', json={
            'email': 'api@example.com',
            'username': 'apiuser',
            'password': 'securepassword123',
            'first_name': 'API',
            'last_name': 'User'
        })
        
        assert response.status_code == 201
        data = response.get_json()
        assert data['success'] is True
        assert 'user' in data
    
    def test_login_endpoint(self, client, db, test_user):
        """Test login endpoint"""
        response = client.post('/api/auth/login', json={
            'email': 'test@example.com',
            'password': 'testpassword123'
        })
        
        assert response.status_code == 200
        data = response.get_json()
        assert data['success'] is True
        assert 'user' in data
        assert 'access_token' in data['user']
    
    def test_protected_route_without_auth(self, client, db):
        """Test protected route without authentication"""
        response = client.get('/api/auth/profile')
        
        assert response.status_code == 401
        data = response.get_json()
        assert data['success'] is False
    
    def test_protected_route_with_auth(self, client, db, auth_headers):
        """Test protected route with authentication"""
        response = client.get('/api/auth/profile', headers=auth_headers)
        
        assert response.status_code == 200
        data = response.get_json()
        assert data['success'] is True
        assert 'profile' in data