"""
Analytics Service for generating insights and statistics
"""

import logging
from typing import Dict, Any, List, Optional
from datetime import datetime, timedelta
from app.models.user import User
from app.models.analysis import Analysis
from app.models.feedback import Feedback

logger = logging.getLogger(__name__)

class AnalyticsService:
    """Service for generating analytics and insights"""
    
    @staticmethod
    def get_user_dashboard(user_id: str) -> Dict[str, Any]:
        """Get comprehensive dashboard data for user"""
        try:
            user = User.objects(id=user_id).first()
            if not user:
                return {}
            
            # Get user's analyses
            analyses = Analysis.objects(user=user).order_by('-created_at')
            completed_analyses = analyses.filter(status='completed')
            
            # Basic stats
            total_analyses = analyses.count()
            completed_count = completed_analyses.count()
            
            # Performance metrics
            avg_score = 0
            if completed_count > 0:
                scores = [a.overall_score for a in completed_analyses if a.overall_score]
                avg_score = sum(scores) / len(scores) if scores else 0
            
            # Recent performance trend
            recent_analyses = completed_analyses.limit(5)
            recent_scores = [a.overall_score for a in recent_analyses if a.overall_score]
            
            # Shot distribution
            shot_distribution = {}
            for analysis in completed_analyses:
                if analysis.shot_classification:
                    shot_name = analysis.shot_classification.predicted_shot
                    shot_distribution[shot_name] = shot_distribution.get(shot_name, 0) + 1
            
            # Most improved area
            improvement_areas = AnalyticsService._calculate_improvement_areas(user)
            
            # Performance over time
            performance_timeline = AnalyticsService._get_performance_timeline(user)
            
            return {
                'user_id': user_id,
                'summary': {
                    'total_analyses': total_analyses,
                    'completed_analyses': completed_count,
                    'average_score': round(avg_score, 1),
                    'recent_scores': recent_scores,
                    'improvement_trend': user.get_improvement_trend()
                },
                'shot_distribution': shot_distribution,
                'improvement_areas': improvement_areas,
                'performance_timeline': performance_timeline,
                'recommendations': AnalyticsService._get_personalized_recommendations(user)
            }
            
        except Exception as e:
            logger.error(f"Error getting user dashboard: {e}")
            return {}
    
    @staticmethod
    def _calculate_improvement_areas(user: User) -> Dict[str, Any]:
        """Calculate areas where user has improved most"""
        try:
            analyses = Analysis.objects(
                user=user, 
                status='completed',
                technique_scores__exists=True
            ).order_by('created_at')
            
            if analyses.count() < 2:
                return {}
            
            # Get first and last 3 analyses
            early_analyses = list(analyses[:3])
            recent_analyses = list(analyses.order_by('-created_at')[:3])
            
            # Calculate average scores for each area
            areas = ['technique_score', 'balance_score', 'timing_score', 'power_score', 'accuracy_score']
            improvements = {}
            
            for area in areas:
                early_avg = sum(getattr(a.technique_scores, area, 0) for a in early_analyses) / len(early_analyses)
                recent_avg = sum(getattr(a.technique_scores, area, 0) for a in recent_analyses) / len(recent_analyses)
                
                improvement = recent_avg - early_avg
                improvements[area] = {
                    'improvement': round(improvement, 1),
                    'early_avg': round(early_avg, 1),
                    'recent_avg': round(recent_avg, 1)
                }
            
            # Find most improved area
            most_improved = max(improvements, key=lambda x: improvements[x]['improvement'])
            
            return {
                'most_improved': most_improved,
                'improvements': improvements
            }
            
        except Exception as e:
            logger.error(f"Error calculating improvement areas: {e}")
            return {}
    
    @staticmethod
    def _get_performance_timeline(user: User) -> List[Dict[str, Any]]:
        """Get performance timeline for the user"""
        try:
            analyses = Analysis.objects(
                user=user,
                status='completed',
                overall_score__exists=True
            ).order_by('created_at').limit(20)
            
            timeline = []
            for analysis in analyses:
                timeline.append({
                    'date': analysis.created_at.isoformat(),
                    'score': analysis.overall_score,
                    'shot_type': analysis.shot_classification.predicted_shot if analysis.shot_classification else None,
                    'analysis_id': str(analysis.id)
                })
            
            return timeline
            
        except Exception as e:
            logger.error(f"Error getting performance timeline: {e}")
            return []
    
    @staticmethod
    def _get_personalized_recommendations(user: User) -> List[str]:
        """Get personalized recommendations for the user"""
        try:
            recommendations = []
            
            # Get recent analysis
            recent_analysis = Analysis.objects(
                user=user,
                status='completed'
            ).order_by('-created_at').first()
            
            if recent_analysis and recent_analysis.technique_scores:
                scores = recent_analysis.technique_scores
                
                # Find areas needing improvement
                if scores.balance_score and scores.balance_score < 65:
                    recommendations.append("Focus on balance and stability drills")
                
                if scores.timing_score and scores.timing_score < 65:
                    recommendations.append("Practice timing with varied ball speeds")
                
                if scores.technique_score and scores.technique_score < 65:
                    recommendations.append("Work on fundamental batting technique")
            
            # Add general recommendations based on user level
            if user.cricket_profile and user.cricket_profile.playing_level:
                level = user.cricket_profile.playing_level
                
                if level == 'Beginner':
                    recommendations.append("Focus on basic stance and grip")
                elif level == 'Intermediate':
                    recommendations.append("Develop shot selection skills")
                elif level == 'Advanced':
                    recommendations.append("Work on situational batting")
            
            return recommendations[:5]  # Return top 5 recommendations
            
        except Exception as e:
            logger.error(f"Error getting personalized recommendations: {e}")
            return []
    
    @staticmethod
    def get_global_statistics() -> Dict[str, Any]:
        """Get global platform statistics"""
        try:
            total_users = User.objects.count()
            total_analyses = Analysis.objects.count()
            completed_analyses = Analysis.objects(status='completed').count()
            
            # Average scores across all users
            completed_with_scores = Analysis.objects(
                status='completed',
                overall_score__exists=True
            )
            
            if completed_with_scores.count() > 0:
                all_scores = [a.overall_score for a in completed_with_scores]
                global_avg = sum(all_scores) / len(all_scores)
            else:
                global_avg = 0
            
            # Most popular shots
            shot_popularity = {}
            for analysis in Analysis.objects(status='completed', shot_classification__exists=True):
                shot_name = analysis.shot_classification.predicted_shot
                shot_popularity[shot_name] = shot_popularity.get(shot_name, 0) + 1
            
            # Sort by popularity
            popular_shots = sorted(shot_popularity.items(), key=lambda x: x[1], reverse=True)[:5]
            
            return {
                'total_users': total_users,
                'total_analyses': total_analyses,
                'completed_analyses': completed_analyses,
                'success_rate': (completed_analyses / total_analyses * 100) if total_analyses > 0 else 0,
                'global_average_score': round(global_avg, 1),
                'popular_shots': dict(popular_shots)
            }
            
        except Exception as e:
            logger.error(f"Error getting global statistics: {e}")
            return {}
    
    @staticmethod
    def get_shot_performance_comparison(user_id: str, shot_type: str) -> Dict[str, Any]:
        """Compare user's performance in a specific shot type"""
        try:
            user = User.objects(id=user_id).first()
            if not user:
                return {}
            
            # Get user's analyses for this shot type
            user_analyses = Analysis.objects(
                user=user,
                status='completed',
                shot_classification__predicted_shot=shot_type,
                overall_score__exists=True
            )
            
            if user_analyses.count() == 0:
                return {}
            
            # Calculate user's average for this shot
            user_scores = [a.overall_score for a in user_analyses]
            user_avg = sum(user_scores) / len(user_scores)
            
            # Get global average for this shot type
            global_analyses = Analysis.objects(
                status='completed',
                shot_classification__predicted_shot=shot_type,
                overall_score__exists=True
            )
            
            global_scores = [a.overall_score for a in global_analyses]
            global_avg = sum(global_scores) / len(global_scores) if global_scores else 0
            
            # Calculate percentile
            better_scores = len([s for s in global_scores if s < user_avg])
            percentile = (better_scores / len(global_scores) * 100) if global_scores else 0
            
            return {
                'shot_type': shot_type,
                'user_average': round(user_avg, 1),
                'global_average': round(global_avg, 1),
                'user_percentile': round(percentile, 1),
                'analysis_count': user_analyses.count(),
                'recent_trend': AnalyticsService._calculate_shot_trend(user_analyses)
            }
            
        except Exception as e:
            logger.error(f"Error getting shot performance comparison: {e}")
            return {}
    
    @staticmethod
    def _calculate_shot_trend(analyses) -> str:
        """Calculate trend for specific shot type"""
        try:
            scores = [a.overall_score for a in analyses.order_by('created_at')]
            
            if len(scores) < 3:
                return 'insufficient_data'
            
            # Compare recent vs older scores
            recent_avg = sum(scores[-3:]) / 3
            older_avg = sum(scores[:3]) / 3
            
            if recent_avg > older_avg + 5:
                return 'improving'
            elif recent_avg < older_avg - 5:
                return 'declining'
            else:
                return 'stable'
                
        except Exception as e:
            logger.error(f"Error calculating shot trend: {e}")
            return 'unknown'