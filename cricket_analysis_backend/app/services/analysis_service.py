"""
Analysis Service - Core cricket analysis orchestration
"""

import logging
import time
import datetime
import threading
import os
from typing import Dict, Any, Optional, Tuple, List, Union
from flask import current_app
from app.models.analysis import Analysis, ProcessingMetadata, TechniqueScores
from app.models.user import User
from app.ai.pose_analyzer import PoseAnalyzer
from app.ai.shot_classifier import ShotClassifier
from app.ai.angle_calculator import AngleCalculator
from app.services.storage_service import StorageService
# FeedbackService removed - now using Gemini AI for intelligent feedback
# from app.services.feedback_service import FeedbackService
from bson import ObjectId

logger = logging.getLogger(__name__)

class AnalysisService:
    """Service for orchestrating cricket shot analysis"""
    
    def __init__(self, pose_confidence=0.5, shot_confidence=0.7):
        self.pose_analyzer = PoseAnalyzer(
            confidence_threshold=pose_confidence
        )
        self.shot_classifier = ShotClassifier(
            confidence_threshold=shot_confidence
        )
        self.angle_calculator = AngleCalculator()
        self.storage_service = StorageService()
        # Old hardcoded feedback service removed - using Gemini AI instead
        # self.feedback_service = FeedbackService()
    
    def create_analysis(self, user_id: str, file_info: Dict[str, Any], 
                       metadata: Dict[str, Any] = None, async_processing: bool = True) -> Tuple[bool, str, Optional[str]]:
        """
        Create new analysis record
        
        Args:
            user_id: ID of the user
            file_info: File information from storage service
            metadata: Optional metadata
            
        Returns:
            Tuple of (success, message, analysis_id)
        """
        try:
            user = User.objects(id=user_id).first()
            if not user:
                return False, "User not found", None
            
            # Create analysis record
            analysis = Analysis(
                user=user,
                title=metadata.get('title', f"Analysis {datetime.datetime.now().strftime('%Y-%m-%d %H:%M')}"),
                description=metadata.get('description', ''),
                original_filename=file_info['original_filename'],
                file_path=file_info['file_path'],
                file_url=file_info.get('file_url'),
                file_type=file_info['file_type'],
                file_size=file_info['file_size'],
                status='pending'
            )
            
            analysis.save()
            
            logger.info(f"Analysis created: {analysis.id} for user {user_id}")
            
            # Queue for asynchronous processing if enabled
            if async_processing and current_app.config.get('CELERY_ENABLED', False):
                try:
                    from app.tasks.analysis_tasks import process_analysis_async
                    task = process_analysis_async.delay(str(analysis.id))
                    analysis.task_id = task.id
                    analysis.save()
                    logger.info(f"Analysis queued for async processing: {task.id}")
                except Exception as e:
                    logger.warning(f"Failed to queue async processing, falling back to threading: {e}")
                    # Fall back to threading with app context
                    def process_with_context():
                        try:
                            with current_app.app_context():
                                self.process_analysis(str(analysis.id))
                        except Exception as thread_error:
                            logger.error(f"Error in background thread for analysis {analysis.id}: {thread_error}", exc_info=True)
                    thread = threading.Thread(target=process_with_context)
                    thread.daemon = True
                    thread.start()
                    logger.info(f"Analysis processing started in background thread")
            elif async_processing:
                # Celery not enabled - use threading as fallback
                logger.info(f"Celery not enabled, using background thread for analysis {analysis.id}")
                # Get the Flask app instance to pass to the thread
                flask_app = current_app._get_current_object()
                analysis_id_str = str(analysis.id)

                # Create a wrapper to handle Flask app context in the thread
                def process_with_context():
                    import traceback
                    try:
                        with flask_app.app_context():
                            logger.info(f"[THREAD] Started processing analysis {analysis_id_str}")
                            result = self.process_analysis(analysis_id_str)
                            logger.info(f"[THREAD] Completed processing analysis {analysis_id_str}, success={result[0]}")
                    except Exception as thread_error:
                        logger.error(f"[THREAD] Error in background thread for analysis {analysis_id_str}: {thread_error}")
                        logger.error(f"[THREAD] Traceback:\n{traceback.format_exc()}")
                        # Update analysis status to failed
                        try:
                            with flask_app.app_context():
                                failed_analysis = Analysis.objects(id=analysis_id_str).first()
                                if failed_analysis:
                                    error_msg = f"{type(thread_error).__name__}: {str(thread_error)}"
                                    failed_analysis.update_status('failed', error=error_msg)
                                    logger.info(f"[THREAD] Updated analysis {analysis_id_str} to failed status")
                        except Exception as status_error:
                            logger.error(f"[THREAD] Failed to update analysis status: {status_error}")

                thread = threading.Thread(target=process_with_context, name=f"Analysis-{analysis_id_str[:8]}")
                thread.daemon = False  # Changed to False to ensure thread completes
                thread.start()
                logger.info(f"Background thread '{thread.name}' started for analysis {analysis.id}")
            else:
                # Process synchronously (only when explicitly requested)
                self.process_analysis(str(analysis.id))
            
            return True, "Analysis created successfully", str(analysis.id)
            
        except Exception as e:
            logger.error(f"Error creating analysis: {e}")
            return False, "Failed to create analysis", None
    
    def process_analysis(self, analysis_id: str) -> Tuple[bool, str, Optional[Dict[str, Any]]]:
        """
        Process complete cricket analysis pipeline

        Args:
            analysis_id: ID of the analysis to process

        Returns:
            Tuple of (success, message, analysis_results)
        """
        try:
            logger.info(f"[PROCESS] Starting analysis processing for {analysis_id}")
            analysis = Analysis.objects(id=analysis_id).first()
            if not analysis:
                logger.error(f"[PROCESS] Analysis {analysis_id} not found in database")
                return False, "Analysis not found", None

            logger.info(f"[PROCESS] Analysis found: {analysis.id}, file: {analysis.file_path}")

            # Update status
            analysis.update_status('processing', 'pose_detection')
            logger.info(f"[PROCESS] Status updated to processing/pose_detection")

            start_time = time.time()
            processing_metadata = ProcessingMetadata()

            # Step 1: Pose Detection
            logger.info(f"[PROCESS] Starting pose detection for analysis {analysis_id}")
            logger.info(f"[PROCESS] File path: {analysis.file_path}")
            logger.info(f"[PROCESS] File exists: {os.path.exists(analysis.file_path)}")
            pose_start = time.time()
            
            pose_result = self.pose_analyzer.analyze_image(analysis.file_path)
            processing_metadata.pose_detection_time = time.time() - pose_start
            
            if not pose_result.get('success'):
                analysis.update_status('failed', error=pose_result.get('error', 'Pose detection failed'))
                return False, "Pose detection failed", None
            
            analysis.pose_data = pose_result['pose_data']
            analysis.update_status('processing', 'angle_calculation')
            
            # Step 2: Angle Calculation
            logger.info(f"Calculating angles for analysis {analysis_id}")
            angle_start = time.time()
            
            angle_result = self.angle_calculator.calculate_all_angles(analysis.pose_data)
            processing_metadata.analysis_time = time.time() - angle_start
            
            if angle_result.get('success'):
                analysis.angle_analysis = angle_result['angle_analysis']
            
            analysis.update_status('processing', 'shot_classification')
            
            # Step 3: Shot Classification
            logger.info(f"Classifying shot for analysis {analysis_id}")
            classification_start = time.time()

            classification_result = self.shot_classifier.classify_shot(
                analysis.file_path,  # Pass image path instead of pose data
                analysis.pose_data,
                analysis.angle_analysis
            )
            processing_metadata.classification_time = time.time() - classification_start

            if classification_result.get('success'):
                analysis.shot_classification = classification_result['shot_classification']
            
            analysis.update_status('processing', 'scoring')
            
            # Step 4: Technique Scoring
            logger.info(f"Calculating technique scores for analysis {analysis_id}")
            
            technique_scores = self._calculate_technique_scores(
                pose_result, angle_result, classification_result
            )
            analysis.technique_scores = technique_scores
            analysis.calculate_overall_score()
            
            # Step 5: Generate Summary
            analysis.analysis_summary = self._generate_analysis_summary(analysis)
            
            # Complete processing metadata
            processing_metadata.processing_time = time.time() - start_time
            processing_metadata.model_version = "1.0"
            processing_metadata.algorithm_version = "1.0"
            processing_metadata.image_quality = self._assess_image_quality(pose_result)
            
            if analysis.file_type == 'image':
                resolution = pose_result.get('frame_dimensions', {})
                processing_metadata.resolution = f"{resolution.get('width', 0)}x{resolution.get('height', 0)}"
            
            analysis.processing_metadata = processing_metadata
            
            # Update final status
            analysis.update_status('completed', 'completed')

            # Note: Feedback now generated on-demand via Gemini AI
            # Old hardcoded feedback service removed
            # Users can request AI coaching via GET /api/analysis/{id}/gemini-feedback

            # Update user statistics (legacy)
            analysis.user.update_stats(analysis)
            
            # Update advanced analytics
            try:
                from app.services.advanced_analytics_service import advanced_analytics_service
                analytics_success, analytics_message = advanced_analytics_service.update_player_analytics(analysis)
                if analytics_success:
                    logger.info(f"Advanced analytics updated for analysis {analysis_id}")
                else:
                    logger.warning(f"Failed to update advanced analytics: {analytics_message}")
            except Exception as e:
                logger.error(f"Error updating advanced analytics: {e}")
            
            logger.info(f"Analysis completed successfully: {analysis_id}")
            
            return True, "Analysis completed successfully", analysis.to_dict(include_detailed=True)
            
        except Exception as e:
            import traceback
            error_traceback = traceback.format_exc()
            logger.error(f"[PROCESS] Error processing analysis {analysis_id}: {e}")
            logger.error(f"[PROCESS] Traceback:\n{error_traceback}")

            # Update analysis with error status
            try:
                analysis = Analysis.objects(id=analysis_id).first()
                if analysis:
                    error_msg = f"{type(e).__name__}: {str(e)}"
                    logger.error(f"[PROCESS] Updating analysis {analysis_id} to failed status with error: {error_msg}")
                    analysis.update_status('failed', error=error_msg)
                    logger.info(f"[PROCESS] Analysis {analysis_id} marked as failed")
            except Exception as update_error:
                logger.error(f"[PROCESS] Failed to update analysis status: {update_error}")

            return False, f"Analysis processing failed: {str(e)}", None
    
    def _calculate_technique_scores(self, pose_result: Dict, angle_result: Dict, 
                                  classification_result: Dict) -> TechniqueScores:
        """Calculate comprehensive technique scores using actual model results and shot standards"""
        try:
            # Get actual model confidence (primary scoring factor)
            classification_confidence = 0.0
            predicted_shot = None
            if classification_result.get('success') and classification_result.get('shot_classification'):
                classification_confidence = classification_result['shot_classification'].confidence * 100
                predicted_shot = classification_result['shot_classification'].predicted_shot
            
            # Get shot standards for comparison
            shot_standards = {}
            if predicted_shot:
                try:
                    from app.ai.model_loader import model_loader
                    all_standards = model_loader.load_shot_standards()
                    shot_standards = all_standards.get(predicted_shot, {})
                except Exception as e:
                    logger.error(f"Error loading shot standards: {e}")
            
            # Base scores from pose quality and model confidence
            pose_quality = pose_result.get('pose_quality', {})
            pose_score = pose_quality.get('pose_quality_score', 50.0)
            
            # Angle-based scoring with shot standard comparison
            balance_score = angle_result.get('balance_score', 50.0) if angle_result.get('success') else 50.0
            
            # Enhanced technique scoring using shot standards
            technique_score = self._calculate_technique_with_standards(
                angle_result, shot_standards, pose_score
            )
            
            # Timing score based on model confidence and pose clarity
            timing_score = max(30, min(100, (classification_confidence * 0.8 + pose_score * 0.2)))
            
            # Power score based on shot type standards and biomechanics
            power_score = self._calculate_power_score_with_standards(
                classification_result, angle_result, shot_standards
            )
            
            # Accuracy score directly from model confidence
            accuracy_score = classification_confidence
            
            # Stance and footwork scores based on standards comparison
            stance_score = self._calculate_stance_score(angle_result, shot_standards, pose_score)
            footwork_score = balance_score
            
            # Bat swing score from timing and technique
            bat_swing_score = (timing_score * 0.6 + technique_score * 0.4)
            
            # Follow through score from technique and power
            follow_through_score = (technique_score * 0.5 + power_score * 0.5)
            
            # Head position score from pose quality
            head_position_score = pose_score
            
            # Calculate weighted overall rating using actual scores
            overall_score = (
                technique_score * 0.30 +      # Increased weight for technique
                accuracy_score * 0.25 +       # Model confidence is key
                timing_score * 0.15 +
                power_score * 0.15 +
                balance_score * 0.15
            )
            
            # Determine overall rating category
            if overall_score >= 85:
                overall_rating = 'Excellent'
            elif overall_score >= 75:
                overall_rating = 'Good'
            elif overall_score >= 60:
                overall_rating = 'Average'
            elif overall_score >= 45:
                overall_rating = 'Below Average'
            else:
                overall_rating = 'Poor'
            
            return TechniqueScores(
                technique_score=round(technique_score, 1),
                balance_score=round(balance_score, 1),
                timing_score=round(timing_score, 1),
                power_score=round(power_score, 1),
                accuracy_score=round(accuracy_score, 1),
                stance_score=round(stance_score, 1),
                footwork_score=round(footwork_score, 1),
                bat_swing_score=round(bat_swing_score, 1),
                follow_through_score=round(follow_through_score, 1),
                head_position_score=round(head_position_score, 1),
                overall_rating=overall_rating
            )
            
        except Exception as e:
            logger.error(f"Error calculating technique scores: {e}")
            return TechniqueScores(
                technique_score=50.0,
                balance_score=50.0,
                timing_score=50.0,
                power_score=50.0,
                accuracy_score=50.0,
                overall_rating='Average'
            )
    
    def _calculate_technique_with_standards(self, angle_result: Dict, shot_standards: Dict, pose_score: float) -> float:
        """Calculate technique score by comparing angles with shot standards"""
        try:
            if not angle_result.get('success') or not shot_standards:
                return pose_score
            
            angle_analysis = angle_result.get('angle_analysis')
            if not angle_analysis:
                return pose_score
            
            # Compare key angles with standards
            score_components = []
            
            # Check stance width (approximate from pose)
            if 'stance_width' in shot_standards:
                # This would need pose-based calculation - using balance as proxy
                balance_score = angle_result.get('balance_score', 50.0)
                score_components.append(balance_score)
            
            # Check shoulder alignment
            if hasattr(angle_analysis, 'shoulder_alignment'):
                shoulder_std = shot_standards.get('shoulder_alignment', {})
                if shoulder_std:
                    alignment_score = self._score_angle_against_standard(
                        angle_analysis.shoulder_alignment, shoulder_std
                    )
                    score_components.append(alignment_score)
            
            # Check elbow angle
            if hasattr(angle_analysis, 'left_elbow_angle') or hasattr(angle_analysis, 'right_elbow_angle'):
                elbow_std = shot_standards.get('elbow_angle', {})
                if elbow_std:
                    left_elbow = getattr(angle_analysis, 'left_elbow_angle', 0)
                    right_elbow = getattr(angle_analysis, 'right_elbow_angle', 0)
                    # Use the dominant arm (higher angle typically)
                    elbow_angle = max(left_elbow, right_elbow)
                    elbow_score = self._score_angle_against_standard(elbow_angle, elbow_std)
                    score_components.append(elbow_score)
            
            if score_components:
                return sum(score_components) / len(score_components)
            else:
                return pose_score
                
        except Exception as e:
            logger.error(f"Error calculating technique with standards: {e}")
            return pose_score
    
    def _calculate_stance_score(self, angle_result: Dict, shot_standards: Dict, pose_score: float) -> float:
        """Calculate stance score based on standards"""
        try:
            if not angle_result.get('success') or not shot_standards:
                return pose_score
            
            # Use balance score as primary stance indicator
            balance_score = angle_result.get('balance_score', 50.0)
            
            # Apply difficulty modifier from shot standards
            difficulty = shot_standards.get('difficulty_level', 5)
            difficulty_modifier = (10 - difficulty) * 2  # Easier shots get bonus
            
            return min(100, max(0, balance_score + difficulty_modifier))
            
        except Exception as e:
            logger.error(f"Error calculating stance score: {e}")
            return pose_score
    
    def _score_angle_against_standard(self, actual_angle: float, standard: Dict) -> float:
        """Score an angle against its standard range"""
        try:
            ideal = standard.get('ideal', 0)
            min_val = standard.get('min', ideal - 20)
            max_val = standard.get('max', ideal + 20)
            tolerance = standard.get('tolerance', 10)
            
            # Perfect score if within tolerance of ideal
            if abs(actual_angle - ideal) <= tolerance:
                return 100.0
            
            # Good score if within min-max range
            if min_val <= actual_angle <= max_val:
                # Linear scoring within range
                range_size = max_val - min_val
                distance_from_ideal = abs(actual_angle - ideal)
                score = 100 - (distance_from_ideal / range_size) * 30
                return max(70, score)
            
            # Lower score if outside range
            if actual_angle < min_val:
                deviation = min_val - actual_angle
            else:
                deviation = actual_angle - max_val
            
            # Exponential penalty for being outside range
            penalty = min(50, deviation * 2)
            return max(20, 70 - penalty)
            
        except Exception as e:
            logger.error(f"Error scoring angle against standard: {e}")
            return 50.0
    
    def _calculate_power_score_with_standards(self, classification_result: Dict, angle_result: Dict, shot_standards: Dict) -> float:
        """Calculate power score using shot standards and biomechanics"""
        try:
            base_power = 50.0
            
            if not classification_result.get('success'):
                return base_power
            
            shot_classification = classification_result.get('shot_classification')
            if not shot_classification:
                return base_power
            
            # Get expected power from shot standards
            expected_power = shot_standards.get('shot_power', 'Moderate')
            
            # Base score from shot type
            power_mapping = {
                'Aggressive': 80,
                'Moderate': 60,
                'Defensive': 40
            }
            base_power = power_mapping.get(expected_power, 60)
            
            # Adjust based on model confidence
            confidence_bonus = (shot_classification.confidence - 0.5) * 40
            base_power += confidence_bonus
            
            # Adjust based on balance and biomechanics
            if angle_result.get('success'):
                balance_score = angle_result.get('balance_score', 50.0)
                balance_adjustment = (balance_score - 50) * 0.4
                base_power += balance_adjustment
            
            return max(0, min(100, base_power))
            
        except Exception as e:
            logger.error(f"Error calculating power score with standards: {e}")
            return 50.0

    def _calculate_power_score(self, classification_result: Dict, angle_result: Dict) -> float:
        """Calculate power score based on shot type and biomechanics"""
        try:
            base_power = 50.0
            
            if not classification_result.get('success'):
                return base_power
            
            shot_classification = classification_result.get('shot_classification')
            if not shot_classification:
                return base_power
            
            # Adjust based on shot power type
            shot_power = shot_classification.shot_power
            if shot_power == 'Aggressive':
                base_power += 20
            elif shot_power == 'Defensive':
                base_power -= 10
            
            # Adjust based on balance and weight distribution
            if angle_result.get('success'):
                balance_score = angle_result.get('balance_score', 50.0)
                power_adjustment = (balance_score - 50) * 0.3
                base_power += power_adjustment
            
            return max(0, min(100, base_power))
            
        except Exception as e:
            logger.error(f"Error calculating power score: {e}")
            return 50.0
    
    def _assess_image_quality(self, pose_result: Dict) -> str:
        """Assess image quality based on pose detection results"""
        try:
            pose_quality = pose_result.get('pose_quality', {})
            quality_score = pose_quality.get('pose_quality_score', 0)
            
            if quality_score >= 80:
                return 'High'
            elif quality_score >= 60:
                return 'Medium'
            else:
                return 'Low'
                
        except:
            return 'Medium'
    
    def _generate_analysis_summary(self, analysis: Analysis) -> str:
        """Generate analysis summary text"""
        try:
            summary_parts = []
            
            # Shot identification
            if analysis.shot_classification:
                shot_name = analysis.shot_classification.predicted_shot
                confidence = analysis.shot_classification.confidence
                summary_parts.append(
                    f"Shot identified as {shot_name} with {confidence*100:.1f}% confidence."
                )
            
            # Overall performance
            if analysis.overall_score:
                summary_parts.append(
                    f"Overall technique score: {analysis.overall_score:.1f}/100."
                )
            
            # Key strengths and areas for improvement
            if analysis.technique_scores:
                scores = analysis.technique_scores
                best_aspect = max([
                    ('technique', scores.technique_score),
                    ('balance', scores.balance_score),
                    ('timing', scores.timing_score),
                    ('power', scores.power_score),
                    ('accuracy', scores.accuracy_score)
                ], key=lambda x: x[1])
                
                weakest_aspect = min([
                    ('technique', scores.technique_score),
                    ('balance', scores.balance_score),
                    ('timing', scores.timing_score),
                    ('power', scores.power_score),
                    ('accuracy', scores.accuracy_score)
                ], key=lambda x: x[1])
                
                summary_parts.append(
                    f"Strongest aspect: {best_aspect[0]} ({best_aspect[1]:.1f}/100)."
                )
                summary_parts.append(
                    f"Area for improvement: {weakest_aspect[0]} ({weakest_aspect[1]:.1f}/100)."
                )
            
            return " ".join(summary_parts)
            
        except Exception as e:
            logger.error(f"Error generating analysis summary: {e}")
            return "Analysis completed successfully."
    
    def get_analysis(self, analysis_id: str, user_id: str = None) -> Tuple[bool, str, Optional[Dict[str, Any]]]:
        """
        Get analysis by ID
        
        Args:
            analysis_id: Analysis ID
            user_id: Optional user ID for ownership check
            
        Returns:
            Tuple of (success, message, analysis_data)
        """
        try:
            query = Analysis.objects(id=analysis_id)
            if user_id:
                query = query.filter(user=user_id)
            
            analysis = query.first()
            if not analysis:
                return False, "Analysis not found", None
            
            # Increment view count
            analysis.increment_view_count()
            
            return True, "Analysis retrieved successfully", analysis.to_dict(include_detailed=True)
            
        except Exception as e:
            logger.error(f"Error retrieving analysis: {e}")
            return False, "Failed to retrieve analysis", None
    
    def get_user_analyses(self, user_id: str, limit: int = 20, skip: int = 0, 
                         status_filter: str = None) -> Tuple[bool, str, List[Dict[str, Any]]]:
        """
        Get analyses for a user
        
        Args:
            user_id: User ID
            limit: Number of analyses to return
            skip: Number of analyses to skip
            status_filter: Optional status filter
            
        Returns:
            Tuple of (success, message, analyses_list)
        """
        try:
            user = User.objects(id=user_id).first()
            if not user:
                return False, "User not found", []
            
            analyses = Analysis.get_user_analyses(user, limit, skip, status_filter)
            analyses_data = [analysis.to_dict() for analysis in analyses]
            
            return True, f"Retrieved {len(analyses_data)} analyses", analyses_data
            
        except Exception as e:
            logger.error(f"Error retrieving user analyses: {e}")
            return False, "Failed to retrieve analyses", []
    
    def delete_analysis(self, analysis_id: str, user_id: str) -> Tuple[bool, str]:
        """
        Delete analysis
        
        Args:
            analysis_id: Analysis ID
            user_id: User ID for ownership check
            
        Returns:
            Tuple of (success, message)
        """
        try:
            analysis = Analysis.objects(id=analysis_id, user=user_id).first()
            if not analysis:
                return False, "Analysis not found"
            
            # Delete associated files
            if analysis.file_path:
                self.storage_service.delete_file(analysis.file_path)
            
            # Delete feedback if exists
            if analysis.feedback:
                analysis.feedback.delete()
            
            # Delete analysis
            analysis.delete()
            
            logger.info(f"Analysis deleted: {analysis_id}")
            
            return True, "Analysis deleted successfully"
            
        except Exception as e:
            logger.error(f"Error deleting analysis: {e}")
            return False, "Failed to delete analysis"
    
    def update_analysis(self, analysis_id: str, user_id: str, 
                       update_data: Dict[str, Any]) -> Tuple[bool, str, Optional[Dict[str, Any]]]:
        """
        Update analysis metadata
        
        Args:
            analysis_id: Analysis ID
            user_id: User ID for ownership check
            update_data: Data to update
            
        Returns:
            Tuple of (success, message, updated_analysis)
        """
        try:
            analysis = Analysis.objects(id=analysis_id, user=user_id).first()
            if not analysis:
                return False, "Analysis not found", None
            
            # Update allowed fields
            updatable_fields = ['title', 'description', 'is_favorite', 'user_notes']
            
            for field in updatable_fields:
                if field in update_data:
                    setattr(analysis, field, update_data[field])
            
            analysis.save()
            
            return True, "Analysis updated successfully", analysis.to_dict()
            
        except Exception as e:
            logger.error(f"Error updating analysis: {e}")
            return False, "Failed to update analysis", None
    
    def get_analysis_statistics(self) -> Dict[str, Any]:
        """Get global analysis statistics"""
        try:
            total_analyses = Analysis.objects.count()
            completed_analyses = Analysis.objects(status='completed').count()
            failed_analyses = Analysis.objects(status='failed').count()
            pending_analyses = Analysis.objects(status__in=['pending', 'processing']).count()
            
            # Get average scores
            completed_with_scores = Analysis.objects(
                status='completed', 
                overall_score__exists=True
            )
            
            if completed_with_scores.count() > 0:
                avg_score = sum(a.overall_score for a in completed_with_scores) / completed_with_scores.count()
            else:
                avg_score = 0
            
            # Get shot type distribution
            shot_distribution = {}
            for analysis in Analysis.objects(status='completed', shot_classification__exists=True):
                shot_name = analysis.shot_classification.predicted_shot
                shot_distribution[shot_name] = shot_distribution.get(shot_name, 0) + 1
            
            return {
                'total_analyses': total_analyses,
                'completed_analyses': completed_analyses,
                'failed_analyses': failed_analyses,
                'pending_analyses': pending_analyses,
                'success_rate': (completed_analyses / total_analyses * 100) if total_analyses > 0 else 0,
                'average_score': round(avg_score, 2),
                'shot_distribution': shot_distribution
            }
            
        except Exception as e:
            logger.error(f"Error getting analysis statistics: {e}")
            return {}
    
    def reprocess_analysis(self, analysis_id: str) -> Tuple[bool, str]:
        """
        Reprocess a failed or outdated analysis
        
        Args:
            analysis_id: Analysis ID to reprocess
            
        Returns:
            Tuple of (success, message)
        """
        try:
            analysis = Analysis.objects(id=analysis_id).first()
            if not analysis:
                return False, "Analysis not found"
            
            if analysis.status == 'processing':
                return False, "Analysis is already being processed"
            
            # Reset analysis state
            analysis.status = 'pending'
            analysis.processing_stage = 'uploaded'
            analysis.error_message = None
            analysis.retry_count = (analysis.retry_count or 0) + 1
            
            if analysis.retry_count > 3:
                return False, "Maximum retry attempts exceeded"
            
            analysis.save()
            
            # Reprocess
            return self.process_analysis(analysis_id)
            
        except Exception as e:
            logger.error(f"Error reprocessing analysis: {e}")
            
    # Sharing functionality
    
    def can_user_access_analysis(self, analysis_id: str, user_id: str, require_owner: bool = False) -> bool:
        """
        Check if a user can access an analysis
        
        Args:
            analysis_id: ID of the analysis
            user_id: ID of the user
            require_owner: If True, user must be the owner
            
        Returns:
            Boolean indicating if user can access the analysis
        """
        try:
            analysis = Analysis.objects(id=analysis_id).first()
            
            if not analysis:
                return False
                
            # Check if user is admin (would have full access)
            user = User.objects(id=user_id).first()
            if user and user.role == 'admin':
                return True
                
            # Check if user is owner
            if str(analysis.user_id) == user_id:
                return True
                
            # If we require owner and user isn't owner, deny access
            if require_owner:
                return False
                
            # Check if analysis is public or shared with this user
            if getattr(analysis, 'is_public', False):
                return True
                
            # Check if there are any share settings that include this user
            # This would require a Share model which we'll assume exists
            share_exists = self.db.shares.find_one({
                'analysis_id': ObjectId(analysis_id),
                'shared_with': user_id,
                'expires_at': {'$gt': datetime.datetime.now()}
            })
            
            return share_exists is not None
            
        except Exception as e:
            logger.error(f"Error checking access permission: {e}")
            return False
    
    def save_share_settings(self, analysis_id: str, user_id: str, share_token: str,
                           is_public: bool = False, expires_at: Optional[datetime.datetime] = None,
                           allow_download: bool = True, allow_feedback: bool = False,
                           password: Optional[str] = None) -> str:
        """
        Save share settings for an analysis
        
        Args:
            analysis_id: ID of the analysis
            user_id: ID of the user sharing
            share_token: Generated share token
            is_public: Whether share is public
            expires_at: When share expires
            allow_download: Whether to allow downloads
            allow_feedback: Whether to allow feedback
            password: Optional password protection
            
        Returns:
            ID of the share record
        """
        try:
            # First check if there's already a share with this token
            existing_share = self.db.shares.find_one({'share_token': share_token})
            if existing_share:
                # Update existing share
                self.db.shares.update_one(
                    {'share_token': share_token},
                    {'$set': {
                        'is_public': is_public,
                        'expires_at': expires_at,
                        'allow_download': allow_download,
                        'allow_feedback': allow_feedback,
                        'password': password,
                        'updated_at': datetime.datetime.now()
                    }}
                )
                return str(existing_share['_id'])
            
            # Create new share record
            share_id = self.db.shares.insert_one({
                'analysis_id': ObjectId(analysis_id),
                'user_id': ObjectId(user_id),
                'share_token': share_token,
                'is_public': is_public,
                'expires_at': expires_at,
                'allow_download': allow_download,
                'allow_feedback': allow_feedback,
                'password': password,
                'view_count': 0,
                'created_at': datetime.datetime.now(),
                'updated_at': datetime.datetime.now()
            }).inserted_id
            
            # Update the analysis to mark it as shared if it's public
            if is_public:
                Analysis.objects(id=analysis_id).update_one(set__is_public=True)
                
            return str(share_id)
            
        except Exception as e:
            logger.error(f"Error saving share settings: {e}")
            raise
    
    def get_share_info(self, share_token: str) -> Optional[Dict[str, Any]]:
        """
        Get share information for a token
        
        Args:
            share_token: The share token
            
        Returns:
            Share information or None if not found or expired
        """
        try:
            share = self.db.shares.find_one({
                'share_token': share_token,
                '$or': [
                    {'expires_at': {'$gt': datetime.datetime.now()}},
                    {'expires_at': None}
                ]
            })
            
            if not share:
                return None
                
            return {
                'share_id': str(share['_id']),
                'analysis_id': str(share['analysis_id']),
                'user_id': str(share['user_id']),
                'is_public': share['is_public'],
                'allow_download': share['allow_download'],
                'allow_feedback': share['allow_feedback'],
                'expires_at': share.get('expires_at'),
                'password': share.get('password'),
                'view_count': share.get('view_count', 0),
                'created_at': share['created_at'],
                'updated_at': share['updated_at']
            }
            
        except Exception as e:
            logger.error(f"Error getting share info: {e}")
            return None
    
    def increment_share_view_count(self, share_token: str) -> None:
        """
        Increment view count for a share
        
        Args:
            share_token: The share token
        """
        try:
            self.db.shares.update_one(
                {'share_token': share_token},
                {'$inc': {'view_count': 1}}
            )
        except Exception as e:
            logger.error(f"Error incrementing view count: {e}")
    
    def get_share_stats(self, analysis_id: str) -> Dict[str, int]:
        """
        Get sharing statistics for an analysis
        
        Args:
            analysis_id: ID of the analysis
            
        Returns:
            Dictionary with sharing statistics
        """
        try:
            # Find all shares for this analysis
            pipeline = [
                {'$match': {'analysis_id': ObjectId(analysis_id)}},
                {'$group': {
                    '_id': None,
                    'total_views': {'$sum': '$view_count'},
                    'share_count': {'$sum': 1}
                }}
            ]
            
            result = list(self.db.shares.aggregate(pipeline))
            
            if result:
                stats = result[0]
                return {
                    'views': stats.get('total_views', 0),
                    'shares': stats.get('share_count', 0)
                }
            else:
                return {'views': 0, 'shares': 0}
                
        except Exception as e:
            logger.error(f"Error getting share stats: {e}")
            return {'views': 0, 'shares': 0}
            return False, "Failed to reprocess analysis"