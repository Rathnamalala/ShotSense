"""
Pose Analysis using MediaPipe for Cricket Batting Analysis
"""

import cv2
import numpy as np
import logging
from typing import Dict, List, Tuple, Optional, Any
from dataclasses import dataclass
from app.models.analysis import PoseLandmark, PoseData

# Try to import MediaPipe, fall back to mock if not available
try:
    import mediapipe as mp
    MEDIAPIPE_AVAILABLE = True
except ImportError:
    MEDIAPIPE_AVAILABLE = False
    mp = None

logger = logging.getLogger(__name__)

@dataclass
class LandmarkPoint:
    """Individual landmark point data"""
    x: float
    y: float
    z: float
    visibility: float

class PoseAnalyzer:
    """Cricket-specific pose analysis using MediaPipe"""
    
    def __init__(self, confidence_threshold: float = 0.5):
        self.confidence_threshold = confidence_threshold
        
        if MEDIAPIPE_AVAILABLE:
            # Initialize MediaPipe pose
            self.mp_pose = mp.solutions.pose
            self.mp_drawing = mp.solutions.drawing_utils
            
            # Configure pose detection
            self.pose = self.mp_pose.Pose(
                static_image_mode=True,
                model_complexity=2,  # Highest accuracy
                enable_segmentation=False,
                min_detection_confidence=confidence_threshold,
                min_tracking_confidence=confidence_threshold
            )
        else:
            logger.warning("MediaPipe not available, using fallback mode")
            self.mp_pose = None
            self.mp_drawing = None
            self.pose = None
        
        # Cricket-specific landmark mapping
        if MEDIAPIPE_AVAILABLE and self.mp_pose:
            self.cricket_landmarks = {
                'nose': self.mp_pose.PoseLandmark.NOSE,
                'left_eye': self.mp_pose.PoseLandmark.LEFT_EYE,
                'right_eye': self.mp_pose.PoseLandmark.RIGHT_EYE,
                'left_ear': self.mp_pose.PoseLandmark.LEFT_EAR,
                'right_ear': self.mp_pose.PoseLandmark.RIGHT_EAR,
                'left_shoulder': self.mp_pose.PoseLandmark.LEFT_SHOULDER,
                'right_shoulder': self.mp_pose.PoseLandmark.RIGHT_SHOULDER,
                'left_elbow': self.mp_pose.PoseLandmark.LEFT_ELBOW,
                'right_elbow': self.mp_pose.PoseLandmark.RIGHT_ELBOW,
                'left_wrist': self.mp_pose.PoseLandmark.LEFT_WRIST,
                'right_wrist': self.mp_pose.PoseLandmark.RIGHT_WRIST,
                'left_hip': self.mp_pose.PoseLandmark.LEFT_HIP,
                'right_hip': self.mp_pose.PoseLandmark.RIGHT_HIP,
                'left_knee': self.mp_pose.PoseLandmark.LEFT_KNEE,
                'right_knee': self.mp_pose.PoseLandmark.RIGHT_KNEE,
                'left_ankle': self.mp_pose.PoseLandmark.LEFT_ANKLE,
                'right_ankle': self.mp_pose.PoseLandmark.RIGHT_ANKLE,
                'left_foot': self.mp_pose.PoseLandmark.LEFT_FOOT_INDEX,
                'right_foot': self.mp_pose.PoseLandmark.RIGHT_FOOT_INDEX
            }
        else:
            # Fallback landmark mapping with dummy indices
            self.cricket_landmarks = {
                'nose': 0, 'left_eye': 1, 'right_eye': 2, 'left_ear': 3, 'right_ear': 4,
                'left_shoulder': 5, 'right_shoulder': 6, 'left_elbow': 7, 'right_elbow': 8,
                'left_wrist': 9, 'right_wrist': 10, 'left_hip': 11, 'right_hip': 12,
                'left_knee': 13, 'right_knee': 14, 'left_ankle': 15, 'right_ankle': 16,
                'left_foot': 17, 'right_foot': 18
            }
        
        logger.info("PoseAnalyzer initialized successfully")
    
    def analyze_image(self, image_path: str) -> Dict[str, Any]:
        """Analyze pose from image file"""
        try:
            # Read image
            image = cv2.imread(image_path)
            if image is None:
                raise ValueError(f"Could not read image from {image_path}")
            
            return self.analyze_frame(image)
            
        except Exception as e:
            logger.error(f"Error analyzing image {image_path}: {e}")
            return self._create_error_result(str(e))
    
    def analyze_frame(self, frame: np.ndarray) -> Dict[str, Any]:
        """Analyze pose from a single frame"""
        try:
            height, width = frame.shape[:2]
            
            if not MEDIAPIPE_AVAILABLE or not self.pose:
                # Fallback to mock analysis
                return self._create_mock_analysis(width, height)
            
            # Convert BGR to RGB
            rgb_frame = cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)
            
            # Process with MediaPipe
            results = self.pose.process(rgb_frame)
            
            if not results.pose_landmarks:
                return self._create_no_pose_result()
            
            # Extract landmarks
            landmarks_data = self._extract_landmarks(results.pose_landmarks, width, height)
            
            # Calculate pose quality
            pose_quality = self._calculate_pose_quality(landmarks_data)
            
            # Create pose data object
            pose_data = self._create_pose_data(landmarks_data, pose_quality)
            
            # Perform cricket-specific analysis
            cricket_analysis = self._analyze_cricket_pose(landmarks_data)
            
            return {
                'success': True,
                'pose_data': pose_data,
                'pose_quality': pose_quality,
                'cricket_analysis': cricket_analysis,
                'landmarks_detected': len([l for l in landmarks_data.values() if l.visibility > self.confidence_threshold]),
                'frame_dimensions': {'width': width, 'height': height}
            }
            
        except Exception as e:
            logger.error(f"Error in pose analysis: {e}")
            return self._create_error_result(str(e))
    
    def _extract_landmarks(self, pose_landmarks, width: int, height: int) -> Dict[str, LandmarkPoint]:
        """Extract and normalize landmark coordinates"""
        landmarks_data = {}
        
        for name, landmark_id in self.cricket_landmarks.items():
            landmark = pose_landmarks.landmark[landmark_id]
            
            landmarks_data[name] = LandmarkPoint(
                x=landmark.x * width,  # Convert to pixel coordinates
                y=landmark.y * height,
                z=landmark.z * width,  # Z is relative to hip width
                visibility=landmark.visibility
            )
        
        return landmarks_data
    
    def _calculate_pose_quality(self, landmarks_data: Dict[str, LandmarkPoint]) -> Dict[str, float]:
        """Calculate overall pose quality metrics"""
        visible_landmarks = [l for l in landmarks_data.values() if l.visibility > self.confidence_threshold]
        total_landmarks = len(landmarks_data)
        
        # Basic quality metrics
        visibility_ratio = len(visible_landmarks) / total_landmarks
        avg_confidence = np.mean([l.visibility for l in visible_landmarks]) if visible_landmarks else 0
        
        # Cricket-specific quality checks
        critical_points = ['left_shoulder', 'right_shoulder', 'left_hip', 'right_hip', 
                          'left_knee', 'right_knee', 'left_wrist', 'right_wrist']
        
        critical_visible = sum(1 for point in critical_points 
                             if landmarks_data[point].visibility > self.confidence_threshold)
        critical_ratio = critical_visible / len(critical_points)
        
        # Overall pose quality score (0-100)
        pose_quality_score = (visibility_ratio * 0.4 + avg_confidence * 0.3 + critical_ratio * 0.3) * 100
        
        return {
            'overall_confidence': avg_confidence,
            'visibility_ratio': visibility_ratio,
            'critical_points_ratio': critical_ratio,
            'pose_quality_score': pose_quality_score,
            'landmarks_detected': len(visible_landmarks)
        }
    
    def _create_pose_data(self, landmarks_data: Dict[str, LandmarkPoint], 
                         pose_quality: Dict[str, float]) -> PoseData:
        """Create PoseData object from landmarks"""
        def create_landmark(point: LandmarkPoint) -> PoseLandmark:
            return PoseLandmark(
                x=point.x,
                y=point.y,
                z=point.z,
                visibility=point.visibility
            )
        
        pose_data = PoseData(
            nose=create_landmark(landmarks_data['nose']),
            left_eye=create_landmark(landmarks_data['left_eye']),
            right_eye=create_landmark(landmarks_data['right_eye']),
            left_ear=create_landmark(landmarks_data['left_ear']),
            right_ear=create_landmark(landmarks_data['right_ear']),
            left_shoulder=create_landmark(landmarks_data['left_shoulder']),
            right_shoulder=create_landmark(landmarks_data['right_shoulder']),
            left_elbow=create_landmark(landmarks_data['left_elbow']),
            right_elbow=create_landmark(landmarks_data['right_elbow']),
            left_wrist=create_landmark(landmarks_data['left_wrist']),
            right_wrist=create_landmark(landmarks_data['right_wrist']),
            left_hip=create_landmark(landmarks_data['left_hip']),
            right_hip=create_landmark(landmarks_data['right_hip']),
            left_knee=create_landmark(landmarks_data['left_knee']),
            right_knee=create_landmark(landmarks_data['right_knee']),
            left_ankle=create_landmark(landmarks_data['left_ankle']),
            right_ankle=create_landmark(landmarks_data['right_ankle']),
            left_foot=create_landmark(landmarks_data['left_foot']),
            right_foot=create_landmark(landmarks_data['right_foot']),
            overall_confidence=pose_quality['overall_confidence'],
            landmarks_detected=pose_quality['landmarks_detected'],
            pose_quality_score=pose_quality['pose_quality_score']
        )
        
        return pose_data
    
    def _analyze_cricket_pose(self, landmarks_data: Dict[str, LandmarkPoint]) -> Dict[str, Any]:
        """Perform cricket-specific pose analysis"""
        analysis = {}
        
        try:
            # Batting stance analysis
            analysis['stance_analysis'] = self._analyze_batting_stance(landmarks_data)
            
            # Balance analysis
            analysis['balance_analysis'] = self._analyze_balance(landmarks_data)
            
            # Upper body positioning
            analysis['upper_body_analysis'] = self._analyze_upper_body(landmarks_data)
            
            # Lower body positioning
            analysis['lower_body_analysis'] = self._analyze_lower_body(landmarks_data)
            
            # Overall batting posture
            analysis['posture_score'] = self._calculate_posture_score(landmarks_data)
            
        except Exception as e:
            logger.error(f"Error in cricket pose analysis: {e}")
            analysis['error'] = str(e)
        
        return analysis
    
    def _analyze_batting_stance(self, landmarks: Dict[str, LandmarkPoint]) -> Dict[str, Any]:
        """Analyze batting stance characteristics"""
        try:
            left_foot = landmarks['left_foot']
            right_foot = landmarks['right_foot']
            left_shoulder = landmarks['left_shoulder']
            right_shoulder = landmarks['right_shoulder']
            
            # Stance width (distance between feet)
            stance_width = abs(left_foot.x - right_foot.x)
            
            # Shoulder alignment
            shoulder_level_diff = abs(left_shoulder.y - right_shoulder.y)
            
            # Determine batting hand (assumption: right-handed if right shoulder is back)
            batting_hand = 'right' if right_shoulder.z < left_shoulder.z else 'left'
            
            return {
                'stance_width': stance_width,
                'shoulder_alignment': shoulder_level_diff,
                'batting_hand': batting_hand,
                'stance_quality': 'good' if stance_width > 30 and shoulder_level_diff < 20 else 'needs_improvement'
            }
            
        except Exception as e:
            logger.error(f"Error analyzing batting stance: {e}")
            return {'error': str(e)}
    
    def _analyze_balance(self, landmarks: Dict[str, LandmarkPoint]) -> Dict[str, Any]:
        """Analyze body balance and weight distribution"""
        try:
            left_hip = landmarks['left_hip']
            right_hip = landmarks['right_hip']
            left_ankle = landmarks['left_ankle']
            right_ankle = landmarks['right_ankle']
            
            # Center of mass (approximate using hip midpoint)
            com_x = (left_hip.x + right_hip.x) / 2
            com_y = (left_hip.y + right_hip.y) / 2
            
            # Base of support (foot midpoint)
            base_x = (left_ankle.x + right_ankle.x) / 2
            
            # Balance score based on COM relative to base of support
            balance_offset = abs(com_x - base_x)
            balance_score = max(0, 100 - (balance_offset / 10))  # Normalize to 0-100
            
            # Weight distribution (-1 = all on left, 0 = center, 1 = all on right)
            foot_distance = abs(left_ankle.x - right_ankle.x)
            if foot_distance > 0:
                weight_distribution = (com_x - left_ankle.x) / foot_distance * 2 - 1
            else:
                weight_distribution = 0
            
            return {
                'balance_score': balance_score,
                'weight_distribution': weight_distribution,
                'center_of_mass': {'x': com_x, 'y': com_y},
                'balance_quality': 'excellent' if balance_score > 80 else 'good' if balance_score > 60 else 'needs_improvement'
            }
            
        except Exception as e:
            logger.error(f"Error analyzing balance: {e}")
            return {'error': str(e)}
    
    def _analyze_upper_body(self, landmarks: Dict[str, LandmarkPoint]) -> Dict[str, Any]:
        """Analyze upper body positioning for cricket"""
        try:
            left_shoulder = landmarks['left_shoulder']
            right_shoulder = landmarks['right_shoulder']
            left_elbow = landmarks['left_elbow']
            right_elbow = landmarks['right_elbow']
            left_wrist = landmarks['left_wrist']
            right_wrist = landmarks['right_wrist']
            nose = landmarks['nose']
            
            # Shoulder line angle
            shoulder_angle = np.arctan2(
                right_shoulder.y - left_shoulder.y,
                right_shoulder.x - left_shoulder.x
            ) * 180 / np.pi
            
            # Arm positioning (approximate bat grip)
            left_arm_angle = self._calculate_arm_angle(left_shoulder, left_elbow, left_wrist)
            right_arm_angle = self._calculate_arm_angle(right_shoulder, right_elbow, right_wrist)
            
            # Head position relative to shoulders
            shoulder_center_x = (left_shoulder.x + right_shoulder.x) / 2
            head_offset = abs(nose.x - shoulder_center_x)
            
            return {
                'shoulder_angle': shoulder_angle,
                'left_arm_angle': left_arm_angle,
                'right_arm_angle': right_arm_angle,
                'head_offset': head_offset,
                'head_position': 'centered' if head_offset < 20 else 'off_center'
            }
            
        except Exception as e:
            logger.error(f"Error analyzing upper body: {e}")
            return {'error': str(e)}
    
    def _analyze_lower_body(self, landmarks: Dict[str, LandmarkPoint]) -> Dict[str, Any]:
        """Analyze lower body positioning"""
        try:
            left_hip = landmarks['left_hip']
            right_hip = landmarks['right_hip']
            left_knee = landmarks['left_knee']
            right_knee = landmarks['right_knee']
            left_ankle = landmarks['left_ankle']
            right_ankle = landmarks['right_ankle']
            
            # Knee angles
            left_knee_angle = self._calculate_knee_angle(left_hip, left_knee, left_ankle)
            right_knee_angle = self._calculate_knee_angle(right_hip, right_knee, right_ankle)
            
            # Hip level
            hip_level_diff = abs(left_hip.y - right_hip.y)
            
            # Leg positioning assessment
            knee_separation = abs(left_knee.x - right_knee.x)
            
            return {
                'left_knee_angle': left_knee_angle,
                'right_knee_angle': right_knee_angle,
                'hip_level_difference': hip_level_diff,
                'knee_separation': knee_separation,
                'lower_body_stability': 'stable' if hip_level_diff < 15 and knee_separation > 20 else 'unstable'
            }
            
        except Exception as e:
            logger.error(f"Error analyzing lower body: {e}")
            return {'error': str(e)}
    
    def _calculate_arm_angle(self, shoulder: LandmarkPoint, elbow: LandmarkPoint, wrist: LandmarkPoint) -> float:
        """Calculate arm angle at elbow joint"""
        try:
            # Vectors from elbow to shoulder and elbow to wrist
            vec1 = np.array([shoulder.x - elbow.x, shoulder.y - elbow.y])
            vec2 = np.array([wrist.x - elbow.x, wrist.y - elbow.y])
            
            # Calculate angle between vectors
            cos_angle = np.dot(vec1, vec2) / (np.linalg.norm(vec1) * np.linalg.norm(vec2))
            cos_angle = np.clip(cos_angle, -1.0, 1.0)  # Handle numerical errors
            angle = np.arccos(cos_angle) * 180 / np.pi
            
            return angle
        except:
            return 0.0
    
    def _calculate_knee_angle(self, hip: LandmarkPoint, knee: LandmarkPoint, ankle: LandmarkPoint) -> float:
        """Calculate knee angle"""
        try:
            # Vectors from knee to hip and knee to ankle
            vec1 = np.array([hip.x - knee.x, hip.y - knee.y])
            vec2 = np.array([ankle.x - knee.x, ankle.y - knee.y])
            
            # Calculate angle between vectors
            cos_angle = np.dot(vec1, vec2) / (np.linalg.norm(vec1) * np.linalg.norm(vec2))
            cos_angle = np.clip(cos_angle, -1.0, 1.0)
            angle = np.arccos(cos_angle) * 180 / np.pi
            
            return angle
        except:
            return 0.0
    
    def _calculate_posture_score(self, landmarks: Dict[str, LandmarkPoint]) -> float:
        """Calculate overall posture score for cricket batting"""
        try:
            scores = []
            
            # Balance component (30%)
            balance_analysis = self._analyze_balance(landmarks)
            if 'balance_score' in balance_analysis:
                scores.append(balance_analysis['balance_score'] * 0.3)
            
            # Stance component (25%)
            stance_analysis = self._analyze_batting_stance(landmarks)
            if stance_analysis.get('stance_quality') == 'good':
                scores.append(85 * 0.25)
            else:
                scores.append(60 * 0.25)
            
            # Upper body alignment (25%)
            upper_body = self._analyze_upper_body(landmarks)
            if upper_body.get('head_position') == 'centered':
                upper_score = 80
            else:
                upper_score = 65
            scores.append(upper_score * 0.25)
            
            # Lower body stability (20%)
            lower_body = self._analyze_lower_body(landmarks)
            if lower_body.get('lower_body_stability') == 'stable':
                lower_score = 85
            else:
                lower_score = 60
            scores.append(lower_score * 0.20)
            
            return sum(scores) if scores else 0.0
            
        except Exception as e:
            logger.error(f"Error calculating posture score: {e}")
            return 0.0
    
    def _create_error_result(self, error_message: str) -> Dict[str, Any]:
        """Create error result structure"""
        return {
            'success': False,
            'error': error_message,
            'pose_data': None,
            'pose_quality': {'pose_quality_score': 0.0},
            'cricket_analysis': {},
            'landmarks_detected': 0
        }
    
    def _create_no_pose_result(self) -> Dict[str, Any]:
        """Create result when no pose is detected"""
        return {
            'success': False,
            'error': 'No pose detected in image',
            'pose_data': None,
            'pose_quality': {'pose_quality_score': 0.0},
            'cricket_analysis': {},
            'landmarks_detected': 0
        }
    
    def draw_pose_landmarks(self, image: np.ndarray, landmarks, output_path: str = None) -> np.ndarray:
        """Draw pose landmarks on image for visualization"""
        try:
            annotated_image = image.copy()
            self.mp_drawing.draw_landmarks(
                annotated_image,
                landmarks,
                self.mp_pose.POSE_CONNECTIONS,
                self.mp_drawing.DrawingSpec(color=(245, 117, 66), thickness=2, circle_radius=2),
                self.mp_drawing.DrawingSpec(color=(245, 66, 230), thickness=2, circle_radius=2)
            )
            
            if output_path:
                cv2.imwrite(output_path, annotated_image)
            
            return annotated_image
            
        except Exception as e:
            logger.error(f"Error drawing pose landmarks: {e}")
            return image
    
    def _create_mock_analysis(self, width: int, height: int) -> Dict[str, Any]:
        """Create mock analysis when MediaPipe is not available"""
        logger.warning("Using mock pose analysis - MediaPipe not available")
        
        # Create mock landmarks with reasonable positions for a cricket pose
        mock_landmarks = {}
        for name in self.cricket_landmarks:
            # Generate reasonable mock coordinates
            if 'left' in name:
                x = width * 0.4
            elif 'right' in name:
                x = width * 0.6
            else:
                x = width * 0.5
            
            if 'head' in name or 'nose' in name or 'eye' in name or 'ear' in name:
                y = height * 0.2
            elif 'shoulder' in name:
                y = height * 0.3
            elif 'elbow' in name or 'wrist' in name:
                y = height * 0.5
            elif 'hip' in name:
                y = height * 0.6
            elif 'knee' in name:
                y = height * 0.8
            else:
                y = height * 0.9
            
            mock_landmarks[name] = LandmarkPoint(
                x=x + np.random.normal(0, 10),  # Add some variation
                y=y + np.random.normal(0, 10),
                z=np.random.normal(0, 5),
                visibility=0.8
            )
        
        # Create mock pose quality
        pose_quality = {
            'overall_confidence': 0.7,
            'visibility_ratio': 0.85,
            'critical_points_ratio': 0.8,
            'pose_quality_score': 70.0,
            'landmarks_detected': len(mock_landmarks)
        }
        
        # Create mock pose data
        pose_data = self._create_pose_data(mock_landmarks, pose_quality)
        
        # Create mock cricket analysis
        cricket_analysis = {
            'stance_analysis': {'stance_quality': 'good', 'stance_width': 35},
            'balance_analysis': {'balance_score': 75, 'balance_quality': 'good'},
            'upper_body_analysis': {'head_position': 'centered'},
            'lower_body_analysis': {'lower_body_stability': 'stable'},
            'posture_score': 75.0
        }
        
        return {
            'success': True,
            'pose_data': pose_data,
            'pose_quality': pose_quality,
            'cricket_analysis': cricket_analysis,
            'landmarks_detected': len(mock_landmarks),
            'frame_dimensions': {'width': width, 'height': height},
            'is_mock': True  # Flag to indicate this is mock data
        }
    
    def __del__(self):
        """Cleanup MediaPipe resources"""
        if hasattr(self, 'pose') and self.pose:
            self.pose.close()