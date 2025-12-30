"""
Advanced Analytics Service - Shot-wise & Time-based Analysis
"""

import logging
import datetime
from typing import Dict, List, Any, Optional, Tuple
from collections import defaultdict, Counter
from statistics import mean, stdev
from dataclasses import dataclass

from app.models.analytics import PlayerAnalytics, ShotAnalytics, TimeBasedMetrics, PlayerInsights
from app.models.analysis import Analysis
from app.models.user import User
from app.services.caching_service import cache_user_data, cache_analytics_data, cache_result, cache_manager

logger = logging.getLogger(__name__)


@dataclass
class PerformanceTrend:
    """Data class for performance trends"""
    period: str
    score: float
    analysis_count: int
    improvement: float
    trend_direction: str


@dataclass
class ShotComparison:
    """Data class for shot comparison"""
    shot_name: str
    current_score: float
    percentile: float
    rank: int
    total_players: int


class AdvancedAnalyticsService:
    """Enterprise analytics service for cricket performance analysis"""
    
    def __init__(self):
        self.shot_categories = {
            'attacking': ['drive', 'pull', 'hook', 'cut', 'sweep'],
            'defensive': ['forward_defense', 'backward_defense', 'leave', 'block'],
            'placement': ['glance', 'flick', 'guide', 'dab'],
            'power': ['slog', 'loft', 'six_hit'],
            'traditional': ['cover_drive', 'straight_drive', 'on_drive']
        }
    
    def update_player_analytics(self, analysis: Analysis) -> Tuple[bool, str]:
        """
        Update comprehensive analytics when a new analysis is completed
        
        Args:
            analysis: Completed analysis object
            
        Returns:
            Tuple of (success, message)
        """
        try:
            if analysis.status != 'completed' or not analysis.shot_classification:
                return False, "Analysis not completed or missing shot classification"
            
            # Get or create player analytics
            player_analytics = PlayerAnalytics.get_or_create_for_user(analysis.user)
            
            # Prepare analysis result data
            analysis_result = {
                'analysis_id': str(analysis.id),
                'shot_name': analysis.shot_classification.predicted_shot,
                'overall_score': analysis.overall_score or 0,
                'technique_scores': {
                    'technique_score': analysis.technique_scores.technique_score if analysis.technique_scores else 0,
                    'balance_score': analysis.technique_scores.balance_score if analysis.technique_scores else 0,
                    'timing_score': analysis.technique_scores.timing_score if analysis.technique_scores else 0,
                    'power_score': analysis.technique_scores.power_score if analysis.technique_scores else 0,
                    'accuracy_score': analysis.technique_scores.accuracy_score if analysis.technique_scores else 0,
                },
                'created_at': analysis.created_at
            }
            
            # Update basic stats
            player_analytics.total_analyses += 1
            player_analytics.last_analysis_date = analysis.created_at
            
            # Update score trend
            if len(player_analytics.average_score_trend) >= 50:
                player_analytics.average_score_trend = player_analytics.average_score_trend[-49:]  # Keep last 49
            player_analytics.average_score_trend.append(analysis.overall_score or 0)
            
            # Update current rating
            if player_analytics.average_score_trend:
                recent_scores = player_analytics.average_score_trend[-10:]  # Last 10 scores
                player_analytics.current_overall_rating = mean(recent_scores)
            
            # Update best score
            if analysis.overall_score and analysis.overall_score > player_analytics.best_overall_score:
                player_analytics.best_overall_score = analysis.overall_score
            
            # Update shot-wise analytics
            player_analytics.update_shot_analytics(
                analysis.shot_classification.predicted_shot,
                analysis_result
            )
            
            # Update time-based metrics
            for period_type in ['daily', 'weekly', 'monthly', 'yearly']:
                player_analytics.update_time_metrics(period_type, analysis_result)
            
            # Update streak calculations
            self._update_practice_streak(player_analytics, analysis.created_at)
            
            # Save analytics
            player_analytics.save()
            
            # Invalidate user cache after updating analytics
            cache_manager.invalidate_user_cache(str(analysis.user.id))
            
            logger.info(f"Analytics updated for user {analysis.user.username}")
            return True, "Analytics updated successfully"
            
        except Exception as e:
            logger.error(f"Error updating player analytics: {e}")
            return False, f"Failed to update analytics: {str(e)}"
    
    @cache_user_data(ttl=3600)  # Cache for 1 hour
    def get_shot_wise_analytics(self, user_id: str, time_period: str = 'all') -> Dict[str, Any]:
        """
        Get comprehensive shot-wise analytics for a player
        
        Args:
            user_id: User ID
            time_period: 'week', 'month', 'year', or 'all'
            
        Returns:
            Dictionary with shot-wise analytics
        """
        try:
            user = User.objects(id=user_id).first()
            if not user:
                return {'error': 'User not found'}
            
            player_analytics = PlayerAnalytics.objects(user=user).first()
            if not player_analytics:
                return {'message': 'No analytics data available', 'shot_analytics': []}
            
            # Filter analyses based on time period
            cutoff_date = self._get_cutoff_date(time_period)
            
            if cutoff_date:
                # Get analyses in time period for real-time calculation
                analyses = Analysis.objects(
                    user=user,
                    status='completed',
                    created_at__gte=cutoff_date
                ).order_by('-created_at')
                
                # Calculate period-specific shot analytics
                shot_stats = self._calculate_period_shot_stats(analyses)
            else:
                # Use stored analytics for 'all' time period
                shot_stats = [
                    {
                        'shot_name': sa.shot_name,
                        'total_attempts': sa.total_attempts,
                        'successful_attempts': sa.successful_attempts,
                        'success_rate': round(sa.success_rate, 1),
                        'avg_scores': {
                            'technique': round(sa.avg_technique_score, 1),
                            'balance': round(sa.avg_balance_score, 1),
                            'timing': round(sa.avg_timing_score, 1),
                            'power': round(sa.avg_power_score, 1),
                            'accuracy': round(sa.avg_accuracy_score, 1),
                            'overall': round(sa.avg_overall_score, 1)
                        },
                        'best_score': sa.best_score,
                        'worst_score': sa.worst_score,
                        'improvement_rate': round(sa.improvement_rate, 2),
                        'trend_direction': sa.trend_direction,
                        'category': self._get_shot_category(sa.shot_name),
                        'last_practiced': sa.last_updated.isoformat() if sa.last_updated else None
                    }
                    for sa in player_analytics.shot_analytics
                ]
            
            # Sort by most practiced
            shot_stats.sort(key=lambda x: x['total_attempts'], reverse=True)
            
            # Add category summaries
            category_summaries = self._calculate_category_summaries(shot_stats)
            
            # Generate insights and recommendations
            insights = self._generate_shot_insights(shot_stats, player_analytics)
            
            return {
                'user_id': user_id,
                'time_period': time_period,
                'total_shots_analyzed': player_analytics.total_analyses,
                'shot_analytics': shot_stats,
                'category_summaries': category_summaries,
                'insights': insights,
                'last_updated': player_analytics.updated_at.isoformat()
            }
            
        except Exception as e:
            logger.error(f"Error getting shot-wise analytics: {e}")
            return {'error': f'Failed to get analytics: {str(e)}'}
    
    @cache_user_data(ttl=1800)  # Cache for 30 minutes
    def get_time_based_analytics(self, user_id: str, granularity: str = 'monthly') -> Dict[str, Any]:
        """
        Get time-based performance analytics
        
        Args:
            user_id: User ID
            granularity: 'daily', 'weekly', 'monthly'
            
        Returns:
            Dictionary with time-based analytics
        """
        try:
            user = User.objects(id=user_id).first()
            if not user:
                return {'error': 'User not found'}
            
            player_analytics = PlayerAnalytics.objects(user=user).first()
            if not player_analytics:
                return {'message': 'No analytics data available'}
            
            # Get time metrics based on granularity
            metrics_list = getattr(player_analytics, f"{granularity}_metrics", [])
            
            # Sort by period start (most recent first)
            metrics_list.sort(key=lambda x: x.period_start, reverse=True)
            
            # Limit to last 12 periods for performance
            recent_metrics = metrics_list[:12]
            
            time_series_data = []
            performance_trends = []
            
            for i, metrics in enumerate(recent_metrics):
                period_data = {
                    'period': metrics.period_start.isoformat()[:10],  # YYYY-MM-DD
                    'period_type': metrics.period_type,
                    'total_analyses': metrics.total_analyses,
                    'avg_score': round(metrics.avg_overall_score, 1),
                    'best_score': metrics.best_score,
                    'worst_score': metrics.worst_score,
                    'score_variance': round(metrics.score_variance, 1),
                    'favorite_shot': metrics.favorite_shot,
                    'shot_distribution': dict(metrics.shot_distribution),
                    'most_active_day': metrics.most_active_day,
                    'most_active_hour': metrics.most_active_hour,
                    'consistency_score': round(metrics.consistency_score, 1)
                }
                
                time_series_data.append(period_data)
                
                # Calculate improvement from previous period
                improvement = 0
                trend_direction = 'stable'
                if i < len(recent_metrics) - 1:
                    previous_metrics = recent_metrics[i + 1]
                    improvement = metrics.avg_overall_score - previous_metrics.avg_overall_score
                    
                    if improvement > 2:
                        trend_direction = 'improving'
                    elif improvement < -2:
                        trend_direction = 'declining'
                
                performance_trends.append(PerformanceTrend(
                    period=metrics.period_start.strftime('%Y-%m'),
                    score=metrics.avg_overall_score,
                    analysis_count=metrics.total_analyses,
                    improvement=improvement,
                    trend_direction=trend_direction
                ))
            
            # Generate insights
            insights = self._generate_time_based_insights(recent_metrics, player_analytics)
            
            # Calculate statistics
            if recent_metrics:
                avg_performance = mean([m.avg_overall_score for m in recent_metrics])
                performance_std = stdev([m.avg_overall_score for m in recent_metrics]) if len(recent_metrics) > 1 else 0
                total_practice_time = sum([m.total_practice_time for m in recent_metrics])
                consistency_rating = mean([m.consistency_score for m in recent_metrics])
            else:
                avg_performance = performance_std = total_practice_time = consistency_rating = 0
            
            return {
                'user_id': user_id,
                'granularity': granularity,
                'time_series_data': time_series_data,
                'performance_trends': [trend.__dict__ for trend in performance_trends],
                'summary_stats': {
                    'avg_performance': round(avg_performance, 1),
                    'performance_variance': round(performance_std, 1),
                    'total_practice_time_minutes': total_practice_time,
                    'consistency_rating': round(consistency_rating, 1),
                    'periods_analyzed': len(recent_metrics)
                },
                'insights': insights,
                'last_updated': player_analytics.updated_at.isoformat()
            }
            
        except Exception as e:
            logger.error(f"Error getting time-based analytics: {e}")
            return {'error': f'Failed to get time-based analytics: {str(e)}'}
    
    @cache_user_data(ttl=1800)  # Cache for 30 minutes
    def get_advanced_dashboard(self, user_id: str) -> Dict[str, Any]:
        """
        Get comprehensive dashboard with all analytics
        
        Args:
            user_id: User ID
            
        Returns:
            Complete dashboard data
        """
        try:
            user = User.objects(id=user_id).first()
            if not user:
                return {'error': 'User not found'}
            
            player_analytics = PlayerAnalytics.objects(user=user).first()
            if not player_analytics:
                return {'message': 'No analytics data available'}
            
            # Get current performance summary
            current_performance = self._get_current_performance_summary(player_analytics)
            
            # Get recent activity
            recent_activity = self._get_recent_activity(user, limit=10)
            
            # Get comparative analytics
            comparative_data = self._get_comparative_analytics(player_analytics)
            
            # Get goal progress
            goal_progress = self._calculate_goal_progress(player_analytics)
            
            # Get practice recommendations
            recommendations = self._generate_practice_recommendations(player_analytics)
            
            # Get achievement badges
            achievements = self._calculate_achievements(player_analytics)
            
            return {
                'user_id': user_id,
                'dashboard_generated_at': datetime.datetime.utcnow().isoformat(),
                'current_performance': current_performance,
                'recent_activity': recent_activity,
                'comparative_analytics': comparative_data,
                'goal_progress': goal_progress,
                'recommendations': recommendations,
                'achievements': achievements,
                'quick_stats': {
                    'total_analyses': player_analytics.total_analyses,
                    'current_rating': round(player_analytics.current_overall_rating, 1),
                    'best_score': player_analytics.best_overall_score,
                    'current_streak': player_analytics.current_streak,
                    'longest_streak': player_analytics.longest_streak,
                    'favorite_shots': player_analytics.favorite_shots[:5],
                    'improvement_areas': player_analytics.shots_to_improve[:3]
                },
                'player_insights': player_analytics.player_insights.to_mongo() if player_analytics.player_insights else None
            }
            
        except Exception as e:
            logger.error(f"Error getting advanced dashboard: {e}")
            return {'error': f'Failed to get dashboard: {str(e)}'}
    
    @cache_analytics_data(ttl=7200)  # Cache for 2 hours (less frequent changes)
    def get_shot_comparison_analytics(self, user_id: str) -> Dict[str, Any]:
        """
        Compare player's shot performance with other players
        
        Args:
            user_id: User ID
            
        Returns:
            Shot comparison analytics
        """
        try:
            user = User.objects(id=user_id).first()
            if not user:
                return {'error': 'User not found'}
            
            player_analytics = PlayerAnalytics.objects(user=user).first()
            if not player_analytics or not player_analytics.shot_analytics:
                return {'message': 'No shot analytics available'}
            
            # Get all players' analytics for comparison
            all_analytics = PlayerAnalytics.objects(total_analyses__gte=10)  # Only users with 10+ analyses
            
            shot_comparisons = []
            
            for shot_analytic in player_analytics.shot_analytics:
                if shot_analytic.total_attempts < 3:  # Skip shots with too few attempts
                    continue
                
                # Get all players' scores for this shot
                shot_scores = []
                for other_analytics in all_analytics:
                    other_shot = other_analytics.get_shot_analytics(shot_analytic.shot_name)
                    if other_shot and other_shot.total_attempts >= 3:
                        shot_scores.append(other_shot.avg_overall_score)
                
                if len(shot_scores) < 5:  # Need at least 5 players for meaningful comparison
                    continue
                
                # Calculate percentile
                current_score = shot_analytic.avg_overall_score
                better_count = sum(1 for score in shot_scores if score < current_score)
                percentile = (better_count / len(shot_scores)) * 100
                
                # Calculate rank
                shot_scores.sort(reverse=True)
                rank = shot_scores.index(min(shot_scores, key=lambda x: abs(x - current_score))) + 1
                
                shot_comparisons.append(ShotComparison(
                    shot_name=shot_analytic.shot_name,
                    current_score=current_score,
                    percentile=round(percentile, 1),
                    rank=rank,
                    total_players=len(shot_scores)
                ))
            
            # Sort by percentile (best performance first)
            shot_comparisons.sort(key=lambda x: x.percentile, reverse=True)
            
            # Generate insights
            strong_shots = [sc for sc in shot_comparisons if sc.percentile >= 75]
            weak_shots = [sc for sc in shot_comparisons if sc.percentile <= 25]
            
            insights = {
                'strongest_shots': [sc.shot_name for sc in strong_shots[:3]],
                'shots_to_improve': [sc.shot_name for sc in weak_shots[:3]],
                'above_average_count': len([sc for sc in shot_comparisons if sc.percentile > 50]),
                'total_shots_compared': len(shot_comparisons)
            }
            
            return {
                'user_id': user_id,
                'shot_comparisons': [sc.__dict__ for sc in shot_comparisons],
                'insights': insights,
                'comparison_generated_at': datetime.datetime.utcnow().isoformat()
            }
            
        except Exception as e:
            logger.error(f"Error getting shot comparison analytics: {e}")
            return {'error': f'Failed to get shot comparisons: {str(e)}'}
    
    # Helper methods
    
    def _get_cutoff_date(self, time_period: str) -> Optional[datetime.datetime]:
        """Get cutoff date for time period filtering"""
        now = datetime.datetime.utcnow()
        
        if time_period == 'week':
            return now - datetime.timedelta(weeks=1)
        elif time_period == 'month':
            return now - datetime.timedelta(days=30)
        elif time_period == 'year':
            return now - datetime.timedelta(days=365)
        
        return None  # 'all' time period
    
    def _calculate_period_shot_stats(self, analyses: List[Analysis]) -> List[Dict[str, Any]]:
        """Calculate shot statistics for a specific period"""
        shot_data = defaultdict(list)
        
        for analysis in analyses:
            if analysis.shot_classification and analysis.overall_score:
                shot_name = analysis.shot_classification.predicted_shot
                score_data = {
                    'overall_score': analysis.overall_score,
                    'technique_scores': analysis.technique_scores.to_mongo() if analysis.technique_scores else {}
                }
                shot_data[shot_name].append(score_data)
        
        shot_stats = []
        for shot_name, scores_list in shot_data.items():
            if not scores_list:
                continue
            
            overall_scores = [s['overall_score'] for s in scores_list]
            successful_attempts = len([s for s in overall_scores if s >= 70])
            
            # Calculate average technique scores
            technique_scores = {
                'technique': mean([s['technique_scores'].get('technique_score', 0) for s in scores_list]),
                'balance': mean([s['technique_scores'].get('balance_score', 0) for s in scores_list]),
                'timing': mean([s['technique_scores'].get('timing_score', 0) for s in scores_list]),
                'power': mean([s['technique_scores'].get('power_score', 0) for s in scores_list]),
                'accuracy': mean([s['technique_scores'].get('accuracy_score', 0) for s in scores_list])
            }
            
            shot_stats.append({
                'shot_name': shot_name,
                'total_attempts': len(scores_list),
                'successful_attempts': successful_attempts,
                'success_rate': round((successful_attempts / len(scores_list)) * 100, 1),
                'avg_scores': {
                    **{k: round(v, 1) for k, v in technique_scores.items()},
                    'overall': round(mean(overall_scores), 1)
                },
                'best_score': max(overall_scores),
                'worst_score': min(overall_scores),
                'improvement_rate': 0.0,  # Would need more complex calculation
                'trend_direction': 'stable',
                'category': self._get_shot_category(shot_name)
            })
        
        return shot_stats
    
    def _get_shot_category(self, shot_name: str) -> str:
        """Get category for a shot"""
        shot_lower = shot_name.lower()
        
        for category, shots in self.shot_categories.items():
            if any(s.lower() in shot_lower for s in shots):
                return category
        
        return 'other'
    
    def _calculate_category_summaries(self, shot_stats: List[Dict[str, Any]]) -> Dict[str, Any]:
        """Calculate summaries by shot category"""
        category_data = defaultdict(list)
        
        for shot in shot_stats:
            category = shot['category']
            category_data[category].append(shot)
        
        summaries = {}
        for category, shots in category_data.items():
            if not shots:
                continue
            
            total_attempts = sum(s['total_attempts'] for s in shots)
            avg_score = mean([s['avg_scores']['overall'] for s in shots])
            success_rate = mean([s['success_rate'] for s in shots])
            
            summaries[category] = {
                'shots_count': len(shots),
                'total_attempts': total_attempts,
                'avg_score': round(avg_score, 1),
                'avg_success_rate': round(success_rate, 1),
                'best_shot': max(shots, key=lambda x: x['avg_scores']['overall'])['shot_name'],
                'shots_practiced': [s['shot_name'] for s in shots]
            }
        
        return summaries
    
    def _generate_shot_insights(self, shot_stats: List[Dict[str, Any]], 
                              player_analytics: PlayerAnalytics) -> Dict[str, Any]:
        """Generate insights from shot statistics"""
        if not shot_stats:
            return {}
        
        # Find patterns
        strongest_shots = sorted(shot_stats, key=lambda x: x['avg_scores']['overall'], reverse=True)[:3]
        weakest_shots = sorted(shot_stats, key=lambda x: x['avg_scores']['overall'])[:3]
        most_practiced = sorted(shot_stats, key=lambda x: x['total_attempts'], reverse=True)[:3]
        
        insights = {
            'strongest_shots': [s['shot_name'] for s in strongest_shots],
            'areas_for_improvement': [s['shot_name'] for s in weakest_shots],
            'most_practiced_shots': [s['shot_name'] for s in most_practiced],
            'consistency_leaders': [
                s['shot_name'] for s in shot_stats 
                if s['success_rate'] > 80 and s['total_attempts'] >= 5
            ],
            'emerging_strengths': [
                s['shot_name'] for s in shot_stats 
                if s['trend_direction'] == 'improving' and s['avg_scores']['overall'] > 70
            ]
        }
        
        return insights
    
    def _generate_time_based_insights(self, metrics_list: List[TimeBasedMetrics], 
                                    player_analytics: PlayerAnalytics) -> Dict[str, Any]:
        """Generate insights from time-based metrics"""
        if not metrics_list:
            return {}
        
        # Activity patterns
        activity_hours = Counter()
        activity_days = Counter()
        
        for metrics in metrics_list:
            if metrics.most_active_hour:
                activity_hours[metrics.most_active_hour] += 1
            if metrics.most_active_day:
                activity_days[metrics.most_active_day] += 1
        
        # Performance trends
        scores = [m.avg_overall_score for m in metrics_list if m.avg_overall_score > 0]
        if len(scores) > 3:
            recent_trend = mean(scores[:3]) - mean(scores[-3:])
            trend_direction = 'improving' if recent_trend > 2 else ('declining' if recent_trend < -2 else 'stable')
        else:
            trend_direction = 'insufficient_data'
        
        insights = {
            'preferred_practice_time': activity_hours.most_common(1)[0][0] if activity_hours else None,
            'most_active_day': activity_days.most_common(1)[0][0] if activity_days else None,
            'performance_trend': trend_direction,
            'consistency_rating': mean([m.consistency_score for m in metrics_list]) if metrics_list else 0,
            'activity_frequency': len([m for m in metrics_list if m.total_analyses > 0]),
            'avg_sessions_per_period': mean([m.total_analyses for m in metrics_list]) if metrics_list else 0
        }
        
        return insights
    
    def _update_practice_streak(self, player_analytics: PlayerAnalytics, analysis_date: datetime.datetime):
        """Update practice streak calculations"""
        today = datetime.datetime.utcnow().date()
        analysis_day = analysis_date.date()
        
        # Get recent analyses to calculate streak
        recent_analyses = Analysis.objects(
            user=player_analytics.user,
            status='completed',
            created_at__gte=datetime.datetime.utcnow() - datetime.timedelta(days=30)
        ).order_by('-created_at')
        
        # Calculate current streak
        streak_days = set()
        for analysis in recent_analyses:
            streak_days.add(analysis.created_at.date())
        
        # Calculate consecutive days
        current_streak = 0
        check_date = today
        
        while check_date in streak_days:
            current_streak += 1
            check_date -= datetime.timedelta(days=1)
        
        player_analytics.current_streak = current_streak
        
        # Update longest streak if current is longer
        if current_streak > player_analytics.longest_streak:
            player_analytics.longest_streak = current_streak
    
    def _get_current_performance_summary(self, player_analytics: PlayerAnalytics) -> Dict[str, Any]:
        """Get current performance summary"""
        recent_scores = player_analytics.average_score_trend[-10:] if player_analytics.average_score_trend else []
        
        return {
            'current_rating': round(player_analytics.current_overall_rating, 1),
            'recent_average': round(mean(recent_scores), 1) if recent_scores else 0,
            'best_score': player_analytics.best_overall_score,
            'total_analyses': player_analytics.total_analyses,
            'active_streak': player_analytics.current_streak,
            'improvement_trend': self._calculate_recent_trend(recent_scores),
            'last_practice': player_analytics.last_analysis_date.isoformat() if player_analytics.last_analysis_date else None
        }
    
    def _get_recent_activity(self, user: User, limit: int = 10) -> List[Dict[str, Any]]:
        """Get recent analysis activity"""
        recent_analyses = Analysis.objects(
            user=user,
            status='completed'
        ).order_by('-created_at').limit(limit)
        
        return [
            {
                'id': str(analysis.id),
                'date': analysis.created_at.isoformat(),
                'shot_name': analysis.shot_classification.predicted_shot if analysis.shot_classification else 'Unknown',
                'score': analysis.overall_score,
                'rating': analysis.technique_scores.overall_rating if analysis.technique_scores else 'N/A'
            }
            for analysis in recent_analyses
        ]
    
    def _get_comparative_analytics(self, player_analytics: PlayerAnalytics) -> Dict[str, Any]:
        """Get comparative analytics with other players"""
        # This would typically involve more complex queries
        # For now, return basic comparative data
        
        all_players = PlayerAnalytics.objects(total_analyses__gte=10)
        total_players = all_players.count()
        
        if total_players < 2:
            return {'message': 'Insufficient data for comparison'}
        
        # Calculate percentile ranking
        scores = [p.current_overall_rating for p in all_players if p.current_overall_rating > 0]
        if scores:
            better_count = sum(1 for score in scores if score < player_analytics.current_overall_rating)
            percentile = (better_count / len(scores)) * 100
        else:
            percentile = 0
        
        return {
            'percentile_ranking': round(percentile, 1),
            'total_players_compared': len(scores),
            'above_average': percentile > 50,
            'ranking_category': self._get_ranking_category(percentile)
        }
    
    def _calculate_goal_progress(self, player_analytics: PlayerAnalytics) -> Dict[str, Any]:
        """Calculate goal progress"""
        # This would be based on user-set goals
        # For now, return example goals
        
        goals = {
            'improve_overall_rating': {
                'target': 80,
                'current': player_analytics.current_overall_rating,
                'progress': min(100, (player_analytics.current_overall_rating / 80) * 100)
            },
            'practice_consistency': {
                'target': 7,  # days per week
                'current': player_analytics.current_streak,
                'progress': min(100, (player_analytics.current_streak / 7) * 100)
            }
        }
        
        return goals
    
    def _generate_practice_recommendations(self, player_analytics: PlayerAnalytics) -> List[str]:
        """Generate practice recommendations"""
        recommendations = []
        
        # Based on weakest shots
        if player_analytics.shots_to_improve:
            recommendations.append(f"Focus practice on {player_analytics.shots_to_improve[0]}")
        
        # Based on consistency
        if player_analytics.average_score_trend:
            recent_variance = stdev(player_analytics.average_score_trend[-10:]) if len(player_analytics.average_score_trend) >= 10 else 0
            if recent_variance > 15:
                recommendations.append("Work on consistency across practice sessions")
        
        # Based on streak
        if player_analytics.current_streak < 3:
            recommendations.append("Try to practice more regularly for better improvement")
        
        return recommendations[:5]  # Limit to 5 recommendations
    
    def _calculate_achievements(self, player_analytics: PlayerAnalytics) -> List[Dict[str, Any]]:
        """Calculate user achievements/badges"""
        achievements = []
        
        # Streak achievements
        if player_analytics.longest_streak >= 7:
            achievements.append({
                'name': 'Week Warrior',
                'description': 'Practiced for 7 consecutive days',
                'icon': '🔥',
                'earned_date': None  # Would need to track when achieved
            })
        
        # Score achievements
        if player_analytics.best_overall_score >= 90:
            achievements.append({
                'name': 'Excellence',
                'description': 'Achieved a score of 90+',
                'icon': '⭐',
                'earned_date': None
            })
        
        # Volume achievements
        if player_analytics.total_analyses >= 100:
            achievements.append({
                'name': 'Century',
                'description': 'Completed 100 analyses',
                'icon': '💯',
                'earned_date': None
            })
        
        return achievements
    
    def _calculate_recent_trend(self, scores: List[float]) -> str:
        """Calculate recent performance trend"""
        if len(scores) < 5:
            return 'insufficient_data'
        
        recent_avg = mean(scores[-5:])
        older_avg = mean(scores[-10:-5]) if len(scores) >= 10 else mean(scores[:-5])
        
        improvement = recent_avg - older_avg
        
        if improvement > 2:
            return 'improving'
        elif improvement < -2:
            return 'declining'
        else:
            return 'stable'
    
    def _get_ranking_category(self, percentile: float) -> str:
        """Get ranking category based on percentile"""
        if percentile >= 90:
            return 'Elite'
        elif percentile >= 75:
            return 'Advanced'
        elif percentile >= 50:
            return 'Intermediate'
        elif percentile >= 25:
            return 'Developing'
        else:
            return 'Beginner'


# Global service instance
advanced_analytics_service = AdvancedAnalyticsService()