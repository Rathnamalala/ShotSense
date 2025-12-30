import { useState } from 'react';
import { PoseData } from '../../types';

interface PoseOverlayProps {
  imageUrl: string;
  poseData: PoseData;
  showLabels?: boolean;
  onPointClick?: (pointName: string) => void;
  selectedPoint?: string | null;
  className?: string;
}

// Key cricket batting pose points
const CRICKET_POSE_POINTS = {
  // Head and face
  nose: { label: 'Head Position', color: '#dc2626', size: 6 },
  leftEye: { label: 'Left Eye', color: '#dc2626', size: 4 },
  rightEye: { label: 'Right Eye', color: '#dc2626', size: 4 },
  
  // Upper body
  leftShoulder: { label: 'Left Shoulder', color: '#2563eb', size: 6 },
  rightShoulder: { label: 'Right Shoulder', color: '#2563eb', size: 6 },
  leftElbow: { label: 'Left Elbow', color: '#16a34a', size: 5 },
  rightElbow: { label: 'Right Elbow', color: '#16a34a', size: 5 },
  leftWrist: { label: 'Left Wrist', color: '#ca8a04', size: 5 },
  rightWrist: { label: 'Right Wrist', color: '#ca8a04', size: 5 },
  
  // Core
  leftHip: { label: 'Left Hip', color: '#7c3aed', size: 6 },
  rightHip: { label: 'Right Hip', color: '#7c3aed', size: 6 },
  
  // Lower body
  leftKnee: { label: 'Left Knee', color: '#db2777', size: 5 },
  rightKnee: { label: 'Right Knee', color: '#db2777', size: 5 },
  leftAnkle: { label: 'Left Foot', color: '#ea580c', size: 5 },
  rightAnkle: { label: 'Right Foot', color: '#ea580c', size: 5 },
};

// Skeleton connections for cricket batting stance
const CRICKET_CONNECTIONS = [
  // Head to shoulders
  ['nose', 'leftShoulder'],
  ['nose', 'rightShoulder'],
  
  // Shoulder line
  ['leftShoulder', 'rightShoulder'],
  
  // Arms
  ['leftShoulder', 'leftElbow'],
  ['leftElbow', 'leftWrist'],
  ['rightShoulder', 'rightElbow'],
  ['rightElbow', 'rightWrist'],
  
  // Torso
  ['leftShoulder', 'leftHip'],
  ['rightShoulder', 'rightHip'],
  ['leftHip', 'rightHip'],
  
  // Legs
  ['leftHip', 'leftKnee'],
  ['leftKnee', 'leftAnkle'],
  ['rightHip', 'rightKnee'],
  ['rightKnee', 'rightAnkle'],
];

const PoseOverlay = ({
  imageUrl,
  poseData,
  showLabels = true,
  onPointClick,
  selectedPoint,
  className = ''
}: PoseOverlayProps) => {
  const [imageLoaded, setImageLoaded] = useState(false);
  const [imageDimensions, setImageDimensions] = useState({ width: 0, height: 0 });
  const [hoverPoint, setHoverPoint] = useState<string | null>(null);

  const handleImageLoad = (e: React.SyntheticEvent<HTMLImageElement>) => {
    const img = e.currentTarget;
    setImageDimensions({ width: img.naturalWidth, height: img.naturalHeight });
    setImageLoaded(true);
  };

  const getPointPosition = (pointName: string) => {
    const point = poseData.keypoints?.[pointName];
    if (!point || !imageLoaded) return null;

    // Convert normalized coordinates to pixel coordinates
    const x = point.x * imageDimensions.width;
    const y = point.y * imageDimensions.height;
    
    return { x, y, confidence: point.confidence };
  };

  const renderSkeletonLine = (from: string, to: string, index: number) => {
    const fromPos = getPointPosition(from);
    const toPos = getPointPosition(to);
    
    if (!fromPos || !toPos || fromPos.confidence < 0.5 || toPos.confidence < 0.5) {
      return null;
    }

    const opacity = Math.min(fromPos.confidence, toPos.confidence);
    
    return (
      <line
        key={`line-${index}`}
        x1={fromPos.x}
        y1={fromPos.y}
        x2={toPos.x}
        y2={toPos.y}
        stroke="rgba(45, 90, 45, 0.6)"
        strokeWidth="2"
        opacity={opacity}
        className="transition-opacity duration-200"
      />
    );
  };

  const renderPosePoint = (pointName: string) => {
    const position = getPointPosition(pointName);
    const pointConfig = CRICKET_POSE_POINTS[pointName as keyof typeof CRICKET_POSE_POINTS];
    
    if (!position || !pointConfig || position.confidence < 0.3) {
      return null;
    }

    const isSelected = selectedPoint === pointName;
    const isHovered = hoverPoint === pointName;
    const size = pointConfig.size * (isSelected || isHovered ? 1.5 : 1);
    const opacity = position.confidence;

    return (
      <g key={pointName}>
        {/* Point circle */}
        <circle
          cx={position.x}
          cy={position.y}
          r={size}
          fill={pointConfig.color}
          stroke="white"
          strokeWidth="2"
          opacity={opacity}
          className={`transition-all duration-200 ${onPointClick ? 'cursor-pointer hover:scale-110' : ''}`}
          onClick={() => onPointClick?.(pointName)}
          onMouseEnter={() => setHoverPoint(pointName)}
          onMouseLeave={() => setHoverPoint(null)}
        />
        
        {/* Confidence indicator */}
        <circle
          cx={position.x}
          cy={position.y}
          r={size + 3}
          fill="none"
          stroke={pointConfig.color}
          strokeWidth="1"
          opacity={opacity * 0.3}
          className="animate-pulse"
        />
        
        {/* Label */}
        {showLabels && (isSelected || isHovered) && (
          <g>
            <rect
              x={position.x + size + 5}
              y={position.y - 10}
              width={pointConfig.label.length * 6 + 10}
              height="20"
              fill="rgba(0, 0, 0, 0.8)"
              rx="3"
            />
            <text
              x={position.x + size + 10}
              y={position.y + 4}
              fill="white"
              fontSize="12"
              fontWeight="500"
            >
              {pointConfig.label}
            </text>
          </g>
        )}
      </g>
    );
  };

  if (!poseData.keypoints) {
    return (
      <div className={`relative ${className}`}>
        <img
          src={imageUrl}
          alt="Cricket batting analysis"
          className="w-full h-auto"
          onLoad={handleImageLoad}
        />
        <div className="absolute inset-0 flex items-center justify-center bg-black bg-opacity-50 text-white">
          <p>No pose data available</p>
        </div>
      </div>
    );
  }

  return (
    <div className={`relative ${className}`}>
      <img
        src={imageUrl}
        alt="Cricket batting analysis"
        className="w-full h-auto"
        onLoad={handleImageLoad}
      />
      
      {imageLoaded && (
        <svg
          className="absolute inset-0 w-full h-full"
          viewBox={`0 0 ${imageDimensions.width} ${imageDimensions.height}`}
          preserveAspectRatio="xMidYMid meet"
        >
          {/* Render skeleton lines first (behind points) */}
          {CRICKET_CONNECTIONS.map((connection, index) =>
            renderSkeletonLine(connection[0], connection[1], index)
          )}
          
          {/* Render pose points */}
          {Object.keys(CRICKET_POSE_POINTS).map(renderPosePoint)}
        </svg>
      )}

      {/* Pose confidence indicator */}
      {poseData.confidence && (
        <div className="absolute top-4 right-4 bg-black bg-opacity-75 text-white px-3 py-1 rounded-full text-sm">
          <span className="mr-2">🎯</span>
          Pose Confidence: {Math.round(poseData.confidence * 100)}%
        </div>
      )}

      {/* Legend */}
      <div className="absolute bottom-4 left-4 bg-white bg-opacity-90 rounded-lg p-3 text-xs">
        <h4 className="font-semibold mb-2 text-cricket-primary">Key Points</h4>
        <div className="grid grid-cols-2 gap-1">
          <div className="flex items-center">
            <div className="w-3 h-3 rounded-full bg-red-500 mr-2"></div>
            <span>Head</span>
          </div>
          <div className="flex items-center">
            <div className="w-3 h-3 rounded-full bg-blue-600 mr-2"></div>
            <span>Shoulders</span>
          </div>
          <div className="flex items-center">
            <div className="w-3 h-3 rounded-full bg-green-600 mr-2"></div>
            <span>Arms</span>
          </div>
          <div className="flex items-center">
            <div className="w-3 h-3 rounded-full bg-purple-600 mr-2"></div>
            <span>Hips</span>
          </div>
        </div>
      </div>
    </div>
  );
};

export default PoseOverlay;