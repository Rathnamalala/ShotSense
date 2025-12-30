"""
Advanced Monitoring & Logging Service for Cricket Analysis Backend
"""

import logging
import time
import datetime
import json
try:
    import psutil
    PSUTIL_AVAILABLE = True
except ImportError:
    PSUTIL_AVAILABLE = False
    psutil = None
import threading
from typing import Dict, Any, List, Optional, Callable
from collections import defaultdict, deque
from dataclasses import dataclass, asdict
from functools import wraps
from flask import request, g, current_app

logger = logging.getLogger(__name__)


@dataclass
class RequestMetrics:
    """Data class for request metrics"""
    endpoint: str
    method: str
    status_code: int
    response_time: float
    user_id: Optional[str]
    ip_address: str
    user_agent: str
    timestamp: datetime.datetime
    error_message: Optional[str] = None


@dataclass
class SystemMetrics:
    """Data class for system metrics"""
    cpu_percent: float
    memory_percent: float
    memory_used: float
    memory_available: float
    disk_percent: float
    active_connections: int
    timestamp: datetime.datetime


@dataclass
class PerformanceMetrics:
    """Data class for performance metrics"""
    metric_name: str
    value: float
    unit: str
    tags: Dict[str, str]
    timestamp: datetime.datetime


class MonitoringService:
    """Enterprise monitoring and observability service"""
    
    def __init__(self):
        self.request_metrics = deque(maxlen=10000)  # Last 10k requests
        self.system_metrics = deque(maxlen=1440)    # Last 24 hours (1 per minute)
        self.performance_metrics = deque(maxlen=50000)  # Performance events
        self.error_counts = defaultdict(int)
        self.endpoint_stats = defaultdict(lambda: {'count': 0, 'total_time': 0, 'errors': 0})
        self.active_users = set()
        self.alerts = []
        
        # Monitoring configuration
        self.config = {
            'system_metrics_interval': 60,  # seconds
            'alert_thresholds': {
                'cpu_percent': 80,
                'memory_percent': 85,
                'disk_percent': 90,
                'error_rate': 10,  # errors per minute
                'response_time': 5000  # milliseconds
            }
        }
        
        # Start background monitoring
        self._start_background_monitoring()
    
    def record_request_metrics(self, endpoint: str, method: str, status_code: int, 
                             response_time: float, user_id: str = None, 
                             error_message: str = None):
        """Record metrics for an HTTP request"""
        try:
            metrics = RequestMetrics(
                endpoint=endpoint,
                method=method,
                status_code=status_code,
                response_time=response_time,
                user_id=user_id,
                ip_address=getattr(g, 'client_info', {}).get('ip', 'unknown'),
                user_agent=getattr(g, 'client_info', {}).get('user_agent', 'unknown'),
                timestamp=datetime.datetime.utcnow(),
                error_message=error_message
            )
            
            self.request_metrics.append(metrics)
            
            # Update endpoint statistics
            self.endpoint_stats[endpoint]['count'] += 1
            self.endpoint_stats[endpoint]['total_time'] += response_time
            if status_code >= 400:
                self.endpoint_stats[endpoint]['errors'] += 1
                self.error_counts[f"{status_code}"] += 1
            
            # Track active users
            if user_id:
                self.active_users.add(user_id)
            
            # Check for performance alerts
            self._check_performance_alerts(metrics)
            
            logger.debug(f"Recorded request metrics: {endpoint} - {status_code} - {response_time:.2f}ms")
            
        except Exception as e:
            logger.error(f"Error recording request metrics: {e}")
    
    def record_system_metrics(self):
        """Record current system metrics"""
        try:
            if not PSUTIL_AVAILABLE:
                logger.warning("psutil not available, using mock system metrics")
                # Use mock values when psutil is not available
                cpu_percent = 0.0
                memory_percent = 0.0
                memory_used = 0.0
                memory_available = 1.0
                disk_percent = 0.0
                connections = 0
            else:
                # Get system information
                cpu_percent = psutil.cpu_percent(interval=1)
                memory = psutil.virtual_memory()
                disk = psutil.disk_usage('/')
                
                # Count active network connections (approximation)
                connections = len(psutil.net_connections(kind='inet'))
                
                memory_percent = memory.percent
                memory_used = memory.used / (1024**3)  # GB
                memory_available = memory.available / (1024**3)  # GB
                disk_percent = disk.percent
            
            metrics = SystemMetrics(
                cpu_percent=cpu_percent,
                memory_percent=memory_percent,
                memory_used=memory_used,
                memory_available=memory_available,
                disk_percent=disk_percent,
                active_connections=connections,
                timestamp=datetime.datetime.utcnow()
            )
            
            self.system_metrics.append(metrics)
            
            # Check system alerts
            self._check_system_alerts(metrics)
            
            logger.debug(f"Recorded system metrics: CPU {cpu_percent}%, Memory {memory.percent}%")
            
        except Exception as e:
            logger.error(f"Error recording system metrics: {e}")
    
    def record_performance_metric(self, name: str, value: float, unit: str = 'ms', 
                                tags: Dict[str, str] = None):
        """Record a custom performance metric"""
        try:
            metric = PerformanceMetrics(
                metric_name=name,
                value=value,
                unit=unit,
                tags=tags or {},
                timestamp=datetime.datetime.utcnow()
            )
            
            self.performance_metrics.append(metric)
            
            logger.debug(f"Recorded performance metric: {name}={value}{unit}")
            
        except Exception as e:
            logger.error(f"Error recording performance metric: {e}")
    
    def get_dashboard_metrics(self) -> Dict[str, Any]:
        """Get comprehensive metrics for monitoring dashboard"""
        try:
            # Calculate request metrics
            recent_requests = [r for r in self.request_metrics if r.timestamp > datetime.datetime.utcnow() - datetime.timedelta(hours=1)]
            
            total_requests = len(recent_requests)
            error_requests = len([r for r in recent_requests if r.status_code >= 400])
            avg_response_time = sum(r.response_time for r in recent_requests) / max(total_requests, 1)
            
            # Get latest system metrics
            latest_system = self.system_metrics[-1] if self.system_metrics else None
            
            # Calculate endpoint statistics
            endpoint_performance = {}
            for endpoint, stats in self.endpoint_stats.items():
                if stats['count'] > 0:
                    endpoint_performance[endpoint] = {
                        'request_count': stats['count'],
                        'avg_response_time': stats['total_time'] / stats['count'],
                        'error_rate': (stats['errors'] / stats['count']) * 100,
                        'errors': stats['errors']
                    }
            
            # Recent alerts
            recent_alerts = [alert for alert in self.alerts if alert['timestamp'] > datetime.datetime.utcnow() - datetime.timedelta(hours=24)]
            
            return {
                'request_metrics': {
                    'total_requests_hour': total_requests,
                    'error_requests_hour': error_requests,
                    'error_rate': (error_requests / max(total_requests, 1)) * 100,
                    'avg_response_time': round(avg_response_time, 2),
                    'requests_per_minute': round(total_requests / 60, 1)
                },
                'system_metrics': asdict(latest_system) if latest_system else {},
                'endpoint_performance': endpoint_performance,
                'active_users_count': len(self.active_users),
                'alerts': {
                    'active': len([a for a in recent_alerts if not a.get('resolved', False)]),
                    'total_24h': len(recent_alerts),
                    'recent': recent_alerts[-10:]  # Last 10 alerts
                },
                'error_distribution': dict(self.error_counts),
                'generated_at': datetime.datetime.utcnow().isoformat()
            }
            
        except Exception as e:
            logger.error(f"Error generating dashboard metrics: {e}")
            return {'error': str(e)}
    
    def get_request_analytics(self, hours: int = 24) -> Dict[str, Any]:
        """Get detailed request analytics"""
        try:
            cutoff_time = datetime.datetime.utcnow() - datetime.timedelta(hours=hours)
            recent_requests = [r for r in self.request_metrics if r.timestamp > cutoff_time]
            
            # Group by hour
            hourly_stats = defaultdict(lambda: {'requests': 0, 'errors': 0, 'total_time': 0})
            
            for request in recent_requests:
                hour_key = request.timestamp.replace(minute=0, second=0, microsecond=0)
                hourly_stats[hour_key]['requests'] += 1
                hourly_stats[hour_key]['total_time'] += request.response_time
                if request.status_code >= 400:
                    hourly_stats[hour_key]['errors'] += 1
            
            # Convert to time series
            time_series = []
            for hour, stats in sorted(hourly_stats.items()):
                time_series.append({
                    'timestamp': hour.isoformat(),
                    'requests': stats['requests'],
                    'errors': stats['errors'],
                    'avg_response_time': stats['total_time'] / max(stats['requests'], 1),
                    'error_rate': (stats['errors'] / max(stats['requests'], 1)) * 100
                })
            
            # Top endpoints
            endpoint_counts = defaultdict(int)
            for request in recent_requests:
                endpoint_counts[request.endpoint] += 1
            
            top_endpoints = sorted(endpoint_counts.items(), key=lambda x: x[1], reverse=True)[:10]
            
            # User activity
            user_requests = defaultdict(int)
            for request in recent_requests:
                if request.user_id:
                    user_requests[request.user_id] += 1
            
            return {
                'time_series': time_series,
                'total_requests': len(recent_requests),
                'unique_users': len(user_requests),
                'top_endpoints': [{'endpoint': ep, 'count': count} for ep, count in top_endpoints],
                'most_active_users': sorted(user_requests.items(), key=lambda x: x[1], reverse=True)[:10],
                'period_hours': hours
            }
            
        except Exception as e:
            logger.error(f"Error getting request analytics: {e}")
            return {'error': str(e)}
    
    def get_system_health(self) -> Dict[str, Any]:
        """Get comprehensive system health status"""
        try:
            latest_metrics = self.system_metrics[-1] if self.system_metrics else None
            
            if not latest_metrics:
                return {'status': 'unknown', 'message': 'No system metrics available'}
            
            # Determine health status
            health_issues = []
            
            if latest_metrics.cpu_percent > self.config['alert_thresholds']['cpu_percent']:
                health_issues.append(f"High CPU usage: {latest_metrics.cpu_percent:.1f}%")
            
            if latest_metrics.memory_percent > self.config['alert_thresholds']['memory_percent']:
                health_issues.append(f"High memory usage: {latest_metrics.memory_percent:.1f}%")
            
            if latest_metrics.disk_percent > self.config['alert_thresholds']['disk_percent']:
                health_issues.append(f"High disk usage: {latest_metrics.disk_percent:.1f}%")
            
            # Check error rates
            recent_errors = sum(1 for r in self.request_metrics if r.timestamp > datetime.datetime.utcnow() - datetime.timedelta(minutes=5) and r.status_code >= 500)
            if recent_errors > 10:  # More than 10 errors in 5 minutes
                health_issues.append(f"High error rate: {recent_errors} errors in last 5 minutes")
            
            # Determine overall status
            if not health_issues:
                status = 'healthy'
            elif len(health_issues) <= 2:
                status = 'warning'
            else:
                status = 'critical'
            
            return {
                'status': status,
                'issues': health_issues,
                'system_metrics': asdict(latest_metrics),
                'recommendations': self._get_health_recommendations(latest_metrics),
                'last_check': datetime.datetime.utcnow().isoformat()
            }
            
        except Exception as e:
            logger.error(f"Error getting system health: {e}")
            return {'status': 'error', 'error': str(e)}
    
    def _check_performance_alerts(self, metrics: RequestMetrics):
        """Check if request metrics trigger any alerts"""
        try:
            # High response time alert
            if metrics.response_time > self.config['alert_thresholds']['response_time']:
                self._create_alert(
                    'high_response_time',
                    f"High response time: {metrics.response_time:.0f}ms for {metrics.endpoint}",
                    'warning',
                    {
                        'endpoint': metrics.endpoint,
                        'response_time': metrics.response_time,
                        'user_id': metrics.user_id
                    }
                )
            
            # Error alert
            if metrics.status_code >= 500:
                self._create_alert(
                    'server_error',
                    f"Server error {metrics.status_code} on {metrics.endpoint}: {metrics.error_message}",
                    'error',
                    {
                        'endpoint': metrics.endpoint,
                        'status_code': metrics.status_code,
                        'error_message': metrics.error_message
                    }
                )
            
        except Exception as e:
            logger.error(f"Error checking performance alerts: {e}")
    
    def _check_system_alerts(self, metrics: SystemMetrics):
        """Check if system metrics trigger any alerts"""
        try:
            thresholds = self.config['alert_thresholds']
            
            if metrics.cpu_percent > thresholds['cpu_percent']:
                self._create_alert(
                    'high_cpu',
                    f"High CPU usage: {metrics.cpu_percent:.1f}%",
                    'warning',
                    {'cpu_percent': metrics.cpu_percent}
                )
            
            if metrics.memory_percent > thresholds['memory_percent']:
                self._create_alert(
                    'high_memory',
                    f"High memory usage: {metrics.memory_percent:.1f}%",
                    'warning',
                    {'memory_percent': metrics.memory_percent}
                )
            
            if metrics.disk_percent > thresholds['disk_percent']:
                self._create_alert(
                    'high_disk',
                    f"High disk usage: {metrics.disk_percent:.1f}%",
                    'critical',
                    {'disk_percent': metrics.disk_percent}
                )
            
        except Exception as e:
            logger.error(f"Error checking system alerts: {e}")
    
    def _create_alert(self, alert_type: str, message: str, severity: str, metadata: Dict[str, Any]):
        """Create and store an alert"""
        try:
            alert = {
                'id': f"{alert_type}_{int(time.time())}",
                'type': alert_type,
                'message': message,
                'severity': severity,
                'metadata': metadata,
                'timestamp': datetime.datetime.utcnow(),
                'resolved': False
            }
            
            self.alerts.append(alert)
            
            # Log alert
            log_level = logging.ERROR if severity == 'critical' else logging.WARNING
            logger.log(log_level, f"ALERT: {message}")
            
            # Keep only recent alerts
            cutoff = datetime.datetime.utcnow() - datetime.timedelta(days=7)
            self.alerts = [a for a in self.alerts if a['timestamp'] > cutoff]
            
        except Exception as e:
            logger.error(f"Error creating alert: {e}")
    
    def _get_health_recommendations(self, metrics: SystemMetrics) -> List[str]:
        """Get health improvement recommendations"""
        recommendations = []
        
        if metrics.cpu_percent > 70:
            recommendations.append("Consider optimizing CPU-intensive operations or scaling up")
        
        if metrics.memory_percent > 80:
            recommendations.append("Monitor memory usage and consider garbage collection optimization")
        
        if metrics.disk_percent > 80:
            recommendations.append("Clean up old files or expand disk space")
        
        if metrics.active_connections > 1000:
            recommendations.append("Monitor connection pooling and consider connection limits")
        
        return recommendations
    
    def _start_background_monitoring(self):
        """Start background threads for system monitoring"""
        try:
            def system_monitor():
                while True:
                    try:
                        self.record_system_metrics()
                        time.sleep(self.config['system_metrics_interval'])
                    except Exception as e:
                        logger.error(f"Error in system monitoring thread: {e}")
                        time.sleep(60)  # Wait before retrying
            
            # Start system monitoring thread
            monitor_thread = threading.Thread(target=system_monitor, daemon=True)
            monitor_thread.start()
            
            logger.info("Background monitoring started")
            
        except Exception as e:
            logger.error(f"Error starting background monitoring: {e}")


# Request monitoring decorator
def monitor_request(func: Callable) -> Callable:
    """Decorator to monitor request metrics"""
    @wraps(func)
    def wrapper(*args, **kwargs):
        start_time = time.time()
        error_message = None
        status_code = 200
        
        try:
            # Execute the function
            result = func(*args, **kwargs)
            
            # Extract status code from response
            if isinstance(result, tuple) and len(result) >= 2:
                status_code = result[1]
            
            return result
            
        except Exception as e:
            error_message = str(e)
            status_code = 500
            raise
            
        finally:
            # Record metrics
            response_time = (time.time() - start_time) * 1000  # Convert to milliseconds
            
            endpoint = getattr(request, 'endpoint', 'unknown')
            method = getattr(request, 'method', 'unknown')
            user_id = getattr(g, 'current_user_id', None)
            
            monitoring_service.record_request_metrics(
                endpoint=endpoint,
                method=method,
                status_code=status_code,
                response_time=response_time,
                user_id=user_id,
                error_message=error_message
            )
    
    return wrapper


# Performance monitoring context manager
class PerformanceMonitor:
    """Context manager for monitoring performance of code blocks"""
    
    def __init__(self, operation_name: str, tags: Dict[str, str] = None):
        self.operation_name = operation_name
        self.tags = tags or {}
        self.start_time = None
    
    def __enter__(self):
        self.start_time = time.time()
        return self
    
    def __exit__(self, exc_type, exc_val, exc_tb):
        if self.start_time:
            duration = (time.time() - self.start_time) * 1000  # milliseconds
            
            # Add error tag if exception occurred
            if exc_type:
                self.tags['error'] = True
                self.tags['error_type'] = exc_type.__name__
            
            monitoring_service.record_performance_metric(
                name=self.operation_name,
                value=duration,
                unit='ms',
                tags=self.tags
            )


# Global monitoring service instance
monitoring_service = MonitoringService()