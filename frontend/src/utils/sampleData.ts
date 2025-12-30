import { AngleAnalysis, ShotClassification } from '../types';

// Sample data for testing the advanced feedback system
// This simulates what the backend might return with joint angle analysis

export const sampleAngleAnalysis: AngleAnalysis = {
  batAngle: 45,
  elbowAngle: { left: 105, right: 110 },
  kneeAngle: { left: 50, right: 48 },
  backAngle: 82,
  shoulderAlignment: 85
};

export const samplePullShotClassification: ShotClassification = {
  shotType: 'Pull Shot',
  confidence: 0.89,
  technique: 'Good',
  difficulty: 'Hard'
};

export const sampleDriveClassification: ShotClassification = {
  shotType: 'Drive',
  confidence: 0.92,
  technique: 'Excellent',
  difficulty: 'Medium'
};

// Function to add sample angle analysis to existing analysis data
export function addSampleAngleData(analysis: any, shotType: string = 'Pull Shot') {
  return {
    ...analysis,
    angleAnalysis: sampleAngleAnalysis,
    shot_classification: shotType === 'Pull Shot' ? samplePullShotClassification : sampleDriveClassification
  };
}