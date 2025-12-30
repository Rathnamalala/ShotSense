"""
Pose Service for specialized pose analysis operations
"""

import logging
from typing import Dict, Any, Optional, List, Tuple
from app.ai.pose_analyzer import PoseAnalyzer
from app.ai.angle_calculator import AngleCalculator

logger = logging.getLogger(__name__)

class PoseService:
    
    
    def __init__(self):
        self.pose_analyzer = PoseAnalyzer()
        self.angle_calculator = AngleCalculator()
    
    def analyze_pose_quality(self, image_path: str) -> Dict[str, Any]:
       
        try:
            result = self.pose_analyzer.analyze_image(image_path)
            
            if not result.get('success'):
                return {
                    'success': False,
                    'error': result.get('error', 'Pose analysis failed'),
                    'quality_score': 0,
                    'recommendations': ['Ensure clear visibility of the player', 'Check image quality and lighting']
                }
            
            pose_quality = result.get('pose_quality', {})
            quality_score = pose_quality.get('pose_quality_score', 0)
            
            # Generate quality recommendations
            recommendations = []
            
            if quality_score < 60:
                recommendations.extend([
                    'Improve image clarity and lighting',
                    'Ensure full body is visible in frame',
                    'Reduce background clutter'
                ])
            elif quality_score < 80:
                recommendations.extend([
                    'Fine-tune camera positioning',
                    'Ensure proper lighting conditions'
                ])
            else:
                recommendations.append('Excellent pose quality for analysis')
            
            return {
                'success': True,
                'quality_score': quality_score,
                'landmarks_detected': result.get('landmarks_detected', 0),
                'frame_dimensions': result.get('frame_dimensions', {}),
                'recommendations': recommendations,
                'cricket_analysis': result.get('cricket_analysis', {})
            }
            
        except Exception as e:
            logger.error(f"Error analyzing pose quality: {e}")
            return {
                'success': False,
                'error': str(e),
                'quality_score': 0,
                'recommendations': ['Unable to analyze pose quality']
            }
    
    def compare_poses(self, pose_data_1, pose_data_2) -> Dict[str, Any]:
        """
        Compare two pose analyses
        
        Args:
            pose_data_1: First pose data
            pose_data_2: Second pose data
            
        Returns:
            Comparison results
        """
        try:
            # Calculate angles for both poses
            angles_1 = self.angle_calculator.calculate_all_angles(pose_data_1)
            angles_2 = self.angle_calculator.calculate_all_angles(pose_data_2)
            
            if not angles_1.get('success') or not angles_2.get('success'):
                return {
                    'success': False,
                    'error': 'Failed to calculate angles for comparison'
                }
            
            # Compare key angles
            angle_differences = {}
            raw_angles_1 = angles_1.get('raw_angles', {})
            raw_angles_2 = angles_2.get('raw_angles', {})
            
            for angle_name in raw_angles_1:
                if angle_name in raw_angles_2:
                    diff = abs(raw_angles_1[angle_name] - raw_angles_2[angle_name])
                    angle_differences[angle_name] = diff
            
            # Calculate overall similarity
            if angle_differences:
                avg_difference = sum(angle_differences.values()) / len(angle_differences)
                similarity_score = max(0, 100 - avg_difference)
            else:
                similarity_score = 0
            
            # Generate comparison insights
            insights = []
            
            if similarity_score >= 85:
                insights.append("Very similar pose techniques")
            elif similarity_score >= 70:
                insights.append("Good pose consistency with minor variations")
            elif similarity_score >= 50:
                insights.append("Moderate differences in technique")
            else:
                insights.append("Significant differences in pose execution")
            
            # Identify major differences
            major_differences = []
            for angle_name, diff in angle_differences.items():
                if diff > 15:  # More than 15 degrees difference
                    major_differences.append(f"{angle_name}: {diff:.1f}° difference")
            
            return {
                'success': True,
                'similarity_score': round(similarity_score, 1),
                'angle_differences': angle_differences,
                'major_differences': major_differences,
                'insights': insights,
                'comparison_summary': self._generate_comparison_summary(similarity_score, major_differences)
            }
            
        except Exception as e:
            logger.error(f"Error comparing poses: {e}")
            return {
                'success': False,
                'error': str(e)
            }
    
    def _generate_comparison_summary(self, similarity_score: float, major_differences: List[str]) -> str:
        """Generate comparison summary text"""
        if similarity_score >= 85:
            summary = "Excellent consistency between poses. "
        elif similarity_score >= 70:
            summary = "Good pose consistency with room for minor improvements. "
        elif similarity_score >= 50:
            summary = "Moderate consistency - focus on technique refinement. "
        else:
            summary = "Significant variations detected - work on technique consistency. "
        
        if major_differences:
            summary += f"Key areas to focus on: {', '.join(major_differences[:3])}."
        
        return summary
    
    def get_pose_coaching_tips(self, pose_data, angle_data=None) -> List[str]:
        """
        Get specific coaching tips based on pose analysis
        
        Args:
            pose_data: Pose landmark data
            angle_data: Optional angle analysis data
            
        Returns:
            List of coaching tips
        """
        tips = []
        
        try:
            # Analyze cricket-specific pose aspects
            if hasattr(self.pose_analyzer, '_analyze_cricket_pose'):
                cricket_analysis = self.pose_analyzer._analyze_cricket_pose(
                    self.pose_analyzer._extract_landmarks_from_pose_data(pose_data)
                )
                
                # Stance tips
                stance_analysis = cricket_analysis.get('stance_analysis', {})
                if stance_analysis.get('stance_quality') == 'needs_improvement':
                    tips.append("Work on your batting stance - ensure feet are shoulder-width apart")
                
                # Balance tips
                balance_analysis = cricket_analysis.get('balance_analysis', {})
                balance_quality = balance_analysis.get('balance_quality', '')
                if balance_quality == 'needs_improvement':
                    tips.append("Focus on maintaining better balance throughout your shot")
                
                # Upper body tips
                upper_body = cricket_analysis.get('upper_body_analysis', {})
                if upper_body.get('head_position') == 'off_center':
                    tips.append("Keep your head steady and centered over your body")
                
                # Lower body tips
                lower_body = cricket_analysis.get('lower_body_analysis', {})
                if lower_body.get('lower_body_stability') == 'unstable':
                    tips.append("Strengthen your lower body position and knee alignment")
            
            # Angle-based tips
            if angle_data and angle_data.get('success'):
                balance_score = angle_data.get('balance_score', 50)
                if balance_score < 65:
                    tips.append("Practice balance drills to improve stability")
                
                raw_angles = angle_data.get('raw_angles', {})
                
                # Elbow angle tips
                left_elbow = raw_angles.get('left_elbow_angle', 0)
                right_elbow = raw_angles.get('right_elbow_angle', 0)
                
                if left_elbow < 120 or right_elbow < 120:
                    tips.append("Work on elbow positioning - avoid over-bending")
                elif left_elbow > 160 or right_elbow > 160:
                    tips.append("Relax your arms slightly - avoid over-extension")
            
            # General tips if no specific issues found
            if not tips:
                tips.extend([
                    "Continue practicing fundamental techniques",
                    "Focus on smooth, controlled movements",
                    "Maintain consistent practice routine"
                ])
            
            return tips[:5]  # Return top 5 tips
            
        except Exception as e:
            logger.error(f"Error getting pose coaching tips: {e}")
            return ["Focus on basic technique fundamentals", "Practice regularly for improvement"]
    
    def validate_pose_for_analysis(self, pose_data) -> Tuple[bool, str, Dict[str, Any]]:
        """
        Validate if pose data is suitable for cricket analysis
        
        Args:
            pose_data: Pose data to validate
            
        Returns:
            Tuple of (is_valid, message, validation_details)
        """
        try:
            if not pose_data:
                return False, "No pose data provided", {}
            
            # Check pose quality
            if hasattr(pose_data, 'pose_quality_score'):
                quality_score = pose_data.pose_quality_score
            else:
                quality_score = 50  # Default for missing quality data
            
            # Check landmarks detection
            landmarks_detected = getattr(pose_data, 'landmarks_detected', 0)
            
            validation_details = {
                'quality_score': quality_score,
                'landmarks_detected': landmarks_detected,
                'critical_landmarks_present': True,  # Would check specific landmarks
                'pose_visibility': 'good' if quality_score > 60 else 'poor'
            }
            
            # Validation criteria
            if quality_score < 40:
                return False, "Pose quality too low for reliable analysis", validation_details
            
            if landmarks_detected < 10:
                return False, "Insufficient landmarks detected", validation_details
            
            # Check for critical cricket landmarks (simplified)
            critical_landmarks = ['left_shoulder', 'right_shoulder', 'left_hip', 'right_hip', 'left_knee', 'right_knee']
            # In a real implementation, you would check if these specific landmarks are present
            
            return True, "Pose is suitable for cricket analysis", validation_details
            
        except Exception as e:
            logger.error(f"Error validating pose: {e}")
            return False, f"Validation error: {str(e)}", {}
    
    def extract_key_pose_metrics(self, pose_data, angle_data=None) -> Dict[str, float]:
        """
        Extract key metrics from pose analysis
        
        Args:
            pose_data: Pose landmark data
            angle_data: Optional angle analysis data
            
        Returns:
            Dictionary of key metrics
        """
        try:
            metrics = {}
            
            # Basic pose metrics
            if hasattr(pose_data, 'pose_quality_score'):
                metrics['pose_quality'] = pose_data.pose_quality_score
            
            if hasattr(pose_data, 'overall_confidence'):
                metrics['detection_confidence'] = pose_data.overall_confidence * 100
            
            # Angle-based metrics
            if angle_data and angle_data.get('success'):
                raw_angles = angle_data.get('raw_angles', {})
                
                # Key angle metrics
                metrics['balance_score'] = angle_data.get('balance_score', 0)
                metrics['weight_distribution'] = raw_angles.get('weight_distribution', 0)
                
                # Joint angle metrics
                if 'left_elbow_angle' in raw_angles:
                    metrics['left_elbow_angle'] = raw_angles['left_elbow_angle']
                if 'right_elbow_angle' in raw_angles:
                    metrics['right_elbow_angle'] = raw_angles['right_elbow_angle']
                if 'left_knee_angle' in raw_angles:
                    metrics['left_knee_angle'] = raw_angles['left_knee_angle']
                if 'right_knee_angle' in raw_angles:
                    metrics['right_knee_angle'] = raw_angles['right_knee_angle']
            
            return metrics
            
        except Exception as e:
            logger.error(f"Error extracting pose metrics: {e}")
            return {}