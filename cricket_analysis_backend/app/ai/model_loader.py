"""
Model Loader for managing AI models
"""

import os
import json
import logging
import pickle
from pathlib import Path
from typing import Dict, Any, Optional
import tensorflow as tf
import numpy as np

logger = logging.getLogger(__name__)

class ModelLoader:
    """Centralized model loading and management"""
    
    def __init__(self, model_path: str = "models"):
        self.model_path = Path(model_path)
        self.loaded_models = {}
        self.model_metadata = {}
        
        # Ensure model directory exists
        self.model_path.mkdir(exist_ok=True)
        
        # Load model metadata if available
        self._load_metadata()
    
    def _load_metadata(self):
        """Load model metadata from JSON file"""
        metadata_file = self.model_path / "model_metadata.json"
        if metadata_file.exists():
            try:
                with open(metadata_file, 'r') as f:
                    self.model_metadata = json.load(f)
                logger.info(f"Loaded model metadata for {len(self.model_metadata)} models")
            except Exception as e:
                logger.error(f"Failed to load model metadata: {e}")
                self.model_metadata = {}
    
    def load_shot_classifier(self) -> Optional[tf.keras.Model]:
        """Load the cricket shot classification model"""
        model_name = "cricket_shot_classifier_fixed"

        logger.info(f"[MODEL LOADING] Attempting to load shot classifier model: {model_name}")

        if model_name in self.loaded_models:
            logger.info(f"[MODEL LOADING] Model already loaded, returning cached instance")
            return self.loaded_models[model_name]

        model_file = self.model_path / f"{model_name}.h5"
        logger.info(f"[MODEL LOADING] Looking for model file at: {model_file}")
        logger.info(f"[MODEL LOADING] File exists: {model_file.exists()}")

        if not model_file.exists():
            logger.error(f"Shot classifier model not found at {model_file}")
            logger.error("CRITICAL: Real model file 'cricket_shot_classifier_fixed.h5' is missing!")
            logger.error("Please ensure the trained model file is placed in the models/ directory")
            return None

        logger.info(f"[MODEL LOADING] Model file found, attempting to load with TensorFlow...")
        try:
            # Try loading with custom objects if needed
            model = tf.keras.models.load_model(str(model_file), compile=False)
            
            # Recompile the model to ensure it works
            model.compile(
                optimizer='adam',
                loss='categorical_crossentropy',
                metrics=['accuracy']
            )
            
            # Validate model with test input (correct shape for image model)
            logger.info(f"[MODEL LOADING] Model loaded into TensorFlow, validating with test input...")
            test_input = np.random.random((1, 224, 224, 3))
            prediction = model.predict(test_input, verbose=0)
            logger.info(f"[MODEL LOADING] Test prediction successful, output shape: {prediction.shape}")

            class_names = self.load_class_names()
            logger.info(f"[MODEL LOADING] Loaded {len(class_names)} class names")
            if prediction.shape[1] != len(class_names):
                logger.error(f"Model output mismatch: Model outputs {prediction.shape[1]} classes, but class_names.json has {len(class_names)} classes")
                logger.error("CRITICAL: Model and class names are incompatible!")
                logger.error("Please update class_names.json to match your model or retrain the model")
                return None

            self.loaded_models[model_name] = model
            logger.info(f"[MODEL LOADING] ✓ Successfully loaded shot classifier model with input shape: {model.input_shape}")
            logger.info(f"[MODEL LOADING] ✓ Model ready for inference")
            return model
        except Exception as e:
            logger.error(f"[MODEL LOADING] ✗ Failed to load shot classifier: {e}")
            logger.error(f"[MODEL LOADING] Exception type: {type(e).__name__}")
            logger.error(f"[MODEL LOADING] Full error: {str(e)}")
            import traceback
            logger.error(f"[MODEL LOADING] Traceback:\n{traceback.format_exc()}")
            logger.error("CRITICAL: Real model failed to load!")
            logger.error("Check if the model file is corrupted or incompatible with current TensorFlow version")
            return None
    
    
    def load_class_names(self) -> Dict[int, str]:
        """Load class names for shot classification"""
        class_file = self.model_path / "class_names.json"
        
        if class_file.exists():
            try:
                with open(class_file, 'r') as f:
                    class_data = json.load(f)
                    
                    # Handle both dict and list formats
                    if isinstance(class_data, dict):
                        class_names = {}
                        for key, value in class_data.items():
                            class_names[int(key)] = value
                        logger.info(f"Loaded {len(class_names)} class names from file (dict format)")
                        return class_names
                    elif isinstance(class_data, list):
                        class_names = {}
                        for i, name in enumerate(class_data):
                            class_names[i] = name
                        logger.info(f"Loaded {len(class_names)} class names from file (list format)")
                        return class_names
                    else:
                        logger.error("Class names file format is invalid - must be dict or list")
            except Exception as e:
                logger.error(f"Failed to load class names: {e}")
        
        # No fallback - class names file is required
        logger.error("Class names file is required - analysis cannot proceed")
        return {}
    
    def load_shot_standards(self) -> Dict[str, Any]:
        """Load shot technique standards"""
        standards_file = self.model_path / "shot_standards.json"
        
        if standards_file.exists():
            try:
                with open(standards_file, 'r') as f:
                    return json.load(f)
            except Exception as e:
                logger.error(f"Failed to load shot standards: {e}")
        
        # Return empty dict if no standards file
        logger.error("Shot standards file not found - analysis may be incomplete")
        return {}
    
    
    def save_model(self, model: tf.keras.Model, model_name: str, metadata: Dict[str, Any] = None):
        """Save a model with metadata"""
        model_file = self.model_path / f"{model_name}.h5"
        
        try:
            model.save(str(model_file))
            logger.info(f"Saved model {model_name}")
            
            if metadata:
                self.model_metadata[model_name] = metadata
                self._save_metadata()
                
        except Exception as e:
            logger.error(f"Failed to save model {model_name}: {e}")
    
    def _save_metadata(self):
        """Save model metadata to file"""
        metadata_file = self.model_path / "model_metadata.json"
        try:
            with open(metadata_file, 'w') as f:
                json.dump(self.model_metadata, f, indent=2)
        except Exception as e:
            logger.error(f"Failed to save model metadata: {e}")
    
    def get_model_info(self, model_name: str) -> Dict[str, Any]:
        """Get information about a model"""
        return self.model_metadata.get(model_name, {})
    
    def list_available_models(self) -> Dict[str, bool]:
        """List all available models and their status"""
        models = {}
        
        # Check for shot classifier
        shot_classifier_file = self.model_path / "cricket_shot_classifier.h5"
        models["cricket_shot_classifier"] = shot_classifier_file.exists()
        
        # Check for class names
        class_names_file = self.model_path / "class_names.json"
        models["class_names"] = class_names_file.exists()
        
        # Check for shot standards
        standards_file = self.model_path / "shot_standards.json"
        models["shot_standards"] = standards_file.exists()
        
        return models
    
    def validate_models(self) -> Dict[str, str]:
        """Validate all models and return status"""
        validation_results = {}
        
        # Validate shot classifier
        try:
            classifier = self.load_shot_classifier()
            if classifier is not None:
                # Test with test input (correct shape for image model)
                test_input = np.random.random((1, 224, 224, 3))
                prediction = classifier.predict(test_input, verbose=0)
                
                # Check if prediction shape is correct
                class_names = self.load_class_names()
                if prediction.shape[1] == len(class_names):
                    validation_results["cricket_shot_classifier"] = "OK"
                else:
                    validation_results["cricket_shot_classifier"] = f"SHAPE_MISMATCH: Expected {len(class_names)}, got {prediction.shape[1]}"
            else:
                validation_results["cricket_shot_classifier"] = "FAILED"
        except Exception as e:
            validation_results["cricket_shot_classifier"] = f"ERROR: {str(e)}"
        
        # Validate class names
        try:
            class_names = self.load_class_names()
            if class_names and len(class_names) > 0:
                validation_results["class_names"] = f"OK ({len(class_names)} classes)"
            else:
                validation_results["class_names"] = "EMPTY"
        except Exception as e:
            validation_results["class_names"] = f"ERROR: {str(e)}"
        
        # Validate shot standards
        try:
            standards = self.load_shot_standards()
            if standards and len(standards) > 0:
                validation_results["shot_standards"] = f"OK ({len(standards)} standards)"
            else:
                validation_results["shot_standards"] = "EMPTY"
        except Exception as e:
            validation_results["shot_standards"] = f"ERROR: {str(e)}"
        
        return validation_results
    
    def reload_models(self):
        """Reload all models (useful for hot-swapping)"""
        logger.info("Reloading all models...")
        self.loaded_models.clear()
        self._load_metadata()
        
        # Pre-load critical models
        self.load_shot_classifier()
        logger.info("Model reload completed")

# Global model loader instance
model_loader = ModelLoader()