"""
Gemini-Powered Intelligent Cricket Coaching Feedback Service
Uses Google Gemini 1.5 Pro for multimodal analysis combining vision + structured data
"""

import os
import json
import logging
import datetime
from typing import Dict, Any, Optional, List
from PIL import Image
import google.generativeai as genai

logger = logging.getLogger(__name__)

class GeminiFeedbackService:
    """Advanced cricket coaching feedback using Gemini multimodal AI"""

    def __init__(self):
        """Initialize Gemini API with configuration"""
        try:
            # Configure Gemini API
            api_key = os.getenv('GEMINI_API_KEY')
            if not api_key or api_key == 'your_api_key_here':
                raise ValueError("GEMINI_API_KEY not configured in .env file")

            genai.configure(api_key=api_key)

            # Use Gemini 2.5 Flash for vision + reasoning (fast and cost-effective)
            model_name = os.getenv('GEMINI_MODEL', 'gemini-2.5-flash')
            self.model = genai.GenerativeModel(model_name)

            logger.info(f"GeminiFeedbackService initialized with model: {model_name}")

        except Exception as e:
            logger.error(f"Failed to initialize GeminiFeedbackService: {e}")
            raise

    def generate_intelligent_feedback(
        self,
        analysis,
        image_path: str,
        user,
        previous_analyses: List = None
    ) -> Dict[str, Any]:
        """
        Generate comprehensive AI coaching feedback

        Args:
            analysis: Analysis model instance with pose data, angles, scores
            image_path: Path to original uploaded cricket image
            user: User model instance with profile and goals
            previous_analyses: Last 5 analyses for progress context

        Returns:
            Structured feedback dictionary with natural language coaching
        """
        try:
            logger.info(f"Generating Gemini feedback for analysis {analysis.id}")

            # 1. Build comprehensive prompt with all context
            prompt = self._build_coaching_prompt(
                analysis=analysis,
                user=user,
                previous_analyses=previous_analyses or []
            )

            # 2. Load and prepare image
            image = self._load_image(image_path)

            # 3. Call Gemini with vision + structured data
            logger.info("Sending request to Gemini API...")
            response = self.model.generate_content([
                prompt,
                image
            ])

            # 4. Parse JSON response
            feedback = self._parse_gemini_response(response.text)

            # 5. Add metadata
            feedback['metadata'] = {
                'analysis_id': str(analysis.id),
                'generated_at': datetime.datetime.now().isoformat(),
                'feedback_version': '2.0_gemini',
                'model': os.getenv('GEMINI_MODEL', 'gemini-1.5-pro'),
                'generation_time_seconds': None  # Could add timing
            }

            logger.info(f"Successfully generated Gemini feedback for analysis {analysis.id}")
            return feedback

        except Exception as e:
            logger.error(f"Gemini feedback generation failed: {e}", exc_info=True)
            # Return fallback feedback
            return self._generate_fallback_feedback(analysis, str(e))

    def _build_coaching_prompt(
        self,
        analysis,
        user,
        previous_analyses: List
    ) -> str:
        """Build comprehensive coaching prompt with all context"""

        # Extract analysis data
        pose_summary = self._format_pose_summary(analysis.pose_data)
        angle_data = self._format_angle_data(analysis.angle_analysis)
        shot_info = self._format_shot_info(analysis.shot_classification)
        technique_scores = self._format_technique_scores(analysis.technique_scores)

        # User context
        skill_level = self._get_skill_level(user)
        goals = self._get_user_goals(user)
        progress_summary = self._summarize_progress(previous_analyses)

        prompt = f"""You are an expert cricket batting coach with 20+ years of experience coaching players from grassroots to international level.

**YOUR TASK:**
Analyze this cricket batting image and provide comprehensive, personalized coaching feedback.

**PLAYER INFORMATION:**
- Skill Level: {skill_level}
- Goals: {goals}
- Recent Progress: {progress_summary}

**ANALYSIS DATA:**

1. **POSE DETECTION:**
{pose_summary}

2. **JOINT ANGLES (degrees):**
{angle_data}

3. **SHOT CLASSIFICATION:**
{shot_info}

4. **TECHNIQUE SCORES (0-100):**
{technique_scores}

**YOUR COACHING APPROACH:**

1. **VISUAL ANALYSIS** - Describe what you see in the image:
   - Bat position, angle, and trajectory
   - Body rotation and weight transfer
   - Head position and eye level
   - Foot positioning and balance
   - Shot execution phase

2. **BIOMECHANICAL ASSESSMENT** - Analyze the kinetic chain:
   - Feet foundation → Hips → Shoulders → Arms → Bat
   - Power generation sources
   - Balance and stability

3. **ANGLE-BY-ANGLE COACHING** - For each key angle:
   - Visual observation
   - Why it matters for THIS specific shot
   - Biomechanical impact
   - If not optimal: specific drills with feel cues

4. **PERSONALIZED COACHING PLAN** - Adapt to player level:
   - Immediate focus (this week)
   - 30-day progressive plan
   - Practice structure and frequency

**OUTPUT FORMAT - Return ONLY valid JSON:**

{{
  "overall_assessment": {{
    "summary": "2-3 sentence holistic assessment",
    "technical_level": "Beginner|Intermediate|Advanced|Professional",
    "key_strength": "Primary strength observed",
    "key_weakness": "Primary area needing work",
    "readiness_score": 0-100
  }},

  "visual_analysis": {{
    "what_i_see": "Detailed description of image",
    "shot_phase": "Setup|Backswing|Impact|Follow-through",
    "bat_path": "Description of bat trajectory",
    "body_mechanics": "Overall body movement quality",
    "notable_details": ["Detail 1", "Detail 2", "Detail 3"]
  }},

  "biomechanical_breakdown": {{
    "kinetic_chain": {{
      "feet_foundation": {{
        "quality": "Excellent|Good|Needs Work|Poor",
        "explanation": "Why this rating",
        "impact_on_shot": "How it affects the shot"
      }},
      "hip_rotation": {{"quality": "...", "explanation": "...", "impact_on_shot": "..."}},
      "shoulder_alignment": {{"quality": "...", "explanation": "...", "impact_on_shot": "..."}},
      "arm_mechanics": {{"quality": "...", "explanation": "...", "impact_on_shot": "..."}},
      "wrist_position": {{"quality": "...", "explanation": "...", "impact_on_shot": "..."}}
    }},
    "power_generation": {{
      "efficiency_score": 0-100,
      "sources": ["Source 1", "Source 2"],
      "improvement_potential": "Explanation"
    }},
    "balance_stability": {{
      "center_of_mass": "Analysis",
      "weight_distribution": "Front|Back|Balanced",
      "stability_throughout": "Assessment"
    }}
  }},

  "angle_by_angle_intelligent_analysis": [
    {{
      "joint": "Left Elbow|Right Knee|etc",
      "measured_angle": 0.0,
      "visual_observation": "What I see in the image",
      "professional_range": "Typical range for this shot",
      "your_status": "Optimal|Good|Needs Adjustment",
      "contextual_assessment": "Why this angle matters for YOUR shot and body",
      "biomechanical_reasoning": "How this affects power/accuracy/balance",
      "if_not_optimal": {{
        "target_angle": 0.0,
        "adjustment_explanation": "What to change",
        "why_change_helps": "Biomechanical benefit",
        "feel_cues": ["What it should feel like"],
        "common_mistakes": ["Mistake 1"],
        "drill_progression": [
          {{
            "step": 1,
            "drill": "Specific drill name",
            "focus": "What to focus on",
            "duration": "How long",
            "success_indicator": "How you know it's working"
          }}
        ]
      }}
    }}
  ],

  "technique_priorities": [
    {{
      "priority": 1,
      "category": "Footwork|Balance|Bat Swing|Head Position|etc",
      "issue": "Clear description",
      "why_it_matters": "Impact on performance",
      "evidence": "What shows this in image/data",
      "solution": {{
        "concept": "Mental model",
        "technical_fix": "Physical adjustment",
        "feel_vs_real": "What it feels like vs looks like",
        "practice_method": "How to practice",
        "timeline": "Expected improvement time"
      }},
      "related_issues": ["Connected problems"]
    }}
  ],

  "personalized_coaching_plan": {{
    "immediate_focus": ["Thing 1 for this week", "Thing 2 for this week"],
    "30_day_plan": {{
      "week_1": {{"focus": "...", "drills": ["..."], "metrics": "..."}},
      "week_2": {{"focus": "...", "drills": ["..."], "metrics": "..."}},
      "week_3": {{"focus": "...", "drills": ["..."], "metrics": "..."}},
      "week_4": {{"focus": "...", "drills": ["..."], "metrics": "..."}}
    }},
    "practice_structure": {{
      "recommended_frequency": "X times per week",
      "session_structure": "Warm-up → Drills → Practice",
      "key_metrics_to_track": ["Metric 1", "Metric 2"]
    }}
  }},

  "progress_intelligence": {{
    "compared_to_previous": "{progress_summary}",
    "patterns_identified": ["Pattern 1", "Pattern 2"],
    "learning_trajectory": "On track|Ahead|Needs attention",
    "next_milestone": "What they're working towards",
    "estimated_time_to_next_level": "Realistic timeline"
  }},

  "motivational_coaching": {{
    "genuine_praise": "Specific things done well",
    "encouraging_message": "Personalized encouragement",
    "realistic_expectations": "What to expect in 30 days",
    "mental_game_tip": "Psychological aspect"
  }},

  "safety_considerations": [
    {{
      "concern": "Potential injury risk",
      "severity": "Low|Medium|High",
      "explanation": "Why this is a concern",
      "prevention": "How to address"
    }}
  ],

  "equipment_recommendations": [
    {{
      "item": "Bat|Pads|Shoes|etc",
      "observation": "What I noticed",
      "suggestion": "Recommendation",
      "impact": "How this helps"
    }}
  ]
}}

**IMPORTANT GUIDELINES:**
1. Be SPECIFIC - avoid generic advice
2. Use proper cricket terminology
3. Explain WHY, not just WHAT
4. Tailor advice to player's level
5. Be encouraging but honest
6. Connect multiple aspects - show relationships
7. Provide actionable steps
8. Use feel cues to help understanding
9. Consider safety implications

Return ONLY the JSON object. No markdown formatting, no extra text.
"""

        return prompt

    def _format_pose_summary(self, pose_data) -> str:
        """Format pose landmarks summary"""
        if not pose_data:
            return "No pose data available"

        try:
            summary = []
            summary.append(f"- Overall confidence: {pose_data.overall_confidence:.2f}")
            summary.append(f"- Landmarks detected: {pose_data.landmarks_detected}/19")
            summary.append(f"- Pose quality score: {pose_data.pose_quality_score:.1f}/100")
            return "\n".join(summary)
        except Exception as e:
            return f"Pose data available but formatting error: {e}"

    def _format_angle_data(self, angle_analysis) -> str:
        """Format angle measurements"""
        if not angle_analysis:
            return "No angle data available"

        try:
            angles = []
            if angle_analysis.left_elbow_angle:
                angles.append(f"- Left elbow: {angle_analysis.left_elbow_angle:.1f}°")
            if angle_analysis.right_elbow_angle:
                angles.append(f"- Right elbow: {angle_analysis.right_elbow_angle:.1f}°")
            if angle_analysis.left_knee_angle:
                angles.append(f"- Left knee: {angle_analysis.left_knee_angle:.1f}°")
            if angle_analysis.right_knee_angle:
                angles.append(f"- Right knee: {angle_analysis.right_knee_angle:.1f}°")
            if angle_analysis.balance_score:
                angles.append(f"- Balance score: {angle_analysis.balance_score:.1f}/100")
            return "\n".join(angles) if angles else "Angle data available"
        except Exception as e:
            return f"Angle data available but formatting error: {e}"

    def _format_shot_info(self, shot_classification) -> str:
        """Format shot classification"""
        if not shot_classification:
            return "No shot classification available"

        try:
            return f"""- Predicted shot: {shot_classification.predicted_shot}
- Confidence: {shot_classification.confidence * 100:.1f}%
- Category: {shot_classification.shot_category or 'Unknown'}"""
        except Exception as e:
            return f"Shot classification available but formatting error: {e}"

    def _format_technique_scores(self, scores) -> str:
        """Format technique scores"""
        if not scores:
            return "No technique scores available"

        try:
            return f"""- Technique: {scores.technique_score:.1f}/100
- Balance: {scores.balance_score:.1f}/100
- Timing: {scores.timing_score:.1f}/100
- Power: {scores.power_score:.1f}/100
- Accuracy: {scores.accuracy_score:.1f}/100"""
        except Exception as e:
            return f"Technique scores available but formatting error: {e}"

    def _get_skill_level(self, user) -> str:
        """Get user's skill level"""
        try:
            if hasattr(user, 'cricket_profile') and user.cricket_profile:
                return user.cricket_profile.playing_level or "Intermediate"
            return "Intermediate"
        except:
            return "Intermediate"

    def _get_user_goals(self, user) -> str:
        """Get user's cricket goals"""
        try:
            if hasattr(user, 'cricket_profile') and user.cricket_profile:
                goals = user.cricket_profile.goals
                return ', '.join(goals) if goals else "General improvement"
            return "General improvement"
        except:
            return "General improvement"

    def _summarize_progress(self, previous_analyses: List) -> str:
        """Summarize recent progress"""
        if not previous_analyses or len(previous_analyses) == 0:
            return "First analysis - no history available"

        try:
            scores = [a.overall_score for a in previous_analyses if a.overall_score]
            if not scores:
                return "Previous analyses available but no scores"

            latest = scores[0]
            avg = sum(scores) / len(scores)

            if len(scores) > 1:
                trend = "improving" if scores[0] > scores[-1] else "stable"
            else:
                trend = "first scored analysis"

            return f"Last {len(scores)} analyses: avg={avg:.1f}, latest={latest:.1f}, trend={trend}"
        except Exception as e:
            return f"Progress data available: {len(previous_analyses)} analyses"

    def _load_image(self, image_path: str) -> Image.Image:
        """Load and prepare image for Gemini"""
        try:
            if not os.path.exists(image_path):
                raise FileNotFoundError(f"Image not found: {image_path}")

            image = Image.open(image_path)
            logger.info(f"Loaded image: {image.size} pixels, {image.mode} mode")
            return image

        except Exception as e:
            logger.error(f"Error loading image: {e}")
            raise

    def _parse_gemini_response(self, response_text: str) -> Dict:
        """Parse Gemini's JSON response"""
        try:
            # Remove markdown code blocks if present
            clean_text = response_text.strip()

            if '```json' in clean_text:
                clean_text = clean_text.split('```json')[1].split('```')[0]
            elif '```' in clean_text:
                clean_text = clean_text.split('```')[1].split('```')[0]

            feedback = json.loads(clean_text.strip())
            logger.info("Successfully parsed Gemini JSON response")
            return feedback

        except json.JSONDecodeError as e:
            logger.error(f"Failed to parse Gemini response: {e}")
            logger.error(f"Response text (first 500 chars): {response_text[:500]}")
            raise ValueError(f"Invalid JSON response from Gemini: {e}")

    def _generate_fallback_feedback(self, analysis, error_msg: str) -> Dict:
        """Generate basic fallback feedback if Gemini fails"""
        logger.warning("Using fallback feedback due to Gemini error")

        return {
            "success": False,
            "error": "Advanced AI feedback unavailable",
            "error_details": error_msg,
            "overall_assessment": {
                "summary": "Analysis completed but advanced AI feedback is temporarily unavailable. Basic analysis data is available.",
                "technical_level": "Assessment pending",
                "readiness_score": analysis.overall_score or 0
            },
            "fallback": True,
            "metadata": {
                "analysis_id": str(analysis.id),
                "generated_at": datetime.datetime.now().isoformat(),
                "feedback_version": "1.0_fallback"
            }
        }
