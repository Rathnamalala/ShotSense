"""
Helper Functions
"""

import uuid
import re
import os
from datetime import datetime
from typing import Any, Optional, Dict

def generate_unique_id() -> str:
    """Generate a unique identifier"""
    return str(uuid.uuid4())

def format_datetime(dt: datetime, format_str: str = '%Y-%m-%d %H:%M:%S') -> str:
    """Format datetime object to string"""
    if not dt:
        return ''
    return dt.strftime(format_str)

def sanitize_filename(filename: str) -> str:
    """Sanitize filename for safe storage"""
    # Remove dangerous characters
    filename = re.sub(r'[^\w\-_\.]', '_', filename)
    # Limit length
    name, ext = os.path.splitext(filename)
    if len(name) > 50:
        name = name[:50]
    return f"{name}{ext}"

def calculate_age(birth_date: datetime) -> Optional[int]:
    """Calculate age from birth date"""
    if not birth_date:
        return None
    
    today = datetime.now()
    age = today.year - birth_date.year
    
    # Adjust if birthday hasn't occurred this year
    if today.month < birth_date.month or (today.month == birth_date.month and today.day < birth_date.day):
        age -= 1
    
    return age

def parse_query_params(args: Dict[str, Any]) -> Dict[str, Any]:
    """Parse and validate query parameters"""
    parsed = {}
    
    # Pagination
    parsed['limit'] = min(int(args.get('limit', 20)), 100)
    parsed['skip'] = max(int(args.get('skip', 0)), 0)
    
    # Sorting
    parsed['sort_by'] = args.get('sort_by', 'created_at')
    parsed['sort_order'] = args.get('sort_order', 'desc')
    
    # Filtering
    if 'status' in args:
        parsed['status'] = args['status']
    if 'category' in args:
        parsed['category'] = args['category']
    if 'level' in args:
        parsed['level'] = args['level']
    
    return parsed

def format_file_size(size_bytes: int) -> str:
    """Format file size in human readable format"""
    if size_bytes == 0:
        return "0B"
    
    size_names = ["B", "KB", "MB", "GB", "TB"]
    i = 0
    while size_bytes >= 1024 and i < len(size_names) - 1:
        size_bytes /= 1024.0
        i += 1
    
    return f"{size_bytes:.1f}{size_names[i]}"

def truncate_text(text: str, max_length: int = 100, suffix: str = "...") -> str:
    """Truncate text to specified length"""
    if not text or len(text) <= max_length:
        return text
    
    return text[:max_length - len(suffix)] + suffix

def normalize_score(score: float, min_val: float = 0, max_val: float = 100) -> float:
    """Normalize score to specified range"""
    return max(min_val, min(max_val, score))

def calculate_percentage_change(old_value: float, new_value: float) -> float:
    """Calculate percentage change between two values"""
    if old_value == 0:
        return 100.0 if new_value > 0 else 0.0
    
    return ((new_value - old_value) / old_value) * 100

def get_score_grade(score: float) -> str:
    """Get letter grade for numeric score"""
    if score >= 90:
        return 'A+'
    elif score >= 85:
        return 'A'
    elif score >= 80:
        return 'A-'
    elif score >= 75:
        return 'B+'
    elif score >= 70:
        return 'B'
    elif score >= 65:
        return 'B-'
    elif score >= 60:
        return 'C+'
    elif score >= 55:
        return 'C'
    elif score >= 50:
        return 'C-'
    elif score >= 45:
        return 'D+'
    elif score >= 40:
        return 'D'
    else:
        return 'F'

def is_valid_object_id(object_id: str) -> bool:
    """Check if string is a valid MongoDB ObjectId"""
    return bool(re.match(r'^[0-9a-fA-F]{24}$', object_id))

def mask_email(email: str) -> str:
    """Mask email address for privacy"""
    if not email or '@' not in email:
        return email
    
    username, domain = email.split('@', 1)
    
    if len(username) <= 2:
        masked_username = username
    else:
        masked_username = username[0] + '*' * (len(username) - 2) + username[-1]
    
    return f"{masked_username}@{domain}"

def deep_merge_dicts(dict1: Dict, dict2: Dict) -> Dict:
    """Deep merge two dictionaries"""
    result = dict1.copy()
    
    for key, value in dict2.items():
        if key in result and isinstance(result[key], dict) and isinstance(value, dict):
            result[key] = deep_merge_dicts(result[key], value)
        else:
            result[key] = value
    
    return result