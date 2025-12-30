"""
Shots Routes
"""

import logging
from flask import Blueprint, request, jsonify
from app.middleware.auth_middleware import jwt_required_with_user

logger = logging.getLogger(__name__)

shots_bp = Blueprint('shots', __name__)

# Cricket shot types data (static for now - could be moved to database later)
CRICKET_SHOTS = {
    'cover_drive': {
        'name': 'Cover Drive',
        'category': 'drive',
        'difficulty': 'medium',
        'description': 'A classic cricket shot played through the covers, typically to a full-length delivery outside off stump.',
        'technique_points': [
            'Get to the pitch of the ball',
            'Keep your head steady and eyes level',
            'Transfer weight onto front foot',
            'Drive through the line of the ball',
            'High elbow finish'
        ],
        'key_muscles': ['shoulders', 'core', 'legs'],
        'common_mistakes': ['Playing away from body', 'Not moving feet to the pitch', 'Lifting head too early']
    },
    'straight_drive': {
        'name': 'Straight Drive',
        'category': 'drive',
        'difficulty': 'medium',
        'description': 'The most elegant cricket shot, played straight back down the ground.',
        'technique_points': [
            'Present full face of the bat',
            'Keep head still and over the ball',
            'Transfer weight forward',
            'Drive straight through the line',
            'Hold the pose'
        ],
        'key_muscles': ['shoulders', 'core', 'wrists'],
        'common_mistakes': ['Not getting forward enough', 'Playing across the line', 'Rushing the shot']
    },
    'pull_shot': {
        'name': 'Pull Shot',
        'category': 'horizontal',
        'difficulty': 'hard',
        'description': 'Aggressive shot played to short-pitched deliveries, hit between square leg and mid-wicket.',
        'technique_points': [
            'Get into position early',
            'Transfer weight onto back foot',
            'Swivel and turn shoulders',
            'Hit ball in front of square',
            'Roll wrists on impact'
        ],
        'key_muscles': ['shoulders', 'core', 'hips'],
        'common_mistakes': ['Top edging', 'Not getting into position early', 'Hitting in the air']
    },
    'cut_shot': {
        'name': 'Cut Shot',
        'category': 'horizontal',
        'difficulty': 'medium',
        'description': 'Shot played to short and wide deliveries outside off stump, hit through point region.',
        'technique_points': [
            'Get on top of the bounce',
            'Stay back and across',
            'Use strong bottom hand',
            'Cut late and hard',
            'Keep ball along the ground'
        ],
        'key_muscles': ['wrists', 'forearms', 'shoulders'],
        'common_mistakes': ['Chasing wide balls', 'Not getting on top', 'Hitting too early']
    },
    'square_drive': {
        'name': 'Square Drive',
        'category': 'drive',
        'difficulty': 'medium',
        'description': 'Drive played square of the wicket through the point region.',
        'technique_points': [
            'Lean into the shot',
            'Get close to the pitch',
            'Open the face slightly',
            'Drive through the line',
            'Follow through towards point'
        ],
        'key_muscles': ['shoulders', 'core', 'wrists'],
        'common_mistakes': ['Opening face too much', 'Not getting forward', 'Slicing the ball']
    },
    'hook_shot': {
        'name': 'Hook Shot',
        'category': 'horizontal',
        'difficulty': 'very_hard',
        'description': 'Aggressive shot to short-pitched balls aimed at the body, hit behind square leg.',
        'technique_points': [
            'Watch ball early',
            'Get inside the line',
            'Swivel and duck',
            'Hit with control',
            'Aim behind square'
        ],
        'key_muscles': ['shoulders', 'core', 'reflexes'],
        'common_mistakes': ['Top edging', 'Not watching ball', 'Losing balance']
    },
    'leg_glance': {
        'name': 'Leg Glance',
        'category': 'deflection',
        'difficulty': 'easy',
        'description': 'Delicate shot that deflects the ball off the pads towards fine leg.',
        'technique_points': [
            'Get bat behind pad',
            'Use soft hands',
            'Just deflect, don\'t hit',
            'Aim fine of square leg',
            'Keep head still'
        ],
        'key_muscles': ['wrists', 'forearms'],
        'common_mistakes': ['Hitting too hard', 'Missing the ball', 'Not using soft hands']
    },
    'flick_shot': {
        'name': 'Flick Shot',
        'category': 'wrist_shot',
        'difficulty': 'medium',
        'description': 'Wristy shot played to balls on leg stump, flicked through mid-wicket.',
        'technique_points': [
            'Get head over the ball',
            'Use strong wrists',
            'Turn ball to leg side',
            'Keep balance',
            'Follow through low'
        ],
        'key_muscles': ['wrists', 'forearms', 'core'],
        'common_mistakes': ['Closing face too early', 'Not getting head over ball', 'Losing balance']
    },
    'sweep_shot': {
        'name': 'Sweep Shot',
        'category': 'unconventional',
        'difficulty': 'hard',
        'description': 'Shot played by getting down on one knee to spin bowling, hit behind square leg.',
        'technique_points': [
            'Get down early',
            'Keep head still',
            'Sweep hard and low',
            'Hit with bat close to pad',
            'Aim behind square'
        ],
        'key_muscles': ['core', 'legs', 'shoulders'],
        'common_mistakes': ['Getting out too early', 'Sweeping in the air', 'Not committing fully']
    },
    'reverse_sweep': {
        'name': 'Reverse Sweep',
        'category': 'unconventional',
        'difficulty': 'very_hard',
        'description': 'Advanced shot where batsman reverses grip to hit ball behind point.',
        'technique_points': [
            'Change grip early',
            'Get down low',
            'Keep eyes on ball',
            'Hit late and fine',
            'Practice extensively'
        ],
        'key_muscles': ['wrists', 'core', 'flexibility'],
        'common_mistakes': ['Changing grip too late', 'Not practicing enough', 'Mistiming']
    }
}

@shots_bp.route('/types', methods=['GET'])
def get_shot_types():
    """Get all cricket shot types"""
    try:
        # Return list of all shot types with basic info
        shots_list = []
        for shot_id, shot_data in CRICKET_SHOTS.items():
            shots_list.append({
                'id': shot_id,
                'name': shot_data['name'],
                'category': shot_data['category'],
                'difficulty': shot_data['difficulty'],
                'description': shot_data['description']
            })
        
        return jsonify({
            'success': True,
            'shots': shots_list,
            'total': len(shots_list)
        }), 200
        
    except Exception as e:
        logger.error(f"Get shot types error: {e}")
        return jsonify({
            'success': False,
            'error': 'Failed to get shot types',
            'message': 'An unexpected error occurred'
        }), 500

@shots_bp.route('/<shot_id>', methods=['GET'])
def get_shot_details(shot_id):
    """Get detailed information about a specific cricket shot"""
    try:
        if shot_id not in CRICKET_SHOTS:
            return jsonify({
                'success': False,
                'error': 'Shot not found',
                'message': f'Shot type "{shot_id}" not found'
            }), 404
        
        shot_data = CRICKET_SHOTS[shot_id].copy()
        shot_data['id'] = shot_id
        
        return jsonify({
            'success': True,
            'shot': shot_data
        }), 200
        
    except Exception as e:
        logger.error(f"Get shot details error: {e}")
        return jsonify({
            'success': False,
            'error': 'Failed to get shot details',
            'message': 'An unexpected error occurred'
        }), 500

@shots_bp.route('/<shot_id>/guidelines', methods=['GET'])
def get_shot_guidelines(shot_id):
    """Get coaching guidelines and tips for a specific shot"""
    try:
        if shot_id not in CRICKET_SHOTS:
            return jsonify({
                'success': False,
                'error': 'Shot not found',
                'message': f'Shot type "{shot_id}" not found'
            }), 404
        
        shot_data = CRICKET_SHOTS[shot_id]
        
        # Create coaching guidelines
        guidelines = {
            'shot_name': shot_data['name'],
            'technique_checklist': shot_data['technique_points'],
            'key_muscles_to_focus': shot_data['key_muscles'],
            'common_mistakes_to_avoid': shot_data['common_mistakes'],
            'practice_drills': [
                f"Practice {shot_data['name'].lower()} against tennis ball",
                f"Shadow practice {shot_data['name'].lower()} technique",
                f"Use {shot_data['name'].lower()} in net sessions",
                f"Video analysis of {shot_data['name'].lower()} execution"
            ],
            'difficulty_tips': {
                'easy': 'Focus on basic technique and timing',
                'medium': 'Work on consistency and placement',
                'hard': 'Requires extensive practice and good judgment',
                'very_hard': 'Master easier shots first, practice with experienced coach'
            }.get(shot_data['difficulty'], 'Practice regularly with proper technique')
        }
        
        return jsonify({
            'success': True,
            'guidelines': guidelines
        }), 200
        
    except Exception as e:
        logger.error(f"Get shot guidelines error: {e}")
        return jsonify({
            'success': False,
            'error': 'Failed to get shot guidelines',
            'message': 'An unexpected error occurred'
        }), 500

@shots_bp.route('/standards', methods=['GET'])
@jwt_required_with_user()
def get_shot_standards(current_user):
    """Get cricket shot standards"""
    try:
        from app.models.shot import ShotStandard
        
        # Get query parameters
        category = request.args.get('category')
        level = request.args.get('level')
        
        query = ShotStandard.objects(is_active=True)
        
        if category:
            query = query.filter(shot_category=category)
        if level:
            query = query.filter(suitable_for_levels=level)
        
        standards = [standard.to_dict() for standard in query]
        
        return jsonify({
            'success': True,
            'standards': standards
        }), 200
        
    except Exception as e:
        logger.error(f"Get shot standards error: {e}")
        return jsonify({
            'success': False,
            'error': 'Failed to get shot standards',
            'message': 'An unexpected error occurred'
        }), 500