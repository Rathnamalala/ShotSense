"""
Advanced Analytics Routes with Shot-wise & Time-based Analysis
"""

import logging
import datetime
from collections import defaultdict
from flask import Blueprint, request, jsonify
from app.middleware.auth_middleware import jwt_required_with_user
from app.middleware.security_middleware import rate_limit_by_ip
from app.services.advanced_analytics_service import advanced_analytics_service

logger = logging.getLogger(__name__)

analytics_bp = Blueprint('analytics', __name__)


@analytics_bp.route('/user/<user_id>/dashboard', methods=['GET'])
@jwt_required_with_user()
# # @rate_limit_by_ip(max_requests=500, window=3600)  # 500 requests per hour (development)  # DISABLED for development  # DISABLED for development
def get_user_dashboard(user_id, current_user):
    """Get comprehensive user dashboard with all analytics"""
    try:
        # Check if user can access these analytics
        if str(current_user.id) != user_id and current_user.role not in ['admin', 'coach']:
            return jsonify({
                'success': False,
                'error': 'Access denied',
                'message': 'You cannot access these analytics'
            }), 403
        
        # Get advanced dashboard
        dashboard_data = advanced_analytics_service.get_advanced_dashboard(user_id)
        
        if 'error' in dashboard_data:
            return jsonify({
                'success': False,
                'error': dashboard_data['error'],
                'message': 'Failed to retrieve dashboard'
            }), 404 if 'not found' in dashboard_data['error'].lower() else 500
        
        return jsonify({
            'success': True,
            'dashboard': dashboard_data
        }), 200
        
    except Exception as e:
        logger.error(f"Error getting user dashboard: {e}")
        return jsonify({
            'success': False,
            'error': 'Dashboard error',
            'message': 'Failed to retrieve dashboard'
        }), 500


@analytics_bp.route('/user/<user_id>/shot-analytics', methods=['GET'])
@jwt_required_with_user()
# # @rate_limit_by_ip(max_requests=50, window=3600)  # 50 requests per hour  # DISABLED for development  # DISABLED for development
def get_shot_analytics(user_id, current_user):
    """Get detailed shot-wise analytics for a user"""
    try:
        # Check access permissions
        if str(current_user.id) != user_id and current_user.role not in ['admin', 'coach']:
            return jsonify({
                'success': False,
                'error': 'Access denied',
                'message': 'You cannot access these analytics'
            }), 403
        
        # Get query parameters
        time_period = request.args.get('period', 'all')  # week, month, year, all
        
        # Validate time period
        valid_periods = ['week', 'month', 'year', 'all']
        if time_period not in valid_periods:
            return jsonify({
                'success': False,
                'error': 'Invalid time period',
                'message': f'Time period must be one of: {", ".join(valid_periods)}'
            }), 400
        
        # Get shot-wise analytics
        shot_analytics = advanced_analytics_service.get_shot_wise_analytics(user_id, time_period)
        
        if 'error' in shot_analytics:
            return jsonify({
                'success': False,
                'error': shot_analytics['error'],
                'message': 'Failed to retrieve shot analytics'
            }), 404 if 'not found' in shot_analytics['error'].lower() else 500
        
        return jsonify({
            'success': True,
            'shot_analytics': shot_analytics
        }), 200
        
    except Exception as e:
        logger.error(f"Error getting shot analytics: {e}")
        return jsonify({
            'success': False,
            'error': 'Shot analytics error',
            'message': 'Failed to retrieve shot analytics'
        }), 500


@analytics_bp.route('/user/<user_id>/time-analytics', methods=['GET'])
@jwt_required_with_user()
# # @rate_limit_by_ip(max_requests=50, window=3600)  # 50 requests per hour  # DISABLED for development  # DISABLED for development
def get_time_analytics(user_id, current_user):
    """Get time-based performance analytics"""
    try:
        # Check access permissions
        if str(current_user.id) != user_id and current_user.role not in ['admin', 'coach']:
            return jsonify({
                'success': False,
                'error': 'Access denied',
                'message': 'You cannot access these analytics'
            }), 403
        
        # Get query parameters
        granularity = request.args.get('granularity', 'monthly')  # daily, weekly, monthly
        
        # Validate granularity
        valid_granularities = ['daily', 'weekly', 'monthly']
        if granularity not in valid_granularities:
            return jsonify({
                'success': False,
                'error': 'Invalid granularity',
                'message': f'Granularity must be one of: {", ".join(valid_granularities)}'
            }), 400
        
        # Get time-based analytics
        time_analytics = advanced_analytics_service.get_time_based_analytics(user_id, granularity)
        
        if 'error' in time_analytics:
            return jsonify({
                'success': False,
                'error': time_analytics['error'],
                'message': 'Failed to retrieve time analytics'
            }), 404 if 'not found' in time_analytics['error'].lower() else 500
        
        return jsonify({
            'success': True,
            'time_analytics': time_analytics
        }), 200
        
    except Exception as e:
        logger.error(f"Error getting time analytics: {e}")
        return jsonify({
            'success': False,
            'error': 'Time analytics error',
            'message': 'Failed to retrieve time analytics'
        }), 500


@analytics_bp.route('/user/<user_id>/shot-comparison', methods=['GET'])
@jwt_required_with_user()
# # @rate_limit_by_ip(max_requests=500, window=3600)  # 500 requests per hour (development)  # DISABLED for development  # DISABLED for development
def get_shot_comparison(user_id, current_user):
    """Get shot performance comparison with other players"""
    try:
        # Check access permissions
        if str(current_user.id) != user_id and current_user.role not in ['admin', 'coach']:
            return jsonify({
                'success': False,
                'error': 'Access denied',
                'message': 'You cannot access these analytics'
            }), 403
        
        # Get shot comparison analytics
        comparison_data = advanced_analytics_service.get_shot_comparison_analytics(user_id)
        
        if 'error' in comparison_data:
            return jsonify({
                'success': False,
                'error': comparison_data['error'],
                'message': 'Failed to retrieve shot comparison'
            }), 404 if 'not found' in comparison_data['error'].lower() else 500
        
        return jsonify({
            'success': True,
            'comparison': comparison_data
        }), 200
        
    except Exception as e:
        logger.error(f"Error getting shot comparison: {e}")
        return jsonify({
            'success': False,
            'error': 'Shot comparison error',
            'message': 'Failed to retrieve shot comparison'
        }), 500


@analytics_bp.route('/user/<user_id>/summary', methods=['GET'])
@jwt_required_with_user()
# # @rate_limit_by_ip(max_requests=1000, window=3600)  # 1000 requests per hour (development)  # DISABLED for development  # DISABLED for development
def get_user_summary(user_id, current_user):
    """Get quick user analytics summary"""
    try:
        # Check access permissions
        if str(current_user.id) != user_id and current_user.role not in ['admin', 'coach']:
            return jsonify({
                'success': False,
                'error': 'Access denied',
                'message': 'You cannot access these analytics'
            }), 403
        
        # Get dashboard data and extract summary
        dashboard_data = advanced_analytics_service.get_advanced_dashboard(user_id)
        
        if 'error' in dashboard_data:
            return jsonify({
                'success': False,
                'error': dashboard_data['error'],
                'message': 'Failed to retrieve summary'
            }), 404 if 'not found' in dashboard_data['error'].lower() else 500
        
        # Extract quick summary
        summary = {
            'user_id': user_id,
            'current_performance': dashboard_data.get('current_performance', {}),
            'quick_stats': dashboard_data.get('quick_stats', {}),
            'recent_activity_count': len(dashboard_data.get('recent_activity', [])),
            'last_updated': dashboard_data.get('dashboard_generated_at')
        }
        
        return jsonify({
            'success': True,
            'summary': summary
        }), 200
        
    except Exception as e:
        logger.error(f"Error getting user summary: {e}")
        return jsonify({
            'success': False,
            'error': 'Summary error',
            'message': 'Failed to retrieve summary'
        }), 500


@analytics_bp.route('/user/<user_id>/performance-trends', methods=['GET'])
@jwt_required_with_user()
# # @rate_limit_by_ip(max_requests=500, window=3600)  # 500 requests per hour (development)  # DISABLED for development  # DISABLED for development
def get_performance_trends(user_id, current_user):
    """Get detailed performance trends over time"""
    try:
        # Check access permissions
        if str(current_user.id) != user_id and current_user.role not in ['admin', 'coach']:
            return jsonify({
                'success': False,
                'error': 'Access denied',
                'message': 'You cannot access these analytics'
            }), 403
        
        # Get query parameters
        granularity = request.args.get('granularity', 'monthly')
        shots = request.args.getlist('shots')  # Filter by specific shots
        
        # Get time analytics
        time_analytics = advanced_analytics_service.get_time_based_analytics(user_id, granularity)
        
        if 'error' in time_analytics:
            return jsonify({
                'success': False,
                'error': time_analytics['error'],
                'message': 'Failed to retrieve performance trends'
            }), 404 if 'not found' in time_analytics['error'].lower() else 500
        
        # Extract trend data
        trends = {
            'time_series': time_analytics.get('time_series_data', []),
            'performance_trends': time_analytics.get('performance_trends', []),
            'summary_stats': time_analytics.get('summary_stats', {}),
            'insights': time_analytics.get('insights', {})
        }
        
        # Filter by shots if specified
        if shots:
            filtered_series = []
            for period in trends['time_series']:
                shot_dist = period.get('shot_distribution', {})
                filtered_dist = {k: v for k, v in shot_dist.items() if k in shots}
                if filtered_dist:
                    period_copy = period.copy()
                    period_copy['shot_distribution'] = filtered_dist
                    filtered_series.append(period_copy)
            trends['time_series'] = filtered_series
        
        return jsonify({
            'success': True,
            'trends': trends,
            'filters_applied': {
                'granularity': granularity,
                'shots': shots
            }
        }), 200
        
    except Exception as e:
        logger.error(f"Error getting performance trends: {e}")
        return jsonify({
            'success': False,
            'error': 'Performance trends error',
            'message': 'Failed to retrieve performance trends'
        }), 500


@analytics_bp.route('/leaderboard', methods=['GET'])
@jwt_required_with_user()
# # @rate_limit_by_ip(max_requests=500, window=3600)  # 500 requests per hour (development)  # DISABLED for development  # DISABLED for development
def get_leaderboard(current_user):
    """Get global leaderboard (public rankings)"""
    try:
        # Get query parameters
        category = request.args.get('category', 'overall')  # overall, specific_shot
        shot_name = request.args.get('shot', None)
        limit = min(int(request.args.get('limit', 20)), 100)  # Max 100 results
        
        from app.models.analytics import PlayerAnalytics
        
        if category == 'overall':
            # Overall leaderboard
            top_players = PlayerAnalytics.objects(
                total_analyses__gte=10,  # Minimum 10 analyses
                current_overall_rating__gt=0
            ).order_by('-current_overall_rating').limit(limit)
            
            leaderboard = []
            for i, player in enumerate(top_players, 1):
                leaderboard.append({
                    'rank': i,
                    'username': player.user.username if player.user else 'Unknown',
                    'rating': round(player.current_overall_rating, 1),
                    'total_analyses': player.total_analyses,
                    'best_score': player.best_overall_score,
                    'active_streak': player.current_streak
                })
        
        elif category == 'shot' and shot_name:
            # Shot-specific leaderboard
            all_players = PlayerAnalytics.objects(total_analyses__gte=10)
            shot_leaders = []
            
            for player in all_players:
                shot_analytic = player.get_shot_analytics(shot_name)
                if shot_analytic and shot_analytic.total_attempts >= 5:
                    shot_leaders.append({
                        'username': player.user.username if player.user else 'Unknown',
                        'score': shot_analytic.avg_overall_score,
                        'attempts': shot_analytic.total_attempts,
                        'success_rate': shot_analytic.success_rate
                    })
            
            # Sort by score
            shot_leaders.sort(key=lambda x: x['score'], reverse=True)
            
            leaderboard = []
            for i, leader in enumerate(shot_leaders[:limit], 1):
                leader['rank'] = i
                leaderboard.append(leader)
        
        else:
            return jsonify({
                'success': False,
                'error': 'Invalid category',
                'message': 'Category must be "overall" or "shot" (with shot parameter)'
            }), 400
        
        return jsonify({
            'success': True,
            'leaderboard': leaderboard,
            'category': category,
            'shot_name': shot_name,
            'total_entries': len(leaderboard)
        }), 200
        
    except Exception as e:
        logger.error(f"Error getting leaderboard: {e}")
        return jsonify({
            'success': False,
            'error': 'Leaderboard error',
            'message': 'Failed to retrieve leaderboard'
        }), 500


@analytics_bp.route('/global-stats', methods=['GET'])
@jwt_required_with_user(role='admin')  # Admin only
def get_global_stats(current_user):
    """Get global platform statistics"""
    try:
        from app.models.analytics import PlayerAnalytics
        from app.models.analysis import Analysis
        from app.models.user import User
        
        # Basic counts
        total_users = User.objects.count()
        total_analyses = Analysis.objects(status='completed').count()
        active_users = PlayerAnalytics.objects(total_analyses__gte=1).count()
        
        # Performance stats
        if active_users > 0:
            all_analytics = PlayerAnalytics.objects(total_analyses__gte=5)
            ratings = [p.current_overall_rating for p in all_analytics if p.current_overall_rating > 0]
            avg_platform_rating = sum(ratings) / len(ratings) if ratings else 0
            
            # Shot distribution
            shot_counts = defaultdict(int)
            for analytics in all_analytics:
                for shot_analytic in analytics.shot_analytics:
                    shot_counts[shot_analytic.shot_name] += shot_analytic.total_attempts
        else:
            avg_platform_rating = 0
            shot_counts = {}
        
        # Recent activity
        recent_analyses = Analysis.objects(
            status='completed',
            created_at__gte=datetime.datetime.utcnow() - datetime.timedelta(days=7)
        ).count()
        
        global_stats = {
            'platform_overview': {
                'total_users': total_users,
                'active_users': active_users,
                'total_analyses': total_analyses,
                'avg_platform_rating': round(avg_platform_rating, 1)
            },
            'activity_stats': {
                'analyses_this_week': recent_analyses,
                'avg_analyses_per_user': round(total_analyses / max(active_users, 1), 1)
            },
            'popular_shots': dict(sorted(shot_counts.items(), key=lambda x: x[1], reverse=True)[:10]),
            'generated_at': datetime.datetime.utcnow().isoformat()
        }
        
        return jsonify({
            'success': True,
            'global_stats': global_stats
        }), 200
        
    except Exception as e:
        logger.error(f"Error getting global stats: {e}")
        return jsonify({
            'success': False,
            'error': 'Global stats error',
            'message': 'Failed to retrieve global statistics'
        }), 500


# Legacy endpoint for backward compatibility
@analytics_bp.route('/dashboard', methods=['GET'])
@jwt_required_with_user()
def get_dashboard_legacy(current_user):
    """Legacy dashboard endpoint - redirects to new user dashboard"""
    return get_user_dashboard(str(current_user.id), current_user)