"""
Shot Classification using Deep Learning for Cricket Analysis
"""

import numpy as np
import logging
import os
from typing import Dict, List, Tuple, Optional, Any
import tensorflow as tf
from app.ai.model_loader import model_loader
from app.models.analysis import ShotClassification

logger = logging.getLogger(__name__)

class ShotClassifier:
    """Cricket shot classification using deep learning"""
    
    def __init__(self, confidence_threshold: float = 0.7):
        self.confidence_threshold = confidence_threshold
        self.model = None
        self.class_names = {}
        self.is_initialized = False
        
        # Initialize the classifier
        self._initialize()
    
    def _initialize(self):
        """Initialize the shot classification model"""
        logger.info("[SHOT CLASSIFIER] Starting initialization...")
        try:
            # Load the classification model
            logger.info("[SHOT CLASSIFIER] Loading classification model...")
            self.model = model_loader.load_shot_classifier()
            logger.info(f"[SHOT CLASSIFIER] Model loaded: {self.model is not None}")

            # Load class names
            logger.info("[SHOT CLASSIFIER] Loading class names...")
            self.class_names = model_loader.load_class_names()
            logger.info(f"[SHOT CLASSIFIER] Class names loaded: {len(self.class_names) if self.class_names else 0} classes")

            if self.model is not None and self.class_names:
                self.is_initialized = True
                logger.info("[SHOT CLASSIFIER] ✓ Shot classifier initialized successfully")
            else:
                logger.error("[SHOT CLASSIFIER] ✗ Shot classifier initialization failed - missing model or class names")
                logger.error(f"[SHOT CLASSIFIER] Model: {self.model is not None}, Class names: {bool(self.class_names)}")
                self.is_initialized = False

        except Exception as e:
            logger.error(f"[SHOT CLASSIFIER] ✗ Failed to initialize shot classifier: {e}")
            import traceback
            logger.error(f"[SHOT CLASSIFIER] Traceback:\n{traceback.format_exc()}")
            self.is_initialized = False
    
    def classify_shot(self, image_path, pose_data=None, angle_data=None) -> Dict[str, Any]:
        """
        Classify cricket shot from image

        Args:
            image_path: Path to the cricket image
            pose_data: Optional pose landmark data (for fallback)
            angle_data: Optional angle analysis data

        Returns:
            Classification results with confidence scores
        """
        if not self.is_initialized:
            return self._create_error_result("Classifier not initialized - missing model or class names")

        if self.model is None:
            return self._create_error_result("Model not loaded - cannot perform classification")

        if not self.class_names:
            return self._create_error_result("Class names not loaded - cannot interpret predictions")

        try:
            # Prepare image for classification
            image_array = self._prepare_image(image_path)

            if image_array is None:
                return self._create_error_result("Failed to prepare image for classification")

            # Make prediction
            prediction = self.model.predict(image_array, verbose=0)

            # Process prediction results
            results = self._process_prediction(prediction[0])

            # Create ShotClassification object
            shot_classification = self._create_shot_classification(results)

            return {
                'success': True,
                'shot_classification': shot_classification,
                'raw_predictions': results['all_probabilities'],
                'confidence_meets_threshold': results['confidence'] >= self.confidence_threshold
            }
            
        except Exception as e:
            logger.error(f"Error in shot classification: {e}")
            return self._create_error_result(str(e))
    
    def _prepare_image(self, image_path: str) -> Optional[np.ndarray]:
        """Prepare image for model input"""
        try:
            import cv2
            from PIL import Image
            
            # Read image
            if not os.path.exists(image_path):
                logger.error(f"Image file not found: {image_path}")
                return None
            
            # Load and preprocess image
            image = cv2.imread(image_path)
            if image is None:
                logger.error(f"Failed to load image: {image_path}")
                return None
            
            # Convert BGR to RGB
            image = cv2.cvtColor(image, cv2.COLOR_BGR2RGB)
            
            # Resize to model input size (224, 224)
            image = cv2.resize(image, (224, 224))
            
            # Normalize pixel values to [0, 1]
            image = image.astype(np.float32) / 255.0
            
            # Add batch dimension
            image = np.expand_dims(image, axis=0)
            
            return image
            
        except Exception as e:
            logger.error(f"Error preparing image: {e}")
            return None
    
    
    
    def _process_prediction(self, prediction: np.ndarray) -> Dict[str, Any]:
        """Process raw model prediction into meaningful results"""
        try:
            # Get class probabilities
            probabilities = prediction.tolist()
            
            # Find top prediction
            top_class_idx = np.argmax(probabilities)
            top_confidence = probabilities[top_class_idx]
            
            # Get predicted shot name
            predicted_shot = self.class_names.get(top_class_idx, "Unknown")
            
            # Create probability dictionary
            all_probabilities = {}
            for class_idx, prob in enumerate(probabilities):
                class_name = self.class_names.get(class_idx, f"Class_{class_idx}")
                all_probabilities[class_name] = float(prob)
            
            # Determine shot characteristics
            shot_category = self._determine_shot_category(predicted_shot)
            shot_power = self._determine_shot_power(predicted_shot)
            shot_direction = self._determine_shot_direction(predicted_shot)
            
            return {
                'predicted_shot': predicted_shot,
                'confidence': float(top_confidence),
                'all_probabilities': all_probabilities,
                'shot_category': shot_category,
                'shot_power': shot_power,
                'shot_direction': shot_direction,
                'top_3_predictions': self._get_top_predictions(all_probabilities, 3)
            }
            
        except Exception as e:
            logger.error(f"Error processing prediction: {e}")
            return {
                'predicted_shot': 'Unknown',
                'confidence': 0.0,
                'all_probabilities': {},
                'shot_category': 'Other',
                'shot_power': 'Moderate',
                'shot_direction': 'Straight'
            }
    
    def _determine_shot_category(self, shot_name: str) -> str:
        """Determine shot category from shot standards"""
        try:
            # Load shot standards to get the actual shot type
            from app.ai.model_loader import model_loader
            shot_standards = model_loader.load_shot_standards()
            
            if shot_name in shot_standards:
                return shot_standards[shot_name].get('shot_type', 'Other')
            
            # Fallback to shot name if not found in standards
            return shot_name
        except Exception as e:
            logger.error(f"Error determining shot category: {e}")
            return 'Other'
    
    def _determine_shot_power(self, shot_name: str) -> str:
        """Determine shot power from shot standards"""
        try:
            # Load shot standards to get the actual shot power
            from app.ai.model_loader import model_loader
            shot_standards = model_loader.load_shot_standards()
            
            if shot_name in shot_standards:
                return shot_standards[shot_name].get('shot_power', 'Moderate')
            
            return 'Moderate'
        except Exception as e:
            logger.error(f"Error determining shot power: {e}")
            return 'Moderate'
    
    def _determine_shot_direction(self, shot_name: str) -> str:
        """Determine shot direction from shot standards"""
        try:
            # Load shot standards to get the actual shot direction
            from app.ai.model_loader import model_loader
            shot_standards = model_loader.load_shot_standards()
            
            if shot_name in shot_standards:
                return shot_standards[shot_name].get('shot_direction', 'Straight')
            
            return 'Straight'
        except Exception as e:
            logger.error(f"Error determining shot direction: {e}")
            return 'Straight'
    
    def _get_top_predictions(self, probabilities: Dict[str, float], top_k: int = 3) -> List[Tuple[str, float]]:
        """Get top K predictions with their probabilities"""
        sorted_predictions = sorted(probabilities.items(), key=lambda x: x[1], reverse=True)
        return sorted_predictions[:top_k]
    
    def _create_shot_classification(self, results: Dict[str, Any]) -> ShotClassification:
        """Create ShotClassification object from results"""
        return ShotClassification(
            predicted_shot=results['predicted_shot'],
            confidence=results['confidence'],
            shot_probabilities=results['all_probabilities'],
            shot_category=results['shot_category'],
            shot_power=results['shot_power'],
            shot_direction=results['shot_direction']
        )
    
    def _create_error_result(self, error_message: str) -> Dict[str, Any]:
        """Create error result structure"""
        return {
            'success': False,
            'error': error_message,
            'shot_classification': None,
            'raw_predictions': {},
            'confidence_meets_threshold': False
        }
    
    
    def get_shot_recommendations(self, classification_result: Dict[str, Any], 
                               user_level: str = 'Intermediate') -> Dict[str, Any]:
        """Get recommendations based on classification result"""
        if not classification_result.get('success') or not classification_result.get('shot_classification'):
            return {'recommendations': [], 'confidence_feedback': 'Unable to provide recommendations'}
        
        shot_classification = classification_result['shot_classification']
        predicted_shot = shot_classification.predicted_shot
        confidence = shot_classification.confidence
        
        recommendations = []
        
        # Confidence-based feedback
        if confidence < 0.5:
            confidence_feedback = "Low confidence in shot identification. Consider taking a clearer image or adjusting your pose."
        elif confidence < 0.7:
            confidence_feedback = "Moderate confidence in shot identification. The technique could be clearer."
        else:
            confidence_feedback = "High confidence in shot identification. Well-executed shot form."
        
        # Shot-specific recommendations
        shot_recommendations = self._get_shot_specific_recommendations(predicted_shot, user_level)
        recommendations.extend(shot_recommendations)
        
        # Category-based recommendations
        category_recommendations = self._get_category_recommendations(shot_classification.shot_category)
        recommendations.extend(category_recommendations)
        
        return {
            'recommendations': recommendations[:5],  # Top 5 recommendations
            'confidence_feedback': confidence_feedback,
            'shot_difficulty': self._get_shot_difficulty(predicted_shot),
            'practice_tips': self._get_practice_tips(predicted_shot)
        }
    
    def _get_shot_specific_recommendations(self, shot_name: str, user_level: str) -> List[str]:
        """Get recommendations specific to the identified shot"""
        recommendations = []
        shot_lower = shot_name.lower()
        
        if 'drive' in shot_lower:
            recommendations.extend([
                "Focus on transferring weight to your front foot",
                "Keep your head steady and eyes on the ball",
                "Ensure full follow-through in the direction of the shot"
            ])
        elif 'cut' in shot_lower:
            recommendations.extend([
                "Stay balanced on your back foot",
                "Keep your wrists firm through contact",
                "Ensure proper foot positioning for the width of the ball"
            ])
        elif 'pull' in shot_lower:
            recommendations.extend([
                "Rock back onto your back foot",
                "Rotate your hips and shoulders through the shot",
                "Keep the ball down to avoid giving catches"
            ])
        
        # Level-specific adjustments
        if user_level == 'Beginner':
            recommendations.append("Practice this shot slowly first, focusing on technique over power")
        elif user_level == 'Advanced':
            recommendations.append("Work on timing variations and placement options for this shot")
        
        return recommendations
    
    def _get_category_recommendations(self, category: str) -> List[str]:
        """Get recommendations based on shot category"""
        category_tips = {
            'Drive': ["Master the basic drive before attempting variations"],
            'Cut': ["Practice against different ball widths"],
            'Pull': ["Work on recognizing short ball early"],
            'Sweep': ["Focus on getting to the pitch of the ball"],
            'Defense': ["Practice defensive shots with soft hands"],
            'Leg_Side': ["Work on leg-side timing and placement"]
        }
        
        return category_tips.get(category, ["Continue practicing fundamental techniques"])
    
    def _get_shot_difficulty(self, shot_name: str) -> str:
        """Get difficulty level of the shot"""
        difficulty_map = {
            'forward defense': 'Easy',
            'backward defense': 'Easy',
            'straight drive': 'Medium',
            'cover drive': 'Medium',
            'on drive': 'Medium',
            'cut shot': 'Medium-Hard',
            'pull shot': 'Hard',
            'sweep shot': 'Hard',
            'reverse sweep': 'Very Hard'
        }
        
        return difficulty_map.get(shot_name.lower(), 'Medium')
    
    def _get_practice_tips(self, shot_name: str) -> List[str]:
        """Get specific practice tips for the shot"""
        tips_map = {
            'cover drive': [
                "Practice against a tennis ball on a string",
                "Focus on timing with a stationary ball first",
                "Use a mirror to check your technique"
            ],
            'pull shot': [
                "Practice with a short-pitched ball machine",
                "Work on quick footwork drills",
                "Practice keeping the ball down"
            ],
            'cut shot': [
                "Practice with balls of varying width",
                "Focus on late contact point",
                "Work on wrist position at contact"
            ]
        }
        
        return tips_map.get(shot_name.lower(), [
            "Practice regularly with proper technique",
            "Focus on fundamentals before power",
            "Get coaching feedback on your form"
        ])
    
    def update_model(self, new_model_path: str) -> bool:
        """Update the classification model"""
        try:
            # Load new model
            new_model = tf.keras.models.load_model(new_model_path)
            
            # Test with test input - updated for image model
            test_input = np.random.random((1, 224, 224, 3))
            new_model.predict(test_input, verbose=0)
            
            # Update if successful
            self.model = new_model
            logger.info("Successfully updated shot classification model")
            return True
            
        except Exception as e:
            logger.error(f"Failed to update model: {e}")
            return False
    
    def get_model_info(self) -> Dict[str, Any]:
        """Get information about the current model"""
        return {
            'is_initialized': self.is_initialized,
            'confidence_threshold': self.confidence_threshold,
            'num_classes': len(self.class_names),
            'class_names': list(self.class_names.values()),
            'model_summary': str(self.model.summary()) if self.model else None
        }