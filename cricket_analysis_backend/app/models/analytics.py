"""
Advanced Analytics Models for Cricket Analysis
"""

import datetime
from mongoengine import Document, EmbeddedDocument, fields
from typing import Dict, List, Any, Optional


class ShotAnalytics(EmbeddedDocument):
    """Analytics for a specific shot type"""
    shot_name = fields.StringField(required=True)
    total_attempts = fields.IntField(default=0)
    successful_attempts = fields.IntField(default=0)
    success_rate = fields.FloatField(default=0.0)
    
    # Score averages
    avg_technique_score = fields.FloatField(default=0.0)
    avg_balance_score = fields.FloatField(default=0.0)
    avg_timing_score = fields.FloatField(default=0.0)
    avg_power_score = fields.FloatField(default=0.0)
    avg_accuracy_score = fields.FloatField(default=0.0)
    avg_overall_score = fields.FloatField(default=0.0)
    
    # Best and worst performances
    best_score = fields.FloatField(default=0.0)
    worst_score = fields.FloatField(default=0.0)
    best_analysis_id = fields.StringField()
    worst_analysis_id = fields.StringField()
    
    # Improvement tracking
    improvement_rate = fields.FloatField(default=0.0)  # Points per analysis
    last_5_avg = fields.FloatField(default=0.0)
    trend_direction = fields.StringField(choices=['improving', 'declining', 'stable'], default='stable')
    
    # Frequency analysis
    most_common_time_of_day = fields.StringField()  # morning, afternoon, evening
    preferred_days = fields.ListField(fields.StringField())  # weekdays when shot is practiced most
    
    # Technical insights
    common_weaknesses = fields.ListField(fields.StringField())  # stance, timing, follow-through, etc.
    strengths = fields.ListField(fields.StringField())
    
    last_updated = fields.DateTimeField(default=datetime.datetime.utcnow)


class TimeBasedMetrics(EmbeddedDocument):
    """Time-based performance metrics"""
    period_start = fields.DateTimeField(required=True)
    period_end = fields.DateTimeField(required=True)
    period_type = fields.StringField(choices=['daily', 'weekly', 'monthly', 'yearly'], required=True)
    
    # Basic stats
    total_analyses = fields.IntField(default=0)
    total_practice_time = fields.IntField(default=0)  # estimated in minutes
    unique_shots_practiced = fields.IntField(default=0)
    
    # Performance metrics
    avg_overall_score = fields.FloatField(default=0.0)
    best_score = fields.FloatField(default=0.0)
    worst_score = fields.FloatField(default=0.0)
    score_variance = fields.FloatField(default=0.0)
    
    # Improvement metrics
    improvement_from_previous = fields.FloatField(default=0.0)
    consistency_score = fields.FloatField(default=0.0)  # Lower is more consistent
    
    # Activity patterns
    most_active_day = fields.StringField()  # Monday, Tuesday, etc.
    most_active_hour = fields.IntField()    # 0-23
    activity_pattern = fields.DictField()   # hour: analysis_count mapping
    
    # Shot distribution
    shot_distribution = fields.DictField()  # shot_name: count mapping
    favorite_shot = fields.StringField()
    most_improved_shot = fields.StringField()
    needs_work_shot = fields.StringField()
    
    # Goals and achievements
    goals_set = fields.ListField(fields.StringField())
    goals_achieved = fields.ListField(fields.StringField())
    milestones_reached = fields.ListField(fields.StringField())


class PlayerInsights(EmbeddedDocument):
    """Advanced player insights and recommendations"""
    # Playing style analysis
    playing_style = fields.StringField(
        choices=['aggressive', 'defensive', 'balanced', 'technical', 'power-hitter']
    )
    style_confidence = fields.FloatField(default=0.0)
    
    # Strengths and weaknesses
    top_strengths = fields.ListField(fields.StringField(), max_length=5)
    key_weaknesses = fields.ListField(fields.StringField(), max_length=5)
    
    # Technical analysis
    technique_patterns = fields.DictField()  # technique_aspect: score_trend
    biomechanical_insights = fields.ListField(fields.StringField())
    
    # Improvement recommendations
    priority_improvements = fields.ListField(fields.StringField(), max_length=3)
    suggested_drills = fields.ListField(fields.StringField())
    recommended_focus_areas = fields.ListField(fields.StringField())
    
    # Performance predictions
    potential_score_improvement = fields.FloatField(default=0.0)
    time_to_next_level = fields.IntField(default=0)  # days
    
    # Comparative analysis
    percentile_ranking = fields.FloatField(default=0.0)  # Among similar players
    comparison_players = fields.ListField(fields.StringField())  # Similar skill level players
    
    last_updated = fields.DateTimeField(default=datetime.datetime.utcnow)


class PlayerAnalytics(Document):
    """Comprehensive player analytics document"""
    user = fields.ReferenceField('User', required=True, unique=True)
    
    # Basic stats
    total_analyses = fields.IntField(default=0)
    active_since = fields.DateTimeField()
    last_analysis_date = fields.DateTimeField()
    current_streak = fields.IntField(default=0)  # Days with practice
    longest_streak = fields.IntField(default=0)
    
    # Overall performance
    current_overall_rating = fields.FloatField(default=0.0)
    best_overall_score = fields.FloatField(default=0.0)
    average_score_trend = fields.ListField(fields.FloatField())  # Last 30 scores
    
    # Shot-wise analytics
    shot_analytics = fields.ListField(fields.EmbeddedDocumentField(ShotAnalytics))
    favorite_shots = fields.ListField(fields.StringField())
    shots_to_improve = fields.ListField(fields.StringField())
    
    # Time-based analytics
    daily_metrics = fields.ListField(fields.EmbeddedDocumentField(TimeBasedMetrics))
    weekly_metrics = fields.ListField(fields.EmbeddedDocumentField(TimeBasedMetrics))
    monthly_metrics = fields.ListField(fields.EmbeddedDocumentField(TimeBasedMetrics))
    yearly_metrics = fields.ListField(fields.EmbeddedDocumentField(TimeBasedMetrics))
    
    # Advanced insights
    player_insights = fields.EmbeddedDocumentField(PlayerInsights)
    
    # Goals and progress tracking
    current_goals = fields.ListField(fields.StringField())
    achieved_goals = fields.ListField(fields.StringField())
    goal_progress = fields.DictField()  # goal: progress_percentage
    
    # Practice patterns
    preferred_practice_times = fields.ListField(fields.StringField())
    practice_frequency = fields.StringField(choices=['daily', 'few_times_week', 'weekly', 'monthly'])
    avg_session_duration = fields.IntField(default=0)  # minutes
    
    # Social and comparison features
    following = fields.ListField(fields.ReferenceField('User'))
    followers = fields.ListField(fields.ReferenceField('User'))
    shared_analyses_count = fields.IntField(default=0)
    
    # Timestamps
    created_at = fields.DateTimeField(default=datetime.datetime.utcnow)
    updated_at = fields.DateTimeField(default=datetime.datetime.utcnow)
    
    meta = {
        'collection': 'player_analytics',
        'indexes': [
            'user',
            'updated_at',
            'current_overall_rating',
            ('user', 'updated_at'),
            ('current_overall_rating', 'updated_at')
        ]
    }
    
    def __repr__(self):
        return f'<PlayerAnalytics {self.user.username if self.user else "Unknown"}>'
    
    def get_shot_analytics(self, shot_name: str) -> Optional[ShotAnalytics]:
        """Get analytics for a specific shot"""
        for shot_analytic in self.shot_analytics:
            if shot_analytic.shot_name == shot_name:
                return shot_analytic
        return None
    
    def update_shot_analytics(self, shot_name: str, analysis_result: Dict[str, Any]):
        """Update analytics for a specific shot"""
        shot_analytic = self.get_shot_analytics(shot_name)
        
        if not shot_analytic:
            shot_analytic = ShotAnalytics(shot_name=shot_name)
            self.shot_analytics.append(shot_analytic)
        
        # Update basic stats
        shot_analytic.total_attempts += 1
        
        # Get scores from analysis result
        overall_score = analysis_result.get('overall_score', 0)
        technique_scores = analysis_result.get('technique_scores', {})
        
        if overall_score >= 70:  # Define success threshold
            shot_analytic.successful_attempts += 1
        
        shot_analytic.success_rate = (shot_analytic.successful_attempts / shot_analytic.total_attempts) * 100
        
        # Update score averages
        total = shot_analytic.total_attempts
        
        if technique_scores:
            shot_analytic.avg_technique_score = (
                (shot_analytic.avg_technique_score * (total - 1) + technique_scores.get('technique_score', 0)) / total
            )
            shot_analytic.avg_balance_score = (
                (shot_analytic.avg_balance_score * (total - 1) + technique_scores.get('balance_score', 0)) / total
            )
            shot_analytic.avg_timing_score = (
                (shot_analytic.avg_timing_score * (total - 1) + technique_scores.get('timing_score', 0)) / total
            )
            shot_analytic.avg_power_score = (
                (shot_analytic.avg_power_score * (total - 1) + technique_scores.get('power_score', 0)) / total
            )
            shot_analytic.avg_accuracy_score = (
                (shot_analytic.avg_accuracy_score * (total - 1) + technique_scores.get('accuracy_score', 0)) / total
            )
        
        shot_analytic.avg_overall_score = (
            (shot_analytic.avg_overall_score * (total - 1) + overall_score) / total
        )
        
        # Update best/worst scores
        if overall_score > shot_analytic.best_score:
            shot_analytic.best_score = overall_score
            shot_analytic.best_analysis_id = analysis_result.get('analysis_id')
        
        if overall_score < shot_analytic.worst_score or shot_analytic.worst_score == 0:
            shot_analytic.worst_score = overall_score
            shot_analytic.worst_analysis_id = analysis_result.get('analysis_id')
        
        shot_analytic.last_updated = datetime.datetime.utcnow()
    
    def get_time_metrics(self, period_type: str, period_start: datetime.datetime) -> Optional[TimeBasedMetrics]:
        """Get time-based metrics for a specific period"""
        metrics_list = getattr(self, f"{period_type}_metrics", [])
        
        for metrics in metrics_list:
            if metrics.period_start <= period_start <= metrics.period_end:
                return metrics
        return None
    
    def update_time_metrics(self, period_type: str, analysis_result: Dict[str, Any]):
        """Update time-based metrics"""
        now = datetime.datetime.utcnow()
        
        # Calculate period boundaries
        if period_type == 'daily':
            period_start = now.replace(hour=0, minute=0, second=0, microsecond=0)
            period_end = period_start + datetime.timedelta(days=1)
        elif period_type == 'weekly':
            days_since_monday = now.weekday()
            period_start = (now - datetime.timedelta(days=days_since_monday)).replace(hour=0, minute=0, second=0, microsecond=0)
            period_end = period_start + datetime.timedelta(weeks=1)
        elif period_type == 'monthly':
            period_start = now.replace(day=1, hour=0, minute=0, second=0, microsecond=0)
            if now.month == 12:
                period_end = period_start.replace(year=now.year + 1, month=1)
            else:
                period_end = period_start.replace(month=now.month + 1)
        else:  # yearly
            period_start = now.replace(month=1, day=1, hour=0, minute=0, second=0, microsecond=0)
            period_end = period_start.replace(year=now.year + 1)
        
        metrics = self.get_time_metrics(period_type, period_start)
        
        if not metrics:
            metrics = TimeBasedMetrics(
                period_start=period_start,
                period_end=period_end,
                period_type=period_type
            )
            metrics_list = getattr(self, f"{period_type}_metrics")
            metrics_list.append(metrics)
        
        # Update metrics
        metrics.total_analyses += 1
        overall_score = analysis_result.get('overall_score', 0)
        shot_name = analysis_result.get('shot_name', 'unknown')
        
        # Update scores
        total = metrics.total_analyses
        metrics.avg_overall_score = (
            (metrics.avg_overall_score * (total - 1) + overall_score) / total
        )
        
        if overall_score > metrics.best_score:
            metrics.best_score = overall_score
        
        if overall_score < metrics.worst_score or metrics.worst_score == 0:
            metrics.worst_score = overall_score
        
        # Update shot distribution
        if shot_name not in metrics.shot_distribution:
            metrics.shot_distribution[shot_name] = 0
        metrics.shot_distribution[shot_name] += 1
        
        # Find favorite shot
        if metrics.shot_distribution:
            metrics.favorite_shot = max(metrics.shot_distribution.items(), key=lambda x: x[1])[0]
        
        # Update activity patterns
        hour = now.hour
        day = now.strftime('%A')
        
        if str(hour) not in metrics.activity_pattern:
            metrics.activity_pattern[str(hour)] = 0
        metrics.activity_pattern[str(hour)] += 1
        
        # Find most active hour
        if metrics.activity_pattern:
            metrics.most_active_hour = int(max(metrics.activity_pattern.items(), key=lambda x: x[1])[0])
        
        metrics.most_active_day = day
    
    def calculate_improvement_trends(self):
        """Calculate improvement trends and insights"""
        if len(self.average_score_trend) < 5:
            return
        
        recent_scores = self.average_score_trend[-10:]  # Last 10 scores
        older_scores = self.average_score_trend[-20:-10] if len(self.average_score_trend) >= 20 else []
        
        if older_scores:
            recent_avg = sum(recent_scores) / len(recent_scores)
            older_avg = sum(older_scores) / len(older_scores)
            improvement = recent_avg - older_avg
            
            # Update shot analytics trends
            for shot_analytic in self.shot_analytics:
                if improvement > 5:
                    shot_analytic.trend_direction = 'improving'
                elif improvement < -5:
                    shot_analytic.trend_direction = 'declining'
                else:
                    shot_analytic.trend_direction = 'stable'
                
                shot_analytic.improvement_rate = improvement
    
    def generate_insights(self):
        """Generate advanced player insights"""
        if not self.player_insights:
            self.player_insights = PlayerInsights()
        
        insights = self.player_insights
        
        # Determine playing style
        if self.shot_analytics:
            power_shots = ['hook', 'pull', 'drive']
            defensive_shots = ['forward_defense', 'backward_defense', 'leave']
            
            power_score = sum(
                sa.avg_power_score for sa in self.shot_analytics 
                if sa.shot_name.lower() in power_shots and sa.total_attempts > 0
            ) / max(1, len([sa for sa in self.shot_analytics if sa.shot_name.lower() in power_shots and sa.total_attempts > 0]))
            
            defensive_score = sum(
                sa.avg_technique_score for sa in self.shot_analytics 
                if sa.shot_name.lower() in defensive_shots and sa.total_attempts > 0
            ) / max(1, len([sa for sa in self.shot_analytics if sa.shot_name.lower() in defensive_shots and sa.total_attempts > 0]))
            
            if power_score > 75:
                insights.playing_style = 'power-hitter'
            elif defensive_score > 75:
                insights.playing_style = 'defensive'
            elif abs(power_score - defensive_score) < 10:
                insights.playing_style = 'balanced'
            else:
                insights.playing_style = 'technical'
        
        # Identify strengths and weaknesses
        strengths = []
        weaknesses = []
        
        for shot_analytic in self.shot_analytics:
            if shot_analytic.avg_overall_score > 80:
                strengths.append(shot_analytic.shot_name)
            elif shot_analytic.avg_overall_score < 60:
                weaknesses.append(shot_analytic.shot_name)
        
        insights.top_strengths = strengths[:5]
        insights.key_weaknesses = weaknesses[:5]
        
        # Generate recommendations
        recommendations = []
        if weaknesses:
            recommendations.append(f"Focus on improving {weaknesses[0]}")
            recommendations.append(f"Practice {weaknesses[0]} technique drills")
        
        if len(self.average_score_trend) > 5:
            recent_variance = sum((x - self.current_overall_rating) ** 2 for x in self.average_score_trend[-5:]) / 5
            if recent_variance > 100:
                recommendations.append("Work on consistency across sessions")
        
        insights.priority_improvements = recommendations[:3]
        insights.last_updated = datetime.datetime.utcnow()
    
    def save(self, *args, **kwargs):
        """Override save to update timestamp and insights"""
        self.updated_at = datetime.datetime.utcnow()
        self.generate_insights()
        self.calculate_improvement_trends()
        return super().save(*args, **kwargs)
    
    @classmethod
    def get_or_create_for_user(cls, user):
        """Get or create analytics for a user"""
        analytics = cls.objects(user=user).first()
        if not analytics:
            analytics = cls(user=user, active_since=datetime.datetime.utcnow())
            analytics.save()
        return analytics