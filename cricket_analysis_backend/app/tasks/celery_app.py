"""
Celery Application Configuration
"""

from celery import Celery
from flask import Flask
import os


def create_celery_app(app: Flask = None) -> Celery:
    """Create and configure Celery app"""
    
    celery = Celery(
        'cricket_analysis',
        broker=os.environ.get('REDIS_URL', 'redis://localhost:6379/0'),
        backend=os.environ.get('REDIS_URL', 'redis://localhost:6379/0'),
        include=['app.tasks.analysis_tasks']
    )
    
    # Celery configuration
    celery.conf.update(
        task_serializer='json',
        accept_content=['json'],
        result_serializer='json',
        timezone='UTC',
        enable_utc=True,
        task_track_started=True,
        task_time_limit=30 * 60,  # 30 minutes
        task_soft_time_limit=25 * 60,  # 25 minutes
        worker_prefetch_multiplier=1,
        worker_max_tasks_per_child=1000,
        result_expires=3600,  # 1 hour
        
        # Security settings
        worker_hijack_root_logger=False,
        worker_log_color=False,
        task_reject_on_worker_lost=True,
        task_acks_late=True,
        
        # Task routing
        task_routes={
            'app.tasks.analysis_tasks.process_analysis_async': {'queue': 'analysis'},
            'app.tasks.analysis_tasks.cleanup_old_analyses': {'queue': 'maintenance'},
            'app.tasks.analysis_tasks.generate_reports': {'queue': 'reports'},
        },
        
        # Default queue configuration
        task_default_queue='default',
        task_default_exchange='default',
        task_default_exchange_type='direct',
        task_default_routing_key='default'
    )
    
    # Update task base classes to work with Flask context
    class ContextTask(celery.Task):
        """Make celery tasks work with Flask app context."""
        def __call__(self, *args, **kwargs):
            if app:
                with app.app_context():
                    return self.run(*args, **kwargs)
            return self.run(*args, **kwargs)
    
    celery.Task = ContextTask
    
    if app:
        # Initialize Celery with Flask app context
        celery.conf.update(app.config)
        
        # Set up Flask app context for tasks
        @celery.task(bind=True)
        def flask_context_task(self, *args, **kwargs):
            with app.app_context():
                return self.run(*args, **kwargs)
    
    return celery