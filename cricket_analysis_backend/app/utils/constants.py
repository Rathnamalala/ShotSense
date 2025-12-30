"""
Application Constants
"""

# Cricket shot types
SHOT_TYPES = [
    'Cover Drive',
    'Straight Drive', 
    'On Drive',
    'Off Drive',
    'Cut Shot',
    'Square Cut',
    'Late Cut',
    'Pull Shot',
    'Hook Shot',
    'Sweep Shot',
    'Reverse Sweep',
    'Paddle Sweep',
    'Forward Defense',
    'Backward Defense',
    'Leg Glance',
    'Flick Shot',
    'Loft Shot',
    'Other'
]

# Player skill levels
PLAYER_LEVELS = [
    'Beginner',
    'Intermediate', 
    'Advanced',
    'Professional'
]

# Cricket positions
CRICKET_POSITIONS = [
    'Batsman',
    'Bowler',
    'All-rounder',
    'Wicket-keeper'
]

# Batting styles
BATTING_STYLES = [
    'Right-hand bat',
    'Left-hand bat'
]

# Bowling styles
BOWLING_STYLES = [
    'Right-arm fast',
    'Left-arm fast',
    'Right-arm medium',
    'Left-arm medium',
    'Right-arm off-spin',
    'Left-arm orthodox',
    'Right-arm leg-spin',
    'Left-arm leg-spin'
]

# Shot categories
SHOT_CATEGORIES = [
    'Drive',
    'Cut',
    'Pull',
    'Sweep',
    'Defense',
    'Leg_Side',
    'Loft',
    'Other'
]

# Shot power types
SHOT_POWER_TYPES = [
    'Defensive',
    'Moderate',
    'Aggressive'
]

# Shot directions
SHOT_DIRECTIONS = [
    'Straight',
    'Off_Side',
    'Leg_Side',
    'Behind_Square',
    'Square',
    'Fine',
    'Backward'
]

# Analysis statuses
ANALYSIS_STATUSES = [
    'pending',
    'processing',
    'completed',
    'failed',
    'deleted'
]

# Processing stages
PROCESSING_STAGES = [
    'uploaded',
    'pose_detection',
    'angle_calculation',
    'shot_classification',
    'scoring',
    'feedback_generation',
    'completed'
]

# User roles
USER_ROLES = [
    'player',
    'coach',
    'admin'
]

# File types
ALLOWED_IMAGE_EXTENSIONS = ['png', 'jpg', 'jpeg', 'gif', 'bmp', 'webp']
ALLOWED_VIDEO_EXTENSIONS = ['mp4', 'avi', 'mov', 'wmv', 'flv', 'webm']
ALL_ALLOWED_EXTENSIONS = ALLOWED_IMAGE_EXTENSIONS + ALLOWED_VIDEO_EXTENSIONS

# Error messages
ERROR_MESSAGES = {
    'INVALID_CREDENTIALS': 'Invalid email or password',
    'USER_NOT_FOUND': 'User not found',
    'EMAIL_ALREADY_EXISTS': 'Email address already registered',
    'USERNAME_TAKEN': 'Username already taken',
    'WEAK_PASSWORD': 'Password does not meet security requirements',
    'INVALID_TOKEN': 'Invalid or expired token',
    'ACCESS_DENIED': 'Access denied',
    'FILE_TOO_LARGE': 'File size exceeds maximum limit',
    'INVALID_FILE_TYPE': 'File type not supported',
    'ANALYSIS_FAILED': 'Analysis processing failed',
    'POSE_NOT_DETECTED': 'No pose detected in image',
    'POOR_IMAGE_QUALITY': 'Image quality too low for analysis',
    'SERVER_ERROR': 'Internal server error occurred',
    'VALIDATION_ERROR': 'Data validation failed',
    'RATE_LIMIT_EXCEEDED': 'Rate limit exceeded',
    'PREMIUM_REQUIRED': 'Premium subscription required',
    'MAINTENANCE_MODE': 'System under maintenance'
}

# Success messages
SUCCESS_MESSAGES = {
    'USER_REGISTERED': 'User registered successfully',
    'LOGIN_SUCCESSFUL': 'Login successful',
    'PROFILE_UPDATED': 'Profile updated successfully',
    'PASSWORD_CHANGED': 'Password changed successfully',
    'ANALYSIS_CREATED': 'Analysis created successfully',
    'ANALYSIS_COMPLETED': 'Analysis completed successfully',
    'FILE_UPLOADED': 'File uploaded successfully',
    'FEEDBACK_GENERATED': 'Feedback generated successfully'
}

# API Configuration
DEFAULT_PAGE_SIZE = 20
MAX_PAGE_SIZE = 100
DEFAULT_RATE_LIMIT = '100 per hour'
MAX_FILE_SIZE = 16 * 1024 * 1024  # 16MB
POSE_CONFIDENCE_THRESHOLD = 0.5
SHOT_CLASSIFICATION_THRESHOLD = 0.7

# Model Configuration
MODEL_VERSIONS = {
    'pose_analyzer': '1.0',
    'shot_classifier': '1.0',
    'angle_calculator': '1.0'
}

# Scoring Thresholds
SCORE_THRESHOLDS = {
    'excellent': 85,
    'good': 75,
    'average': 60,
    'below_average': 45,
    'poor': 0
}

# Angle Ranges (in degrees)
IDEAL_ANGLE_RANGES = {
    'elbow_angle': {'min': 120, 'max': 160, 'ideal': 140},
    'knee_angle': {'min': 140, 'max': 180, 'ideal': 160},
    'shoulder_alignment': {'min': -10, 'max': 10, 'ideal': 0},
    'spine_angle': {'min': -15, 'max': 15, 'ideal': 0}
}

# Feedback Categories
FEEDBACK_CATEGORIES = [
    'Stance',
    'Footwork',
    'Bat_Swing',
    'Balance',
    'Timing',
    'Follow_Through',
    'Head_Position',
    'Body_Alignment'
]

# Priority Levels
PRIORITY_LEVELS = ['High', 'Medium', 'Low']

# Improvement Trends
IMPROVEMENT_TRENDS = ['Improving', 'Stable', 'Declining', 'Insufficient_Data']

# Time Periods for Analytics
TIME_PERIODS = {
    'week': 7,
    'month': 30,
    'quarter': 90,
    'year': 365
}