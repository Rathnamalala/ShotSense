"""
Database Security and Optimization Utilities
"""

import logging
from typing import Dict, Any, List, Optional
from mongoengine import connect, connection
from pymongo import MongoClient
from pymongo.errors import ServerSelectionTimeoutError, OperationFailure
from flask import current_app

logger = logging.getLogger(__name__)


class DatabaseSecurity:
    """Database security and optimization utilities"""
    
    @staticmethod
    def setup_secure_connection(app) -> bool:
        """Setup secure MongoDB connection with proper authentication and SSL"""
        try:
            # Get configuration
            mongodb_uri = app.config.get('MONGODB_URI')
            if not mongodb_uri:
                logger.error("MONGODB_URI not configured")
                return False
            
            # Connection parameters for security
            connection_params = {
                'host': mongodb_uri,
                'connect': False,  # Connect lazily for better error handling
                'serverSelectionTimeoutMS': app.config.get('MONGODB_SERVER_SELECTION_TIMEOUT', 3000),
                'connectTimeoutMS': app.config.get('MONGODB_CONNECT_TIMEOUT', 5000),
                'socketTimeoutMS': 20000,
                'maxPoolSize': app.config.get('MONGODB_MAX_POOL_SIZE', 100),
                'minPoolSize': 5,
                'maxIdleTimeMS': 300000,  # 5 minutes
                'waitQueueTimeoutMS': 10000,
                
                # Security settings
                'authSource': 'admin',  # Default auth database
                'retryWrites': True,
                'readPreference': 'primary',
                'readConcern': 'majority',
                'writeConcern': {'w': 'majority', 'j': True},
                
                # SSL/TLS settings (if using MongoDB Atlas or SSL-enabled instance)
                'tls': True if 'ssl=true' in mongodb_uri.lower() else False,
                'tlsAllowInvalidCertificates': False,  # Production should be False
                'tlsAllowInvalidHostnames': False,    # Production should be False
            }
            
            # Remove None values
            connection_params = {k: v for k, v in connection_params.items() if v is not None}
            
            # Connect to MongoDB
            connect(**connection_params)
            
            # Test connection
            client = connection.get_connection()
            client.admin.command('ping')
            
            logger.info("Secure MongoDB connection established")
            return True
            
        except ServerSelectionTimeoutError:
            logger.error("MongoDB server selection timeout - check connection string and network")
            return False
        except OperationFailure as e:
            logger.error(f"MongoDB authentication failed: {e}")
            return False
        except Exception as e:
            logger.error(f"MongoDB connection error: {e}")
            return False
    
    @staticmethod
    def create_security_indexes() -> bool:
        """Create security-focused database indexes"""
        try:
            from app.models.user import User
            from app.models.analysis import Analysis
            from app.models.feedback import Feedback
            
            # User collection security indexes
            User.ensure_indexes()
            
            # Analysis collection performance indexes
            Analysis.ensure_indexes()
            
            # Feedback collection indexes
            Feedback.ensure_indexes()
            
            # Additional security indexes
            client = connection.get_connection()
            db = client[current_app.config.get('MONGODB_DB', 'cricket_analysis')]
            
            # Index for audit trail (if we add audit logging)
            try:
                db.audit_logs.create_index([
                    ('timestamp', -1),
                    ('user_id', 1),
                    ('action', 1)
                ])
            except:
                pass  # Collection might not exist yet
            
            # Index for session management (if we implement session storage)
            try:
                db.user_sessions.create_index([
                    ('user_id', 1),
                    ('expires_at', 1)
                ])
                # TTL index for automatic session cleanup
                db.user_sessions.create_index([('expires_at', 1)], expireAfterSeconds=0)
            except:
                pass
            
            logger.info("Database security indexes created successfully")
            return True
            
        except Exception as e:
            logger.error(f"Error creating security indexes: {e}")
            return False
    
    @staticmethod
    def setup_connection_monitoring() -> bool:
        """Setup database connection monitoring"""
        try:
            # Register connection monitoring events
            from pymongo import monitoring
            
            class ConnectionMonitor(monitoring.CommandListener):
                def started(self, event):
                    if event.command_name in ['find', 'insert', 'update', 'delete']:
                        logger.debug(f"DB Command started: {event.command_name}")
                
                def succeeded(self, event):
                    if event.duration_micros > 100000:  # Log slow queries (>100ms)
                        logger.warning(f"Slow query detected: {event.command_name} took {event.duration_micros/1000}ms")
                
                def failed(self, event):
                    logger.error(f"DB Command failed: {event.command_name} - {event.failure}")
            
            monitoring.register(ConnectionMonitor())
            logger.info("Database monitoring enabled")
            return True
            
        except Exception as e:
            logger.error(f"Error setting up database monitoring: {e}")
            return False
    
    @staticmethod
    def validate_database_permissions() -> Dict[str, Any]:
        """Validate database user permissions"""
        try:
            client = connection.get_connection()
            db = client[current_app.config.get('MONGODB_DB', 'cricket_analysis')]
            
            # Test various operations to check permissions
            permissions = {
                'read': False,
                'write': False,
                'create_index': False,
                'admin_commands': False
            }
            
            # Test read permission
            try:
                db.test_collection.find_one()
                permissions['read'] = True
            except OperationFailure:
                pass
            
            # Test write permission
            try:
                db.test_collection.insert_one({'test': True})
                db.test_collection.delete_one({'test': True})
                permissions['write'] = True
            except OperationFailure:
                pass
            
            # Test index creation
            try:
                db.test_collection.create_index([('test', 1)])
                permissions['create_index'] = True
            except OperationFailure:
                pass
            
            # Test admin commands
            try:
                client.admin.command('ping')
                permissions['admin_commands'] = True
            except OperationFailure:
                pass
            
            logger.info(f"Database permissions validated: {permissions}")
            return permissions
            
        except Exception as e:
            logger.error(f"Error validating database permissions: {e}")
            return {}
    
    @staticmethod
    def setup_query_timeout_protection() -> bool:
        """Setup query timeout protection"""
        try:
            # This is handled at the connection level in setup_secure_connection
            # Additional query-specific timeouts can be set per operation
            logger.info("Query timeout protection configured")
            return True
        except Exception as e:
            logger.error(f"Error setting up query timeout protection: {e}")
            return False
    
    @staticmethod
    def get_database_stats() -> Dict[str, Any]:
        """Get database statistics for monitoring"""
        try:
            client = connection.get_connection()
            db = client[current_app.config.get('MONGODB_DB', 'cricket_analysis')]
            
            # Database stats
            db_stats = db.command('dbstats')
            
            # Collection stats
            collection_stats = {}
            for collection_name in ['users', 'analyses', 'feedbacks', 'shots']:
                try:
                    stats = db.command('collstats', collection_name)
                    collection_stats[collection_name] = {
                        'count': stats.get('count', 0),
                        'size': stats.get('size', 0),
                        'avgObjSize': stats.get('avgObjSize', 0),
                        'storageSize': stats.get('storageSize', 0),
                        'indexes': stats.get('nindexes', 0)
                    }
                except:
                    collection_stats[collection_name] = {'error': 'Stats unavailable'}
            
            return {
                'database': {
                    'collections': db_stats.get('collections', 0),
                    'dataSize': db_stats.get('dataSize', 0),
                    'storageSize': db_stats.get('storageSize', 0),
                    'indexes': db_stats.get('indexes', 0),
                    'indexSize': db_stats.get('indexSize', 0)
                },
                'collections': collection_stats
            }
            
        except Exception as e:
            logger.error(f"Error getting database stats: {e}")
            return {'error': str(e)}
    
    @staticmethod
    def cleanup_old_data(days: int = 90) -> Dict[str, Any]:
        """Cleanup old data based on retention policy"""
        try:
            import datetime
            from app.models.analysis import Analysis
            
            cutoff_date = datetime.datetime.utcnow() - datetime.timedelta(days=days)
            
            # Find old failed analyses
            old_failed = Analysis.objects(
                status='failed',
                created_at__lt=cutoff_date
            ).count()
            
            # Delete old failed analyses (in production, this should be done carefully)
            if current_app.config.get('AUTO_CLEANUP_ENABLED', False):
                deleted = Analysis.objects(
                    status='failed',
                    created_at__lt=cutoff_date
                ).delete()
                
                logger.info(f"Cleaned up {deleted} old failed analyses")
                return {
                    'cleaned_up': deleted,
                    'cutoff_date': cutoff_date.isoformat()
                }
            else:
                return {
                    'would_cleanup': old_failed,
                    'cutoff_date': cutoff_date.isoformat(),
                    'note': 'Auto cleanup disabled'
                }
                
        except Exception as e:
            logger.error(f"Error during data cleanup: {e}")
            return {'error': str(e)}