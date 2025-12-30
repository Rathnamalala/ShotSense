"""
Monitoring and Observability API Routes
"""

import logging
from flask import Blueprint, request, jsonify
from app.middleware.auth_middleware import jwt_required_with_user
from app.middleware.security_middleware import rate_limit_by_ip
from app.services.monitoring_service import monitoring_service
from app.services.caching_service import cache_manager

logger = logging.getLogger(__name__)

monitoring_bp = Blueprint('monitoring', __name__)


@monitoring_bp.route('/health', methods=['GET'])
def health_check():
    """Basic health check endpoint - no authentication required"""
    try:
        health = monitoring_service.get_system_health()
        
        # Return appropriate HTTP status based on health
        if health['status'] == 'healthy':
            status_code = 200
        elif health['status'] == 'warning':
            status_code = 200  # Still operational
        elif health['status'] == 'critical':
            status_code = 503  # Service unavailable
        else:
            status_code = 500  # Unknown status
        
        return jsonify({
            'success': True,
            'health': health
        }), status_code
        
    except Exception as e:
        logger.error(f"Health check error: {e}")
        return jsonify({
            'success': False,
            'error': 'Health check failed',
            'message': str(e)
        }), 500


@monitoring_bp.route('/metrics', methods=['GET'])
@jwt_required_with_user(role='admin')  # Admin only
# @rate_limit_by_ip(max_requests=60, window=3600)  # 60 requests per hour  # DISABLED for development
def get_metrics(current_user):
    """Get comprehensive system metrics"""
    try:
        metrics = monitoring_service.get_dashboard_metrics()
        
        return jsonify({
            'success': True,
            'metrics': metrics
        }), 200
        
    except Exception as e:
        logger.error(f"Error getting metrics: {e}")
        return jsonify({
            'success': False,
            'error': 'Metrics error',
            'message': 'Failed to retrieve metrics'
        }), 500


@monitoring_bp.route('/metrics/requests', methods=['GET'])
@jwt_required_with_user(role='admin')  # Admin only
# @rate_limit_by_ip(max_requests=30, window=3600)  # 30 requests per hour  # DISABLED for development
def get_request_analytics(current_user):
    """Get detailed request analytics"""
    try:
        # Get query parameters
        hours = min(int(request.args.get('hours', 24)), 168)  # Max 7 days
        
        analytics = monitoring_service.get_request_analytics(hours)
        
        return jsonify({
            'success': True,
            'analytics': analytics
        }), 200
        
    except Exception as e:
        logger.error(f"Error getting request analytics: {e}")
        return jsonify({
            'success': False,
            'error': 'Analytics error',
            'message': 'Failed to retrieve request analytics'
        }), 500


@monitoring_bp.route('/cache/stats', methods=['GET'])
@jwt_required_with_user(role='admin')  # Admin only
def get_cache_stats(current_user):
    """Get cache performance statistics"""
    try:
        cache_health = cache_manager.get_cache_health()
        
        return jsonify({
            'success': True,
            'cache': cache_health
        }), 200
        
    except Exception as e:
        logger.error(f"Error getting cache stats: {e}")
        return jsonify({
            'success': False,
            'error': 'Cache stats error',
            'message': 'Failed to retrieve cache statistics'
        }), 500


@monitoring_bp.route('/cache/clear', methods=['POST'])
@jwt_required_with_user(role='admin')  # Admin only
# @rate_limit_by_ip(max_requests=10, window=3600)  # 10 cache clears per hour  # DISABLED for development
def clear_cache(current_user):
    """Clear application cache"""
    try:
        data = request.get_json() or {}
        pattern = data.get('pattern', '*')
        
        # Validate pattern to prevent abuse
        allowed_patterns = ['user:*', 'analytics:*', 'cache:*', '*']
        if pattern not in allowed_patterns:
            return jsonify({
                'success': False,
                'error': 'Invalid pattern',
                'message': f'Pattern must be one of: {", ".join(allowed_patterns)}'
            }), 400
        
        # Clear cache
        if pattern == '*':
            # Clear all analytics cache
            cache_manager.clear_analytics_cache()
            deleted_count = "all analytics"
        else:
            deleted_count = cache_manager.caching_service.clear_pattern(pattern)
        
        logger.info(f"Cache cleared by admin {current_user.username}: pattern={pattern}")
        
        return jsonify({
            'success': True,
            'message': f'Cache cleared: {deleted_count} entries',
            'pattern': pattern
        }), 200
        
    except Exception as e:
        logger.error(f"Error clearing cache: {e}")
        return jsonify({
            'success': False,
            'error': 'Cache clear error',
            'message': 'Failed to clear cache'
        }), 500


@monitoring_bp.route('/alerts', methods=['GET'])
@jwt_required_with_user(role='admin')  # Admin only
def get_alerts(current_user):
    """Get system alerts"""
    try:
        # Get recent alerts
        import datetime
        
        cutoff_hours = int(request.args.get('hours', 24))
        cutoff_time = datetime.datetime.utcnow() - datetime.timedelta(hours=cutoff_hours)
        
        recent_alerts = [
            {
                'id': alert['id'],
                'type': alert['type'],
                'message': alert['message'],
                'severity': alert['severity'],
                'timestamp': alert['timestamp'].isoformat(),
                'resolved': alert.get('resolved', False),
                'metadata': alert.get('metadata', {})
            }
            for alert in monitoring_service.alerts
            if alert['timestamp'] > cutoff_time
        ]
        
        # Sort by timestamp (newest first)
        recent_alerts.sort(key=lambda x: x['timestamp'], reverse=True)
        
        # Summary statistics
        alert_stats = {
            'total': len(recent_alerts),
            'unresolved': len([a for a in recent_alerts if not a['resolved']]),
            'by_severity': {},
            'by_type': {}
        }
        
        for alert in recent_alerts:
            severity = alert['severity']
            alert_type = alert['type']
            
            alert_stats['by_severity'][severity] = alert_stats['by_severity'].get(severity, 0) + 1
            alert_stats['by_type'][alert_type] = alert_stats['by_type'].get(alert_type, 0) + 1
        
        return jsonify({
            'success': True,
            'alerts': recent_alerts,
            'stats': alert_stats,
            'period_hours': cutoff_hours
        }), 200
        
    except Exception as e:
        logger.error(f"Error getting alerts: {e}")
        return jsonify({
            'success': False,
            'error': 'Alerts error',
            'message': 'Failed to retrieve alerts'
        }), 500


@monitoring_bp.route('/performance', methods=['GET'])
@jwt_required_with_user(role='admin')  # Admin only
def get_performance_metrics(current_user):
    """Get performance metrics"""
    try:
        # Get recent performance metrics
        import datetime
        
        hours = min(int(request.args.get('hours', 1)), 24)  # Max 24 hours
        cutoff_time = datetime.datetime.utcnow() - datetime.timedelta(hours=hours)
        
        recent_metrics = [
            {
                'name': metric.metric_name,
                'value': metric.value,
                'unit': metric.unit,
                'tags': metric.tags,
                'timestamp': metric.timestamp.isoformat()
            }
            for metric in monitoring_service.performance_metrics
            if metric.timestamp > cutoff_time
        ]
        
        # Group by metric name for analysis
        metrics_by_name = {}
        for metric in recent_metrics:
            name = metric['name']
            if name not in metrics_by_name:
                metrics_by_name[name] = []
            metrics_by_name[name].append(metric)
        
        # Calculate statistics for each metric
        metric_stats = {}
        for name, metrics in metrics_by_name.items():
            values = [m['value'] for m in metrics]
            if values:
                metric_stats[name] = {
                    'count': len(values),
                    'min': min(values),
                    'max': max(values),
                    'avg': sum(values) / len(values),
                    'latest': values[-1],
                    'unit': metrics[-1]['unit']
                }
        
        return jsonify({
            'success': True,
            'performance_metrics': {
                'raw_metrics': recent_metrics[-100:],  # Last 100 metrics
                'statistics': metric_stats,
                'period_hours': hours,
                'total_metrics': len(recent_metrics)
            }
        }), 200
        
    except Exception as e:
        logger.error(f"Error getting performance metrics: {e}")
        return jsonify({
            'success': False,
            'error': 'Performance metrics error',
            'message': 'Failed to retrieve performance metrics'
        }), 500


@monitoring_bp.route('/warmup', methods=['POST'])
@jwt_required_with_user(role='admin')  # Admin only
# @rate_limit_by_ip(max_requests=5, window=3600)  # 5 warmups per hour  # DISABLED for development
def warmup_cache(current_user):
    """Warm up cache for specific users or globally"""
    try:
        data = request.get_json() or {}
        user_ids = data.get('user_ids', [])
        
        if not user_ids:
            return jsonify({
                'success': False,
                'error': 'No user IDs provided',
                'message': 'Provide user_ids array for cache warmup'
            }), 400
        
        # Limit number of users for warmup
        if len(user_ids) > 10:
            return jsonify({
                'success': False,
                'error': 'Too many users',
                'message': 'Maximum 10 users can be warmed up at once'
            }), 400
        
        # Warm up cache for each user
        warmed_users = []
        failed_users = []
        
        for user_id in user_ids:
            try:
                cache_manager.warm_up_user_cache(user_id)
                warmed_users.append(user_id)
            except Exception as e:
                failed_users.append({'user_id': user_id, 'error': str(e)})
                logger.error(f"Failed to warm up cache for user {user_id}: {e}")
        
        logger.info(f"Cache warmup initiated by admin {current_user.username} for {len(warmed_users)} users")
        
        return jsonify({
            'success': True,
            'message': f'Cache warmup completed for {len(warmed_users)} users',
            'warmed_users': warmed_users,
            'failed_users': failed_users
        }), 200
        
    except Exception as e:
        logger.error(f"Error warming up cache: {e}")
        return jsonify({
            'success': False,
            'error': 'Cache warmup error',
            'message': 'Failed to warm up cache'
        }), 500


@monitoring_bp.route('/database/stats', methods=['GET'])
@jwt_required_with_user(role='admin')  # Admin only
def get_database_stats(current_user):
    """Get database performance statistics"""
    try:
        from app.utils.database_security import DatabaseSecurity
        
        # Get database statistics
        db_stats = DatabaseSecurity.get_database_stats()
        
        return jsonify({
            'success': True,
            'database_stats': db_stats
        }), 200
        
    except Exception as e:
        logger.error(f"Error getting database stats: {e}")
        return jsonify({
            'success': False,
            'error': 'Database stats error',
            'message': 'Failed to retrieve database statistics'
        }), 500


@monitoring_bp.route('/export/metrics', methods=['GET'])
@jwt_required_with_user(role='admin')  # Admin only
# @rate_limit_by_ip(max_requests=5, window=3600)  # 5 exports per hour  # DISABLED for development
def export_metrics(current_user):
    """Export metrics data for external analysis"""
    try:
        format_type = request.args.get('format', 'json')
        hours = min(int(request.args.get('hours', 24)), 168)  # Max 7 days
        
        if format_type not in ['json', 'csv']:
            return jsonify({
                'success': False,
                'error': 'Invalid format',
                'message': 'Format must be json or csv'
            }), 400
        
        # Get comprehensive metrics
        dashboard_metrics = monitoring_service.get_dashboard_metrics()
        request_analytics = monitoring_service.get_request_analytics(hours)
        cache_health = cache_manager.get_cache_health()
        
        export_data = {
            'export_info': {
                'generated_at': dashboard_metrics.get('generated_at'),
                'exported_by': current_user.username,
                'period_hours': hours,
                'format': format_type
            },
            'dashboard_metrics': dashboard_metrics,
            'request_analytics': request_analytics,
            'cache_health': cache_health
        }
        
        logger.info(f"Metrics exported by admin {current_user.username} in {format_type} format")
        
        if format_type == 'json':
            return jsonify({
                'success': True,
                'export_data': export_data
            }), 200
        else:
            # CSV format would require additional processing
            return jsonify({
                'success': False,
                'error': 'CSV export not implemented',
                'message': 'CSV export feature coming soon'
            }), 501
        
    except Exception as e:
        logger.error(f"Error exporting metrics: {e}")
        return jsonify({
            'success': False,
            'error': 'Export error',
            'message': 'Failed to export metrics'
        }), 500