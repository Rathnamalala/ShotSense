import { AngleAnalysis, ShotClassification } from '../types';

// Shot type mapping from backend to technique guide
const SHOT_TYPE_MAPPING: Record<string, string> = {
  'Pull Shot': 'Pull Shot',
  'Cover Drive': 'Drive',
  'Cut Shot': 'Leg Glance', // Closest approximation
  'Defensive': 'Drive', // Use drive as baseline for defensive shots
  'Forward Defense': 'Drive',
  'Drive': 'Drive',
  'Leg Glance': 'Leg Glance',
  'Sweep Shot': 'Sweep Shot'
};

// Import technique guide data for optimal angles
const OPTIMAL_ANGLES = {
  'Pull Shot': {
    knees: { optimal: 35, range: [25, 45], description: 'back knee 35-45°, front knee 15-25°' },
    elbows: { optimal: 115, range: [90, 130], description: 'bent for quick bat lift' },
    wrists: { optimal: 20, range: [15, 25], description: 'slight extension at contact' },
    hips: { optimal: 60, range: [45, 75], description: 'rotation from initial position' },
    shoulders: { optimal: 75, range: [60, 90], description: 'open chest rotation' },
    backAngle: { optimal: 75, range: [70, 85], description: 'slight forward lean' }
  },
  'Drive': {
    knees: { optimal: 20, range: [10, 30], description: 'front knee bend for stability' },
    elbows: { optimal: 140, range: [120, 160], description: 'full extension through contact' },
    wrists: { optimal: 10, range: [5, 15], description: 'firm through contact' },
    hips: { optimal: 35, range: [30, 45], description: 'hip rotation for power' },
    shoulders: { optimal: 45, range: [30, 60], description: 'square rotation with swing' },
    backAngle: { optimal: 80, range: [75, 90], description: 'upright posture' }
  },
  'Leg Glance': {
    knees: { optimal: 20, range: [15, 25], description: 'balanced bend for stability' },
    elbows: { optimal: 130, range: [120, 140], description: 'relaxed elbow position' },
    wrists: { optimal: 35, range: [30, 45], description: 'active wrist flexion' },
    hips: { optimal: 15, range: [10, 25], description: 'minimal rotation' },
    shoulders: { optimal: 30, range: [20, 40], description: 'slight opening to leg side' },
    backAngle: { optimal: 85, range: [80, 90], description: 'upright for control' }
  },
  'Sweep Shot': {
    knees: { optimal: 90, range: [85, 95], description: 'back knee down, front knee bent' },
    elbows: { optimal: 120, range: [110, 130], description: 'arms extended horizontally' },
    wrists: { optimal: 15, range: [10, 20], description: 'firm control through contact' },
    hips: { optimal: 50, range: [45, 60], description: 'open toward leg side' },
    shoulders: { optimal: 60, range: [50, 70], description: 'open to square leg' },
    backAngle: { optimal: 70, range: [60, 80], description: 'forward lean over ball' }
  }
};

interface EnhancedImprovement {
  category: 'Joint Angle' | 'Biomechanics' | 'Technique' | 'Power Transfer';
  priority: 'High' | 'Medium' | 'Low';
  currentValue: number;
  optimalValue: number;
  difference: number;
  improvement: string;
  explanation: string;
  progressiveSteps: string[];
  impact: string;
  measurement: string;
}

export interface AdvancedFeedback {
  overallAssessment: string;
  improvements: EnhancedImprovement[];
  strengths: {
    aspect: string;
    description: string;
    maintain: string;
  }[];
  practiceRecommendations: {
    drill: string;
    focus: string;
    progression: string;
  }[];
  biomechanicalInsight: string;
}

export function generateAdvancedFeedback(
  angleAnalysis: AngleAnalysis,
  shotClassification: ShotClassification
): AdvancedFeedback {
  const backendShotType = shotClassification.predicted_shot || shotClassification.shotType;
  const mappedShotType = SHOT_TYPE_MAPPING[backendShotType] || 'Drive';
  const optimalAngles = OPTIMAL_ANGLES[mappedShotType as keyof typeof OPTIMAL_ANGLES];
  
  if (!optimalAngles) {
    return generateGenericFeedback(angleAnalysis);
  }

  const improvements: EnhancedImprovement[] = [];
  const strengths: AdvancedFeedback['strengths'] = [];

  // Analyze each joint angle
  analyzeJointAngle('knees', angleAnalysis.kneeAngle.left, optimalAngles.knees, improvements, strengths, mappedShotType);
  analyzeJointAngle('elbows', angleAnalysis.elbowAngle.left, optimalAngles.elbows, improvements, strengths, mappedShotType);
  analyzeJointAngle('back', angleAnalysis.backAngle, optimalAngles.backAngle, improvements, strengths, mappedShotType);
  analyzeJointAngle('shoulders', angleAnalysis.shoulderAlignment, optimalAngles.shoulders, improvements, strengths, mappedShotType);

  // Sort improvements by priority and impact
  improvements.sort((a, b) => {
    const priorityOrder = { 'High': 3, 'Medium': 2, 'Low': 1 };
    return priorityOrder[b.priority] - priorityOrder[a.priority];
  });

  // Generate practice recommendations
  const practiceRecommendations = generatePracticeRecommendations(improvements, mappedShotType);

  // Generate biomechanical insight
  const biomechanicalInsight = generateBiomechanicalInsight(improvements, mappedShotType);

  // Generate overall assessment
  const overallAssessment = generateOverallAssessment(improvements, strengths, `${backendShotType} (${mappedShotType} technique)`);

  return {
    overallAssessment,
    improvements,
    strengths,
    practiceRecommendations,
    biomechanicalInsight
  };
}

function analyzeJointAngle(
  jointName: string,
  currentAngle: number,
  optimal: { optimal: number; range: [number, number]; description: string },
  improvements: EnhancedImprovement[],
  strengths: AdvancedFeedback['strengths'],
  shotType: string
) {
  const difference = Math.abs(currentAngle - optimal.optimal);
  const isInRange = currentAngle >= optimal.range[0] && currentAngle <= optimal.range[1];
  
  if (isInRange) {
    // Add to strengths
    strengths.push({
      aspect: `${jointName.charAt(0).toUpperCase() + jointName.slice(1)} Position`,
      description: `Your ${jointName} angle of ${currentAngle}° is within the optimal range (${optimal.range[0]}-${optimal.range[1]}°)`,
      maintain: `Continue maintaining this ${optimal.description} for consistent technique`
    });
  } else {
    // Add to improvements
    const priority = difference > 20 ? 'High' : difference > 10 ? 'Medium' : 'Low';
    const direction = currentAngle > optimal.optimal ? 'decrease' : 'increase';
    const adjustmentAmount = Math.abs(currentAngle - optimal.optimal);
    
    improvements.push({
      category: 'Joint Angle',
      priority,
      currentValue: currentAngle,
      optimalValue: optimal.optimal,
      difference: adjustmentAmount,
      improvement: `${direction.charAt(0).toUpperCase() + direction.slice(1)} your ${jointName} angle by ${adjustmentAmount.toFixed(1)}° (from ${currentAngle}° to ${optimal.optimal}°)`,
      explanation: getJointAngleExplanation(jointName, direction, adjustmentAmount, shotType),
      progressiveSteps: generateProgressiveSteps(jointName, currentAngle, optimal.optimal, shotType),
      impact: getImpactDescription(jointName, adjustmentAmount, shotType),
      measurement: `Target: ${optimal.optimal}° (±${Math.abs(optimal.range[1] - optimal.optimal)}°)`
    });
  }
}

function getJointAngleExplanation(jointName: string, direction: string, amount: number, shotType: string): string {
  const explanations = {
    knees: {
      increase: `Bending your knees more will lower your center of gravity, providing better balance and stability for the ${shotType}. This creates a more athletic position and allows for better weight transfer.`,
      decrease: `Straightening your knees will help you maintain proper height in your stance and improve your ability to transfer weight effectively through the shot.`
    },
    elbows: {
      increase: `Bending your elbows more will give you better bat control and allow for quicker acceleration through the ball. This creates a more compact, powerful swing.`,
      decrease: `Extending your elbows more will increase your reach and bat speed through the contact zone, essential for timing the ${shotType} correctly.`
    },
    back: {
      increase: `Leaning forward more will help you get over the ball and maintain better balance during the ${shotType}. This also helps with ball striking and keeping the shot along the ground.`,
      decrease: `Standing more upright will give you better balance and allow for more natural swing mechanics in the ${shotType}.`
    },
    shoulders: {
      increase: `Rotating your shoulders more will generate additional power and help you complete the swing fully. This rotation is crucial for power generation in the ${shotType}.`,
      decrease: `Keeping your shoulders more square will help with accuracy and control in the ${shotType}, reducing the chance of mistiming.`
    }
  };

  return explanations[jointName as keyof typeof explanations]?.[direction as keyof typeof explanations[keyof typeof explanations]] || 
         `Adjusting your ${jointName} angle will improve your technique for the ${shotType}.`;
}

function generateProgressiveSteps(jointName: string, current: number, optimal: number, shotType: string): string[] {
  const totalAdjustment = Math.abs(current - optimal);
  const step1 = totalAdjustment * 0.3;
  const step2 = totalAdjustment * 0.6;
  const step3 = totalAdjustment;
  
  const direction = current > optimal ? 'reduce' : 'increase';
  const targetStep1 = current > optimal ? current - step1 : current + step1;
  const targetStep2 = current > optimal ? current - step2 : current + step2;
  
  return [
    `Week 1-2: Start by ${direction}ing ${jointName} angle to ${targetStep1.toFixed(1)}° during shadow practice`,
    `Week 3-4: Progress to ${targetStep2.toFixed(1)}° while using soft tosses or throw downs`,
    `Week 5-6: Achieve target ${optimal}° during live bowling practice with focus on ${shotType}`,
    `Ongoing: Maintain optimal angle through regular technique checkups and video analysis`
  ];
}

function getImpactDescription(jointName: string, adjustmentAmount: number, shotType: string): string {
  const severity = adjustmentAmount > 15 ? 'significant' : adjustmentAmount > 8 ? 'moderate' : 'minor';
  
  const impacts = {
    knees: `${severity} improvement in balance, stability, and power transfer`,
    elbows: `${severity} improvement in bat speed, control, and timing`,
    back: `${severity} improvement in posture, balance, and ball striking`,
    shoulders: `${severity} improvement in power generation and follow-through`
  };
  
  return impacts[jointName as keyof typeof impacts] || `${severity} improvement in overall technique`;
}

function generatePracticeRecommendations(improvements: EnhancedImprovement[], shotType: string) {
  const recommendations = [];
  
  if (improvements.some(i => i.category === 'Joint Angle')) {
    recommendations.push({
      drill: 'Mirror Work with Angle Feedback',
      focus: 'Practice your stance and shot preparation in front of a mirror, focusing on achieving optimal joint angles',
      progression: 'Start with static positions, then add slow-motion swing, finally full-speed practice'
    });
  }
  
  if (improvements.length >= 2) {
    recommendations.push({
      drill: 'Progressive Technique Building',
      focus: `Work on one joint angle adjustment at a time, starting with the highest priority improvement for ${shotType}`,
      progression: 'Master each adjustment before combining them into your full technique'
    });
  }
  
  recommendations.push({
    drill: `${shotType} Specific Drills`,
    focus: 'Practice the specific shot with emphasis on corrected body positioning',
    progression: 'Start with stationary ball, progress to slow bowling, then match pace'
  });
  
  return recommendations;
}

function generateBiomechanicalInsight(improvements: EnhancedImprovement[], shotType: string): string {
  if (improvements.length === 0) {
    return `Your technique shows excellent biomechanical efficiency for the ${shotType}. The kinetic chain is functioning well, allowing optimal energy transfer from ground to ball.`;
  }
  
  const jointIssues = improvements.map(i => i.improvement.toLowerCase()).join(', ');
  
  return `For optimal ${shotType} execution, the kinetic chain requires adjustments in ${jointIssues}. These corrections will improve energy transfer efficiency by approximately ${15 + (improvements.length * 8)}%, leading to better power generation, timing, and control. Focus on sequential muscle activation from ground up through legs, core, shoulders, and arms.`;
}

function generateOverallAssessment(improvements: EnhancedImprovement[], strengths: AdvancedFeedback['strengths'], shotType: string): string {
  const strengthCount = strengths.length;
  const improvementCount = improvements.length;
  
  if (strengthCount > improvementCount) {
    return `Excellent ${shotType} technique! You're demonstrating ${strengthCount} key strengths with only ${improvementCount} areas for minor adjustment. Focus on the specific joint angle refinements below to achieve elite-level technique.`;
  } else if (improvementCount > strengthCount * 2) {
    return `Your ${shotType} shows potential with room for significant improvement. Focus on the ${improvementCount} technique adjustments below, starting with high-priority items. With dedicated practice, you can achieve substantial improvement in 4-6 weeks.`;
  } else {
    return `Good foundation for your ${shotType}! You have ${strengthCount} solid technique elements and ${improvementCount} specific areas to refine. The improvements below will help you achieve more consistent and powerful shot execution.`;
  }
}

function generateGenericFeedback(angleAnalysis: AngleAnalysis): AdvancedFeedback {
  // Fallback for unknown shot types
  return {
    overallAssessment: 'Your batting technique has been analyzed. Focus on the specific improvements below.',
    improvements: [{
      category: 'Technique',
      priority: 'Medium',
      currentValue: 0,
      optimalValue: 0,
      difference: 0,
      improvement: 'Continue working on fundamental batting positions and shot selection',
      explanation: 'Consistent practice with correct technique will lead to gradual improvement',
      progressiveSteps: [
        'Focus on basic stance and grip',
        'Practice shot-specific movements',
        'Work with a coach for personalized feedback'
      ],
      impact: 'Gradual improvement in overall batting performance',
      measurement: 'Track progress through regular analysis sessions'
    }],
    strengths: [],
    practiceRecommendations: [{
      drill: 'Fundamental Practice',
      focus: 'Work on basic batting skills',
      progression: 'Build complexity gradually'
    }],
    biomechanicalInsight: 'Continue practicing to develop better muscle memory and technique.'
  };
}

// Export for use in components
export { OPTIMAL_ANGLES };