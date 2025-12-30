"""
Angle Calculator for Cricket Biomechanical Analysis
"""

import numpy as np
import logging
from typing import Dict, List, Tuple, Optional, Any
from dataclasses import dataclass
from app.models.analysis import AngleAnalysis

logger = logging.getLogger(__name__)

@dataclass
class Point3D:
    """3D point representation"""
    x: float
    y: float
    z: float = 0.0

class AngleCalculator:
    """Cricket-specific biomechanical angle calculations"""
    
    def __init__(self):
        self.angle_cache = {}
        logger.info("AngleCalculator initialized")
    
    def calculate_all_angles(self, pose_data) -> Dict[str, Any]:
        """Calculate all cricket-relevant angles from pose data"""
        try:
            if not pose_data:
                return self._create_empty_result()
            
            # Convert pose data to point format
            points = self._extract_points_from_pose_data(pose_data)
            
            if not points:
                return self._create_empty_result()
            
            # Calculate all angle types
            angles = {}
            
            # Upper body angles
            angles.update(self._calculate_upper_body_angles(points))
            
            # Lower body angles
            angles.update(self._calculate_lower_body_angles(points))
            
            # Cricket-specific angles
            angles.update(self._calculate_cricket_specific_angles(points))
            
            # Balance and weight distribution
            balance_metrics = self._calculate_balance_metrics(points)
            angles.update(balance_metrics)
            
            # Create AngleAnalysis object
            angle_analysis = self._create_angle_analysis(angles)
            
            return {
                'success': True,
                'angle_analysis': angle_analysis,
                'raw_angles': angles,
                'balance_score': balance_metrics.get('balance_score', 0.0)
            }
            
        except Exception as e:
            logger.error(f"Error calculating angles: {e}")
            return self._create_error_result(str(e))
    
    def _extract_points_from_pose_data(self, pose_data) -> Dict[str, Point3D]:
        """Extract 3D points from pose data"""
        try:
            points = {}
            
            # Convert pose data to dictionary if needed
            if hasattr(pose_data, 'to_mongo'):
                pose_dict = pose_data.to_mongo()
            else:
                pose_dict = pose_data
            
            # Extract key landmarks
            landmark_names = [
                'nose', 'left_eye', 'right_eye', 'left_ear', 'right_ear',
                'left_shoulder', 'right_shoulder', 'left_elbow', 'right_elbow',
                'left_wrist', 'right_wrist', 'left_hip', 'right_hip',
                'left_knee', 'right_knee', 'left_ankle', 'right_ankle',
                'left_foot', 'right_foot'
            ]
            
            for landmark_name in landmark_names:
                if landmark_name in pose_dict and pose_dict[landmark_name]:
                    landmark = pose_dict[landmark_name]
                    points[landmark_name] = Point3D(
                        x=landmark.get('x', 0.0),
                        y=landmark.get('y', 0.0),
                        z=landmark.get('z', 0.0)
                    )
            
            return points
            
        except Exception as e:
            logger.error(f"Error extracting points from pose data: {e}")
            return {}
    
    def _calculate_upper_body_angles(self, points: Dict[str, Point3D]) -> Dict[str, float]:
        """Calculate upper body biomechanical angles"""
        angles = {}
        
        try:
            # Shoulder angles (arm-torso angles)
            if all(key in points for key in ['left_shoulder', 'left_elbow', 'left_hip']):
                angles['left_shoulder_angle'] = self._calculate_joint_angle(
                    points['left_hip'], points['left_shoulder'], points['left_elbow']
                )
            
            if all(key in points for key in ['right_shoulder', 'right_elbow', 'right_hip']):
                angles['right_shoulder_angle'] = self._calculate_joint_angle(
                    points['right_hip'], points['right_shoulder'], points['right_elbow']
                )
            
            # Elbow angles
            if all(key in points for key in ['left_shoulder', 'left_elbow', 'left_wrist']):
                angles['left_elbow_angle'] = self._calculate_joint_angle(
                    points['left_shoulder'], points['left_elbow'], points['left_wrist']
                )
            
            if all(key in points for key in ['right_shoulder', 'right_elbow', 'right_wrist']):
                angles['right_elbow_angle'] = self._calculate_joint_angle(
                    points['right_shoulder'], points['right_elbow'], points['right_wrist']
                )
            
            # Spine angle (vertical alignment)
            if all(key in points for key in ['nose', 'left_shoulder', 'right_shoulder', 'left_hip', 'right_hip']):
                spine_angle = self._calculate_spine_angle(points)
                angles['spine_angle'] = spine_angle
            
            # Head angle (head position relative to shoulders)
            if all(key in points for key in ['nose', 'left_shoulder', 'right_shoulder']):
                head_angle = self._calculate_head_angle(points)
                angles['head_angle'] = head_angle
                
        except Exception as e:
            logger.error(f"Error calculating upper body angles: {e}")
        
        return angles
    
    def _calculate_lower_body_angles(self, points: Dict[str, Point3D]) -> Dict[str, float]:
        """Calculate lower body biomechanical angles"""
        angles = {}
        
        try:
            # Hip angles
            if all(key in points for key in ['left_shoulder', 'left_hip', 'left_knee']):
                angles['left_hip_angle'] = self._calculate_joint_angle(
                    points['left_shoulder'], points['left_hip'], points['left_knee']
                )
            
            if all(key in points for key in ['right_shoulder', 'right_hip', 'right_knee']):
                angles['right_hip_angle'] = self._calculate_joint_angle(
                    points['right_shoulder'], points['right_hip'], points['right_knee']
                )
            
            # Knee angles
            if all(key in points for key in ['left_hip', 'left_knee', 'left_ankle']):
                angles['left_knee_angle'] = self._calculate_joint_angle(
                    points['left_hip'], points['left_knee'], points['left_ankle']
                )
            
            if all(key in points for key in ['right_hip', 'right_knee', 'right_ankle']):
                angles['right_knee_angle'] = self._calculate_joint_angle(
                    points['right_hip'], points['right_knee'], points['right_ankle']
                )
            
            # Ankle angles
            if all(key in points for key in ['left_knee', 'left_ankle', 'left_foot']):
                angles['left_ankle_angle'] = self._calculate_joint_angle(
                    points['left_knee'], points['left_ankle'], points['left_foot']
                )
            
            if all(key in points for key in ['right_knee', 'right_ankle', 'right_foot']):
                angles['right_ankle_angle'] = self._calculate_joint_angle(
                    points['right_knee'], points['right_ankle'], points['right_foot']
                )
                
        except Exception as e:
            logger.error(f"Error calculating lower body angles: {e}")
        
        return angles
    
    def _calculate_cricket_specific_angles(self, points: Dict[str, Point3D]) -> Dict[str, float]:
        """Calculate cricket-specific biomechanical angles"""
        angles = {}
        
        try:
            # Batting stance angle (foot positioning)
            if all(key in points for key in ['left_foot', 'right_foot', 'left_hip', 'right_hip']):
                stance_angle = self._calculate_batting_stance_angle(points)
                angles['batting_stance_angle'] = stance_angle
            
            # Bat swing angle approximation (using arm positioning)
            if all(key in points for key in ['left_shoulder', 'left_wrist', 'right_shoulder', 'right_wrist']):
                bat_swing_angle = self._calculate_bat_swing_angle(points)
                angles['bat_swing_angle'] = bat_swing_angle
            
            # Shoulder alignment angle
            if all(key in points for key in ['left_shoulder', 'right_shoulder']):
                shoulder_alignment = self._calculate_shoulder_alignment_angle(points)
                angles['shoulder_alignment_angle'] = shoulder_alignment
                
        except Exception as e:
            logger.error(f"Error calculating cricket-specific angles: {e}")
        
        return angles
    
    def _calculate_balance_metrics(self, points: Dict[str, Point3D]) -> Dict[str, float]:
        """Calculate balance and weight distribution metrics"""
        metrics = {}
        
        try:
            # Center of mass calculation (approximated using hip midpoint)
            if all(key in points for key in ['left_hip', 'right_hip']):
                com_x = (points['left_hip'].x + points['right_hip'].x) / 2
                com_y = (points['left_hip'].y + points['right_hip'].y) / 2
                
                # Base of support (foot positions)
                if all(key in points for key in ['left_ankle', 'right_ankle']):
                    base_center_x = (points['left_ankle'].x + points['right_ankle'].x) / 2
                    
                    # Balance offset (horizontal)
                    balance_offset = abs(com_x - base_center_x)
                    
                    # Balance score (0-100, where 100 is perfect balance)
                    max_offset = 50  # pixels (adjust based on image resolution)
                    balance_score = max(0, 100 - (balance_offset / max_offset * 100))
                    metrics['balance_score'] = balance_score
                    
                    # Weight distribution (-1 = all on left, 0 = center, 1 = all on right)
                    foot_separation = abs(points['left_ankle'].x - points['right_ankle'].x)
                    if foot_separation > 0:
                        left_foot_x = points['left_ankle'].x
                        weight_distribution = (com_x - left_foot_x) / foot_separation * 2 - 1
                        metrics['weight_distribution'] = np.clip(weight_distribution, -1.0, 1.0)
                    else:
                        metrics['weight_distribution'] = 0.0
                        
        except Exception as e:
            logger.error(f"Error calculating balance metrics: {e}")
        
        return metrics
    
    def _calculate_joint_angle(self, point1: Point3D, joint: Point3D, point2: Point3D) -> float:
        """Calculate angle at a joint between three points"""
        try:
            # Create vectors from joint to the other two points
            vector1 = np.array([point1.x - joint.x, point1.y - joint.y, point1.z - joint.z])
            vector2 = np.array([point2.x - joint.x, point2.y - joint.y, point2.z - joint.z])
            
            # Calculate angle between vectors
            cos_angle = np.dot(vector1, vector2) / (np.linalg.norm(vector1) * np.linalg.norm(vector2))
            
            # Handle numerical errors
            cos_angle = np.clip(cos_angle, -1.0, 1.0)
            
            # Convert to degrees
            angle = np.arccos(cos_angle) * 180.0 / np.pi
            
            return float(angle)
            
        except Exception as e:
            logger.error(f"Error calculating joint angle: {e}")
            return 0.0
    
    def _calculate_spine_angle(self, points: Dict[str, Point3D]) -> float:
        """Calculate spine angle (deviation from vertical)"""
        try:
            # Use shoulder and hip midpoints to approximate spine
            shoulder_mid_x = (points['left_shoulder'].x + points['right_shoulder'].x) / 2
            shoulder_mid_y = (points['left_shoulder'].y + points['right_shoulder'].y) / 2
            
            hip_mid_x = (points['left_hip'].x + points['right_hip'].x) / 2
            hip_mid_y = (points['left_hip'].y + points['right_hip'].y) / 2
            
            # Calculate angle from vertical
            spine_vector = np.array([shoulder_mid_x - hip_mid_x, shoulder_mid_y - hip_mid_y])
            vertical_vector = np.array([0, -1])  # Pointing up
            
            cos_angle = np.dot(spine_vector, vertical_vector) / np.linalg.norm(spine_vector)
            cos_angle = np.clip(cos_angle, -1.0, 1.0)
            
            angle = np.arccos(cos_angle) * 180.0 / np.pi
            
            return float(angle)
            
        except Exception as e:
            logger.error(f"Error calculating spine angle: {e}")
            return 0.0
    
    def _calculate_head_angle(self, points: Dict[str, Point3D]) -> float:
        """Calculate head angle relative to shoulder line"""
        try:
            # Shoulder line
            shoulder_vector = np.array([
                points['right_shoulder'].x - points['left_shoulder'].x,
                points['right_shoulder'].y - points['left_shoulder'].y
            ])
            
            # Head position relative to shoulder midpoint
            shoulder_mid_x = (points['left_shoulder'].x + points['right_shoulder'].x) / 2
            shoulder_mid_y = (points['left_shoulder'].y + points['right_shoulder'].y) / 2
            
            head_vector = np.array([
                points['nose'].x - shoulder_mid_x,
                points['nose'].y - shoulder_mid_y
            ])
            
            # Calculate angle between head position and shoulder line
            if np.linalg.norm(shoulder_vector) > 0 and np.linalg.norm(head_vector) > 0:
                cos_angle = np.dot(shoulder_vector, head_vector) / (
                    np.linalg.norm(shoulder_vector) * np.linalg.norm(head_vector)
                )
                cos_angle = np.clip(cos_angle, -1.0, 1.0)
                angle = np.arccos(cos_angle) * 180.0 / np.pi
                return float(angle)
            
            return 0.0
            
        except Exception as e:
            logger.error(f"Error calculating head angle: {e}")
            return 0.0
    
    def _calculate_batting_stance_angle(self, points: Dict[str, Point3D]) -> float:
        """Calculate batting stance angle (foot positioning)"""
        try:
            # Vector from left foot to right foot
            foot_vector = np.array([
                points['right_foot'].x - points['left_foot'].x,
                points['right_foot'].y - points['left_foot'].y
            ])
            
            # Hip line vector
            hip_vector = np.array([
                points['right_hip'].x - points['left_hip'].x,
                points['right_hip'].y - points['left_hip'].y
            ])
            
            # Calculate angle between foot line and hip line
            if np.linalg.norm(foot_vector) > 0 and np.linalg.norm(hip_vector) > 0:
                cos_angle = np.dot(foot_vector, hip_vector) / (
                    np.linalg.norm(foot_vector) * np.linalg.norm(hip_vector)
                )
                cos_angle = np.clip(cos_angle, -1.0, 1.0)
                angle = np.arccos(cos_angle) * 180.0 / np.pi
                return float(angle)
            
            return 0.0
            
        except Exception as e:
            logger.error(f"Error calculating batting stance angle: {e}")
            return 0.0
    
    def _calculate_bat_swing_angle(self, points: Dict[str, Point3D]) -> float:
        """Calculate approximated bat swing angle using arm positions"""
        try:
            # Approximate bat direction using wrist positions
            # (This is a simplified approximation since we don't have actual bat data)
            
            # Use the dominant hand (assume right-handed for now)
            # Vector from shoulder to wrist
            swing_vector = np.array([
                points['right_wrist'].x - points['right_shoulder'].x,
                points['right_wrist'].y - points['right_shoulder'].y
            ])
            
            # Reference horizontal vector
            horizontal_vector = np.array([1, 0])
            
            # Calculate angle from horizontal
            if np.linalg.norm(swing_vector) > 0:
                cos_angle = np.dot(swing_vector, horizontal_vector) / np.linalg.norm(swing_vector)
                cos_angle = np.clip(cos_angle, -1.0, 1.0)
                angle = np.arccos(cos_angle) * 180.0 / np.pi
                
                # Adjust for downward angles
                if swing_vector[1] > 0:  # Below horizontal
                    angle = 360 - angle
                
                return float(angle)
            
            return 0.0
            
        except Exception as e:
            logger.error(f"Error calculating bat swing angle: {e}")
            return 0.0
    
    def _calculate_shoulder_alignment_angle(self, points: Dict[str, Point3D]) -> float:
        """Calculate shoulder alignment angle from horizontal"""
        try:
            # Shoulder line vector
            shoulder_vector = np.array([
                points['right_shoulder'].x - points['left_shoulder'].x,
                points['right_shoulder'].y - points['left_shoulder'].y
            ])
            
            # Horizontal reference
            horizontal_vector = np.array([1, 0])
            
            # Calculate angle from horizontal
            if np.linalg.norm(shoulder_vector) > 0:
                cos_angle = np.dot(shoulder_vector, horizontal_vector) / np.linalg.norm(shoulder_vector)
                cos_angle = np.clip(cos_angle, -1.0, 1.0)
                angle = np.arccos(cos_angle) * 180.0 / np.pi
                
                # Convert to signed angle (-90 to +90)
                if shoulder_vector[1] > 0:  # Right shoulder lower
                    angle = -angle
                
                return float(angle)
            
            return 0.0
            
        except Exception as e:
            logger.error(f"Error calculating shoulder alignment angle: {e}")
            return 0.0
    
    def _create_angle_analysis(self, angles: Dict[str, float]) -> AngleAnalysis:
        """Create AngleAnalysis object from calculated angles"""
        return AngleAnalysis(
            left_shoulder_angle=angles.get('left_shoulder_angle'),
            right_shoulder_angle=angles.get('right_shoulder_angle'),
            left_elbow_angle=angles.get('left_elbow_angle'),
            right_elbow_angle=angles.get('right_elbow_angle'),
            spine_angle=angles.get('spine_angle'),
            head_angle=angles.get('head_angle'),
            left_hip_angle=angles.get('left_hip_angle'),
            right_hip_angle=angles.get('right_hip_angle'),
            left_knee_angle=angles.get('left_knee_angle'),
            right_knee_angle=angles.get('right_knee_angle'),
            left_ankle_angle=angles.get('left_ankle_angle'),
            right_ankle_angle=angles.get('right_ankle_angle'),
            batting_stance_angle=angles.get('batting_stance_angle'),
            bat_swing_angle=angles.get('bat_swing_angle'),
            weight_distribution=angles.get('weight_distribution'),
            balance_score=angles.get('balance_score')
        )
    
    def _create_empty_result(self) -> Dict[str, Any]:
        """Create empty result when no pose data is available"""
        return {
            'success': False,
            'error': 'No pose data available for angle calculation',
            'angle_analysis': None,
            'raw_angles': {},
            'balance_score': 0.0
        }
    
    def _create_error_result(self, error_message: str) -> Dict[str, Any]:
        """Create error result structure"""
        return {
            'success': False,
            'error': error_message,
            'angle_analysis': None,
            'raw_angles': {},
            'balance_score': 0.0
        }
    
    def compare_with_standard(self, calculated_angles: Dict[str, float], 
                            standard_angles: Dict[str, Dict[str, float]]) -> Dict[str, Any]:
        """Compare calculated angles with standard technique"""
        comparison = {}
        
        try:
            for angle_name, calculated_value in calculated_angles.items():
                if angle_name in standard_angles and calculated_value is not None:
                    standard = standard_angles[angle_name]
                    
                    ideal = standard.get('ideal', 0)
                    min_val = standard.get('min', ideal - 10)
                    max_val = standard.get('max', ideal + 10)
                    tolerance = standard.get('tolerance', 5)
                    
                    # Calculate deviation
                    deviation = abs(calculated_value - ideal)
                    
                    # Determine if within acceptable range
                    within_range = min_val <= calculated_value <= max_val
                    
                    # Calculate score (0-100)
                    if within_range:
                        if deviation <= tolerance:
                            score = 100
                        else:
                            max_deviation = max(abs(max_val - ideal), abs(min_val - ideal))
                            score = max(0, 100 * (1 - (deviation - tolerance) / (max_deviation - tolerance)))
                    else:
                        score = 0
                    
                    comparison[angle_name] = {
                        'calculated': calculated_value,
                        'ideal': ideal,
                        'deviation': deviation,
                        'within_range': within_range,
                        'score': score,
                        'feedback': self._get_angle_feedback(angle_name, deviation, within_range)
                    }
            
            # Calculate overall angle score
            scores = [comp['score'] for comp in comparison.values()]
            overall_score = sum(scores) / len(scores) if scores else 0
            
            return {
                'success': True,
                'comparison': comparison,
                'overall_angle_score': overall_score,
                'angles_within_range': sum(1 for comp in comparison.values() if comp['within_range'])
            }
            
        except Exception as e:
            logger.error(f"Error comparing angles with standard: {e}")
            return {
                'success': False,
                'error': str(e),
                'comparison': {},
                'overall_angle_score': 0
            }
    
    def _get_angle_feedback(self, angle_name: str, deviation: float, within_range: bool) -> str:
        """Get feedback for specific angle deviation"""
        if within_range:
            if deviation < 2:
                return f"Excellent {angle_name.replace('_', ' ')} positioning"
            elif deviation < 5:
                return f"Good {angle_name.replace('_', ' ')} positioning"
            else:
                return f"Acceptable {angle_name.replace('_', ' ')} positioning"
        else:
            if 'elbow' in angle_name:
                return f"Adjust {angle_name.replace('_', ' ')} - focus on arm positioning"
            elif 'knee' in angle_name:
                return f"Improve {angle_name.replace('_', ' ')} - work on leg positioning"
            elif 'shoulder' in angle_name:
                return f"Correct {angle_name.replace('_', ' ')} - focus on upper body alignment"
            else:
                return f"Adjust {angle_name.replace('_', ' ')} positioning"
    
    def get_angle_summary(self, angle_analysis) -> Dict[str, Any]:
        """Get a summary of angle analysis results"""
        try:
            if hasattr(angle_analysis, 'to_mongo'):
                angles = angle_analysis.to_mongo()
            else:
                angles = angle_analysis
            
            # Count valid angles
            valid_angles = {k: v for k, v in angles.items() if v is not None and v != 0}
            
            # Identify critical angles for cricket
            critical_angles = ['left_elbow_angle', 'right_elbow_angle', 'left_knee_angle', 'right_knee_angle']
            critical_values = {k: v for k, v in valid_angles.items() if k in critical_angles}
            
            # Balance assessment
            balance_score = angles.get('balance_score', 0)
            weight_dist = angles.get('weight_distribution', 0)
            
            return {
                'total_angles_calculated': len(valid_angles),
                'critical_angles': critical_values,
                'balance_assessment': {
                    'score': balance_score,
                    'weight_distribution': weight_dist,
                    'status': 'excellent' if balance_score > 80 else 'good' if balance_score > 60 else 'needs_improvement'
                },
                'key_findings': self._generate_key_findings(valid_angles, balance_score)
            }
            
        except Exception as e:
            logger.error(f"Error generating angle summary: {e}")
            return {'error': str(e)}