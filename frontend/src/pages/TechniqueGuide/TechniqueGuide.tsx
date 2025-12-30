import { useState } from 'react';
import { MobileHeader, ResponsiveContainer } from '../../components/Layout';
import { useResponsive } from '../../hooks/useResponsive';
import { getShotTypeIcon } from '../../utils';

type ShotType = 'Pull Shot' | 'Drive' | 'Leg Glance' | 'Sweep Shot';

interface ShotTechnique {
  name: string;
  icon: string;
  difficulty: string;
  power: string;
  direction: string;
  description: string;
  detailedDescription: string;
  keyPhases: {
    preparation: string[];
    execution: string[];
    followThrough: string[];
  };
  bodyPosition: {
    stance: { description: string; details: string };
    footwork: { description: string; details: string };
    shoulders: { description: string; details: string };
    head: { description: string; details: string };
    arms: { description: string; details: string };
    weight: { description: string; details: string };
  };
  jointAngles: {
    knees: { angle: string; description: string; importance: string };
    elbows: { angle: string; description: string; importance: string };
    wrists: { angle: string; description: string; importance: string };
    hips: { angle: string; description: string; importance: string };
    ankles: { angle: string; description: string; importance: string };
  };
  biomechanics: {
    energyTransfer: string;
    muscleActivation: string[];
    timing: string;
  };
  commonMistakes: {
    mistake: string;
    consequence: string;
    correction: string;
  }[];
  practiceProgression: {
    beginner: string[];
    intermediate: string[];
    advanced: string[];
  };
  mentalAspects: string[];
  matchSituations: string[];
}

const shotTechniques: Record<string, ShotTechnique> = {
  'Pull Shot': {
    name: 'Pull Shot',
    icon: '💪',
    difficulty: 'Hard',
    power: 'Aggressive',
    direction: 'Square/Mid-wicket',
    description: 'A cross-batted attacking shot played to short-pitched deliveries around chest to shoulder height.',
    detailedDescription: 'The pull shot is one of cricket\'s most aggressive and visually spectacular shots. It requires excellent hand-eye coordination, perfect timing, and precise body positioning. This shot transforms a potentially dangerous short delivery into a scoring opportunity by using the bowler\'s pace and redirecting it through the leg side.',
    keyPhases: {
      preparation: [
        'Early recognition of short-pitched delivery (within first 0.3 seconds)',
        'Immediate weight shift to back foot while maintaining balance',
        'Positioning body to be side-on to the delivery',
        'Eyes tracking the ball from bowler\'s hand to contact point',
        'Mental commitment to playing the shot aggressively'
      ],
      execution: [
        'Explosive transfer of weight from back foot through the shot',
        'Hip and shoulder rotation generating maximum power',
        'Bat speed acceleration through horizontal plane',
        'Perfect timing to meet ball at optimal contact point',
        'Strong top-hand control to direct ball placement'
      ],
      followThrough: [
        'Complete rotation of hips and shoulders',
        'High finish with bat continuing in arc',
        'Balanced recovery position',
        'Eyes following ball trajectory',
        'Ready to run or play next delivery'
      ]
    },
    bodyPosition: {
      stance: { 
        description: 'Balanced athletic position with slight opening toward leg side',
        details: 'Feet shoulder-width apart, weight evenly distributed initially. Right foot (for right-handed batsman) positioned parallel to crease, left foot angled at 30-45° toward leg side. Body coiled and ready to explode into action.'
      },
      footwork: { 
        description: 'Quick decisive movement back and across toward off-stump',
        details: 'Back foot moves 12-18 inches back and 6-8 inches across toward off-stump. This creates the perfect platform for weight transfer and allows optimal positioning relative to ball trajectory. Front foot may lift slightly for balance.'
      },
      shoulders: { 
        description: 'Open chest position rotating powerfully through the shot',
        details: 'Shoulders start square to bowler, then rotate 60-90° through the shot. Left shoulder (for right-handed) dips slightly while right shoulder drives through, creating the whip-like action essential for power generation.'
      },
      head: { 
        description: 'Perfectly still head with eyes tracking ball continuously',
        details: 'Head remains level throughout the shot, acting as the central balance point. Eyes must track ball from bowler\'s hand to bat contact. Any head movement disrupts timing and balance.'
      },
      arms: { 
        description: 'Strong coordinated arm action with top-hand dominance',
        details: 'Arms work in perfect synchronization. Top hand (left for right-handed) controls direction and power, while bottom hand provides support and helps with follow-through. Elbows stay relatively close to body during initial movement.'
      },
      weight: { 
        description: 'Dynamic transfer from balanced to back-foot dominated',
        details: 'Initial 50:50 weight distribution shifts to 70:30 favoring back foot during preparation, then explosively transfers through the shot with momentum carrying toward leg side.'
      }
    },
    jointAngles: {
      knees: { 
        angle: '25-45° flexion (back knee 35-45°, front knee 15-25°)',
        description: 'Back knee more bent to lower center of gravity and create stable base',
        importance: 'Proper knee flexion provides the foundation for balance and power transfer. Too straight reduces stability; too bent limits mobility and power generation.'
      },
      elbows: { 
        angle: '90-130° at preparation, extending to 140-160° at contact',
        description: 'Elbows start bent for quick bat lift, extend through contact for maximum reach',
        importance: 'Elbow position directly affects bat speed and control. Proper extension ensures optimal contact point and maximum power transfer to ball.'
      },
      wrists: { 
        angle: '15-25° extension at contact, then 45-60° flexion on follow-through',
        description: 'Wrists cock back during preparation, snap through at contact, then roll over to control ball direction',
        importance: 'Wrist action is crucial for controlling ball flight. Proper wrist roll keeps ball down and prevents catching opportunities.'
      },
      hips: { 
        angle: '45-75° rotation from initial position',
        description: 'Hips provide the driving force, rotating explosively from back foot to front',
        importance: 'Hip rotation generates the majority of power in the pull shot. Insufficient rotation reduces power; excessive rotation affects balance.'
      },
      ankles: { 
        angle: '10-20° dorsiflexion on back foot, neutral on front foot',
        description: 'Back ankle flexed to maintain balance and prepare for weight transfer',
        importance: 'Ankle position affects overall stability and ability to transfer weight effectively through the shot.'
      }
    },
    biomechanics: {
      energyTransfer: 'Kinetic energy flows from ground through legs, hips, torso, shoulders, arms to bat. The sequential activation of body segments creates a whip-like effect, with each segment accelerating the next, culminating in maximum bat speed at contact.',
      muscleActivation: [
        'Quadriceps and glutes for weight transfer and stability',
        'Core muscles for rotational power and balance',
        'Latissimus dorsi and pectorals for arm acceleration',
        'Forearm flexors and extensors for wrist control',
        'Rhomboids and rear deltoids for follow-through control'
      ],
      timing: 'Contact should occur when ball is level with chest/shoulder height, approximately 18-24 inches in front of front pad. Timing window is approximately 0.05 seconds for optimal contact.'
    },
    commonMistakes: [
      {
        mistake: 'Playing too early before ball reaches optimal height',
        consequence: 'Results in top edge, catch to wicket-keeper or slips',
        correction: 'Practice patience, wait for ball to reach shoulder/chest height before committing to shot'
      },
      {
        mistake: 'Inadequate weight transfer to back foot',
        consequence: 'Loss of power, poor balance, inability to control shot direction',
        correction: 'Focus on decisive backward movement, practice weight transfer drills'
      },
      {
        mistake: 'Head movement during shot execution',
        consequence: 'Poor timing, mishit shots, loss of balance',
        correction: 'Practice keeping head perfectly still, use mirror work to develop muscle memory'
      }
    ],
    practiceProgression: {
      beginner: [
        'Practice correct stance and grip with stationary ball',
        'Shadow practice the complete pull shot movement slowly',
        'Use tennis ball drop feeds from partner at correct height',
        'Focus on balance and basic body positioning'
      ],
      intermediate: [
        'Use short-pitched bowling machine at medium pace',
        'Practice against live bowling with specific field settings',
        'Work on placement to different areas (square leg, mid-wicket, fine leg)',
        'Develop ability to pull balls of varying heights and paces'
      ],
      advanced: [
        'Practice against express pace bowling (85+ mph)',
        'Master variations (rolled wrists, controlled pull, upper cut)',
        'Develop ability to pull yorkers and slower short balls',
        'Practice under pressure in match simulation'
      ]
    },
    mentalAspects: [
      'Commitment and confidence to play aggressive shot',
      'Quick decision-making based on ball length and line',
      'Mental preparation for short-pitched bowling',
      'Managing fear factor associated with short bowling'
    ],
    matchSituations: [
      'Countering short-pitched bowling strategy',
      'Scoring quickly in powerplay overs',
      'Putting pressure back on fast bowlers',
      'Rotating strike when field is set for defensive batting'
    ]
  },
  'Drive': {
    name: 'Drive',
    icon: '🏏',
    difficulty: 'Medium',
    power: 'Moderate to Strong',
    direction: 'Straight/Off-side',
    description: 'A classical front-foot shot played to full-length deliveries with elegant timing.',
    detailedDescription: 'The drive is the most classical and aesthetically pleasing shot in cricket. It epitomizes perfect batting technique with its emphasis on timing, balance, and elegance over raw power.',
    keyPhases: {
      preparation: ['Early assessment of ball length', 'Forward movement to pitch of ball', 'Balanced setup'],
      execution: ['Perfect timing at contact', 'Full bat swing', 'Weight transfer'],
      followThrough: ['Complete follow-through', 'Balanced finish', 'Watch ball placement']
    },
    bodyPosition: {
      stance: { description: 'Balanced side-on position', details: 'Feet positioned for forward movement, weight ready to transfer.' },
      footwork: { description: 'Forward stride to pitch', details: 'Large stride forward to meet ball at optimal contact point.' },
      shoulders: { description: 'Square rotation', details: 'Shoulders work in sync with bat swing for maximum power transfer.' },
      head: { description: 'Still over ball', details: 'Head position crucial for timing and balance throughout shot.' },
      arms: { description: 'Full extension', details: 'Arms extend fully through ball for maximum bat speed.' },
      weight: { description: 'Forward transfer', details: 'Weight moves from back to front foot through execution.' }
    },
    jointAngles: {
      knees: { angle: '10-30° front knee bend', description: 'Front knee bent to absorb forward momentum', importance: 'Provides stable base for shot execution' },
      elbows: { angle: '120-160° at contact', description: 'Full extension through contact', importance: 'Maximizes bat speed and reach' },
      wrists: { angle: 'Firm through contact', description: 'Wrists provide final acceleration', importance: 'Controls ball direction and power' },
      hips: { angle: '30-45° rotation', description: 'Hip rotation drives power', importance: 'Generates core power for shot' },
      ankles: { angle: 'Flexible positioning', description: 'Ankles adjust for balance', importance: 'Maintains stability during weight transfer' }
    },
    biomechanics: {
      energyTransfer: 'Power flows from ground up through kinetic chain',
      muscleActivation: ['Leg muscles for stability', 'Core for rotation', 'Arms for bat speed'],
      timing: 'Contact when ball is at fullest point of trajectory'
    },
    commonMistakes: [
      { mistake: 'Not reaching pitch of ball', consequence: 'Poor contact, edges', correction: 'Practice forward movement drills' },
      { mistake: 'Head movement', consequence: 'Timing issues', correction: 'Keep head still throughout shot' }
    ],
    practiceProgression: {
      beginner: ['Shadow practice', 'Stationary ball work', 'Basic footwork'],
      intermediate: ['Moving ball practice', 'Placement work', 'Match situations'],
      advanced: ['Variation practice', 'Pressure situations', 'Field manipulation']
    },
    mentalAspects: ['Patience for right ball', 'Timing over power', 'Shot selection'],
    matchSituations: ['Building innings', 'Rotating strike', 'Pressure release']
  },
  'Leg Glance': {
    name: 'Leg Glance',
    icon: '🦵',
    difficulty: 'Medium',
    power: 'Moderate',
    direction: 'Leg-side/Fine leg',
    description: 'A delicate deflection shot using wrists to guide ball leg-side.',
    detailedDescription: 'The leg glance is a subtle art requiring exceptional wrist work and timing.',
    keyPhases: {
      preparation: ['Wait for ball', 'Balanced position', 'Soft hands ready'],
      execution: ['Wrist guidance', 'Perfect timing', 'Controlled deflection'],
      followThrough: ['Soft finish', 'Balanced recovery', 'Ready for next ball']
    },
    bodyPosition: {
      stance: { description: 'Slightly closed stance', details: 'Body angled to facilitate leg-side shot.' },
      footwork: { description: 'Minimal movement', details: 'Small adjustments for perfect positioning.' },
      shoulders: { description: 'Slight opening', details: 'Allows natural swing toward leg side.' },
      head: { description: 'Still and focused', details: 'Perfect head position for timing.' },
      arms: { description: 'Soft and flexible', details: 'Arms allow wrist work to dominate.' },
      weight: { description: 'Balanced distribution', details: 'Even weight for controlled shot.' }
    },
    jointAngles: {
      knees: { angle: '15-25° balanced bend', description: 'Slight bend for stability', importance: 'Provides stable platform' },
      elbows: { angle: '120-140° relaxed', description: 'Relaxed elbow position', importance: 'Allows wrist freedom' },
      wrists: { angle: 'Active 30-45° flexion', description: 'Wrists do most of the work', importance: 'Primary power and direction source' },
      hips: { angle: 'Minimal rotation', description: 'Hips stay relatively square', importance: 'Maintains balance and control' },
      ankles: { angle: 'Stable positioning', description: 'Ankles provide base', importance: 'Foundation for balanced shot' }
    },
    biomechanics: {
      energyTransfer: 'Minimal power generation, using ball pace',
      muscleActivation: ['Forearm muscles', 'Wrist flexors', 'Core stability'],
      timing: 'Contact when ball is adjacent to body'
    },
    commonMistakes: [
      { mistake: 'Playing too hard', consequence: 'Loss of control', correction: 'Focus on soft hands' },
      { mistake: 'Poor wrist work', consequence: 'Incorrect direction', correction: 'Practice wrist exercises' }
    ],
    practiceProgression: {
      beginner: ['Wrist work drills', 'Soft tosses', 'Wall practice'],
      intermediate: ['Moving ball work', 'Different angles', 'Pace variation'],
      advanced: ['Match pressure', 'Field placement', 'Situation specific']
    },
    mentalAspects: ['Patience', 'Soft touch', 'Ball watching'],
    matchSituations: ['Rotating strike', 'Risk-free scoring', 'Building partnerships']
  },
  'Sweep Shot': {
    name: 'Sweep Shot',
    icon: '🧹',
    difficulty: 'Hard',
    power: 'Moderate',
    direction: 'Square leg/Fine leg',
    description: 'A cross-batted shot played on one knee to spinning deliveries.',
    detailedDescription: 'The sweep shot is a specialist technique primarily used against spin bowling.',
    keyPhases: {
      preparation: ['Read the spin', 'Get to pitch', 'Drop to knee'],
      execution: ['Horizontal bat swing', 'Keep ball down', 'Use ball pace'],
      followThrough: ['Complete swing', 'Balanced recovery', 'Quick to feet']
    },
    bodyPosition: {
      stance: { description: 'Dynamic transition', details: 'From balanced to kneeling position.' },
      footwork: { description: 'Forward then kneel', details: 'Big stride forward, back knee drops.' },
      shoulders: { description: 'Open to square leg', details: 'Shoulders rotate toward target area.' },
      head: { description: 'Down over ball', details: 'Head position crucial for keeping shot down.' },
      arms: { description: 'Extended horizontal', details: 'Arms create horizontal arc through ball.' },
      weight: { description: 'Forward on knee', details: 'Weight committed forward throughout shot.' }
    },
    jointAngles: {
      knees: { angle: '90° back knee down', description: 'Back knee touches ground', importance: 'Provides stable base for horizontal swing' },
      elbows: { angle: '110-130° extended', description: 'Arms extend through shot', importance: 'Creates wide arc for timing' },
      wrists: { angle: 'Firm through contact', description: 'Wrists control direction', importance: 'Keeps ball along ground' },
      hips: { angle: '45-60° open', description: 'Hips rotate toward leg side', importance: 'Facilitates horizontal bat swing' },
      ankles: { angle: 'Front foot firm', description: 'Front ankle provides foundation', importance: 'Stability during dynamic movement' }
    },
    biomechanics: {
      energyTransfer: 'Rotational power from core and shoulders',
      muscleActivation: ['Core rotators', 'Shoulder girdle', 'Leg stabilizers'],
      timing: 'Contact when ball bounces at optimal height'
    },
    commonMistakes: [
      { mistake: 'Not getting to pitch', consequence: 'Top edge, catches', correction: 'Improve footwork to pitch' },
      { mistake: 'Head falling away', consequence: 'Ball goes up', correction: 'Keep head over ball' }
    ],
    practiceProgression: {
      beginner: ['Stationary ball sweeps', 'Balance work', 'Basic positioning'],
      intermediate: ['Spin bowling practice', 'Placement work', 'Different lengths'],
      advanced: ['Match situations', 'Field manipulation', 'Reverse sweep variations']
    },
    mentalAspects: ['Shot selection', 'Commitment', 'Reading spin'],
    matchSituations: ['Scoring against spin', 'Changing momentum', 'Field manipulation']
  }
};

const TechniqueGuide = () => {
  const { isMobile } = useResponsive();
  const [selectedShot, setSelectedShot] = useState<ShotType>('Pull Shot');
  const [activeTab, setActiveTab] = useState<'overview' | 'technique' | 'biomechanics' | 'practice' | 'mental'>('overview');

  const shotTypes: ShotType[] = ['Pull Shot', 'Drive', 'Leg Glance', 'Sweep Shot'];
  const currentShot = shotTechniques[selectedShot];

  return (
    <div className="min-h-screen bg-gray-50">
      {/* Mobile Header */}
      <MobileHeader />
      
      {/* Desktop Header */}
      <div className="hidden lg:block bg-white border-b border-gray-200">
        <ResponsiveContainer>
          <div className="py-6">
            <div className="flex items-center justify-between">
              <div>
                <h1 className="text-2xl lg:text-3xl font-bold text-gray-900">
                  Cricket Technique Guide 📚
                </h1>
                <p className="mt-1 text-sm lg:text-base text-gray-600">
                  Master perfect batting technique with detailed guidance and precise body positioning
                </p>
              </div>
            </div>
          </div>
        </ResponsiveContainer>
      </div>

      {/* Main Content */}
      <ResponsiveContainer className="py-4 lg:py-8">
        {/* Quick Navigation Cards */}
        <div className="grid grid-cols-1 md:grid-cols-3 gap-6 mb-8">
          <div className="bg-gradient-to-br from-blue-500 to-blue-600 text-white p-6 rounded-xl">
            <div className="text-3xl mb-3">🎯</div>
            <h3 className="text-lg font-bold mb-2">Learn Technique</h3>
            <p className="text-blue-100 text-sm">Master proper form and body positioning</p>
          </div>
          <div className="bg-gradient-to-br from-green-500 to-green-600 text-white p-6 rounded-xl">
            <div className="text-3xl mb-3">📐</div>
            <h3 className="text-lg font-bold mb-2">Joint Angles</h3>
            <p className="text-green-100 text-sm">Understand precise biomechanics</p>
          </div>
          <div className="bg-gradient-to-br from-purple-500 to-purple-600 text-white p-6 rounded-xl">
            <div className="text-3xl mb-3">🏆</div>
            <h3 className="text-lg font-bold mb-2">Practice Guide</h3>
            <p className="text-purple-100 text-sm">Progressive training methods</p>
          </div>
        </div>

        {/* Shot Selection */}
        <div className="bg-white rounded-xl p-6 shadow-sm border border-gray-200 mb-6">
          <div className="text-center mb-6">
            <h2 className="text-2xl font-bold text-gray-900 mb-2">Choose Your Shot</h2>
            <p className="text-gray-600">Select a cricket shot to learn professional technique and training methods</p>
          </div>
            
          <div className="grid grid-cols-2 md:grid-cols-4 gap-4 max-w-4xl mx-auto">
            {shotTypes.map((shot) => (
              <button
                key={shot}
                onClick={() => setSelectedShot(shot)}
                className={`group flex flex-col items-center p-6 rounded-xl text-sm font-medium transition-all duration-300 ${
                  selectedShot === shot
                    ? 'bg-gradient-to-br from-cricket-primary to-cricket-primary-dark text-white shadow-lg transform scale-105 ring-2 ring-cricket-primary ring-opacity-50'
                    : 'bg-gray-50 text-gray-700 hover:bg-gray-100 hover:shadow-md hover:transform hover:scale-102'
                }`}
              >
                <span className="text-center leading-tight font-semibold">{shot}</span>
                <div className={`mt-2 text-xs ${selectedShot === shot ? 'text-cricket-primary-light' : 'text-gray-500'}`}>
                  {shot === 'Pull Shot' && 'Aggressive power shot'}
                  {shot === 'Drive' && 'Classical technique'}
                  {shot === 'Leg Glance' && 'Wrist work finesse'}
                  {shot === 'Sweep Shot' && 'Spin bowling counter'}
                </div>
                {selectedShot === shot && (
                  <div className="mt-3 w-8 h-1 bg-white rounded-full"></div>
                )}
              </button>
            ))}
          </div>
        </div>

        {/* Current Shot Display */}
        <div className="bg-white rounded-xl shadow-sm border border-gray-200 overflow-hidden">
          {/* Shot Header */}
          <div className="bg-gradient-to-r from-cricket-primary to-cricket-primary-dark p-8 text-white">
            <div className="flex flex-col lg:flex-row lg:items-center lg:justify-between gap-6">
              <div>
                <h2 className="text-3xl font-bold mb-2">{currentShot.name}</h2>
                <p className="text-cricket-primary-light text-lg mb-3">{currentShot.description}</p>
                <p className="text-cricket-primary-light/90 text-sm leading-relaxed max-w-2xl">
                  {currentShot.detailedDescription}
                </p>
              </div>
              <div className="bg-white/10 rounded-lg p-6 backdrop-blur-sm border border-white/20">
                <div className="space-y-4">
                  <div className="flex items-center justify-between pb-3 border-b border-white/20">
                    <span className="text-sm font-medium text-cricket-primary-light">Difficulty</span>
                    <span className="text-lg font-bold">{currentShot.difficulty}</span>
                  </div>
                  <div className="flex items-center justify-between pb-3 border-b border-white/20">
                    <span className="text-sm font-medium text-cricket-primary-light">Power</span>
                    <span className="text-lg font-bold">{currentShot.power}</span>
                  </div>
                  <div className="flex items-center justify-between">
                    <span className="text-sm font-medium text-cricket-primary-light">Direction</span>
                    <span className="text-sm font-bold text-right leading-tight">{currentShot.direction}</span>
                  </div>
                </div>
              </div>
            </div>
          </div>

          {/* Clear Tab Navigation */}
          <div className="border-b border-gray-200 bg-gradient-to-r from-gray-50 to-white">
            <div className="px-4 py-2">
              <div className="text-center mb-4">
                <h3 className="text-lg font-semibold text-gray-900">Learn {currentShot.name} Step by Step</h3>
                <p className="text-sm text-gray-600">Follow the tabs below to master this technique</p>
              </div>
              <nav className="flex overflow-x-auto space-x-2 pb-2">
                {[
                  { id: 'overview', label: 'Key Phases', icon: '📋' },
                  { id: 'technique', label: 'Body Position', icon: '🏃‍♂️' },
                  { id: 'biomechanics', label: 'Joint Angles', icon: '📐' },
                  { id: 'practice', label: 'Training', icon: '🎯' },
                  { id: 'mental', label: 'Match Play', icon: '🧠' }
                ].map((tab, index) => (
                  <button
                    key={tab.id}
                    onClick={() => setActiveTab(tab.id as any)}
                    className={`group relative flex flex-col items-center py-3 px-3 text-center min-w-[100px] rounded-lg transition-all duration-200 ${
                      activeTab === tab.id
                        ? 'bg-cricket-primary text-white shadow-md'
                        : 'bg-white text-gray-700 hover:bg-gray-100 hover:shadow-sm border border-gray-200'
                    }`}
                  >
                    <div className="text-2xl mb-1">
                      {tab.icon}
                    </div>
                    <span className="font-semibold text-xs leading-tight">{tab.label}</span>

                    {/* Step number */}
                    <div className={`absolute -top-1 -right-1 w-5 h-5 rounded-full text-xs flex items-center justify-center font-bold ${
                      activeTab === tab.id ? 'bg-white text-cricket-primary' : 'bg-cricket-primary text-white'
                    }`}>
                      {index + 1}
                    </div>
                  </button>
                ))}
              </nav>
            </div>
          </div>

          {/* Tab Content */}
          <div className="p-8">
            {activeTab === 'overview' && (
              <div className="space-y-10">
                <div className="text-center mb-8">
                  <h2 className="text-2xl font-bold text-gray-900 mb-2">Master the 3 Key Phases</h2>
                  <p className="text-gray-600">Every great shot follows these essential phases. Master each one for perfect execution.</p>
                </div>
                
                {/* Key Phases with enhanced visual hierarchy */}
                {Object.entries(currentShot.keyPhases).map(([phase, points], phaseIndex) => (
                  <div key={phase} className="relative">
                    {/* Phase header with large visual indicator */}
                    <div className={`flex items-center mb-6 p-4 rounded-xl ${
                      phase === 'preparation' ? 'bg-gradient-to-r from-orange-500 to-orange-600' :
                      phase === 'execution' ? 'bg-gradient-to-r from-red-500 to-red-600' :
                      'bg-gradient-to-r from-green-500 to-green-600'
                    } text-white`}>
                      <div className="text-4xl mr-4">
                        {phase === 'preparation' ? '🔧' : phase === 'execution' ? '⚡' : '🎯'}
                      </div>
                      <div>
                        <h3 className="text-2xl font-bold capitalize mb-1">Phase {phaseIndex + 1}: {phase}</h3>
                        <p className="text-sm opacity-90">
                          {phase === 'preparation' ? 'Get ready and position yourself' :
                           phase === 'execution' ? 'Execute the shot with power and precision' :
                           'Complete the movement and maintain balance'}
                        </p>
                      </div>
                      <div className="ml-auto text-right">
                        <div className="text-3xl font-bold">{phaseIndex + 1}</div>
                        <div className="text-xs opacity-75">of 3</div>
                      </div>
                    </div>
                    
                    {/* Phase points */}
                    <div className="grid grid-cols-1 lg:grid-cols-2 gap-4 ml-4">
                      {points.map((point, index) => (
                        <div key={index} className={`flex items-start p-4 rounded-lg border-l-4 transition-all hover:shadow-md ${
                          phase === 'preparation' ? 'bg-orange-50 border-orange-400' :
                          phase === 'execution' ? 'bg-red-50 border-red-400' :
                          'bg-green-50 border-green-400'
                        }`}>
                          <span className={`rounded-full w-8 h-8 flex items-center justify-center text-sm font-bold mr-4 mt-0.5 ${
                            phase === 'preparation' ? 'bg-orange-500 text-white' :
                            phase === 'execution' ? 'bg-red-500 text-white' :
                            'bg-green-500 text-white'
                          }`}>
                            {index + 1}
                          </span>
                          <span className={`text-sm leading-relaxed font-medium ${
                            phase === 'preparation' ? 'text-orange-900' :
                            phase === 'execution' ? 'text-red-900' :
                            'text-green-900'
                          }`}>
                            {point}
                          </span>
                        </div>
                      ))}
                    </div>
                    
                    {/* Progress indicator line */}
                    {phaseIndex < 2 && (
                      <div className="flex justify-center mt-8 mb-4">
                        <div className="w-px h-8 bg-gradient-to-b from-gray-300 to-gray-400"></div>
                        <div className="absolute mt-6 text-gray-400 text-xs">↓ Next Phase</div>
                      </div>
                    )}
                  </div>
                ))}
              </div>
            )}

            {activeTab === 'technique' && (
              <div className="space-y-8">
                <div className="text-center mb-8">
                  <h2 className="text-2xl font-bold text-gray-900 mb-2">Perfect Your Body Position</h2>
                  <p className="text-gray-600">Master each body part's position and movement for optimal technique</p>
                </div>
                
                <div className="grid grid-cols-1 lg:grid-cols-2 xl:grid-cols-3 gap-6">
                  {Object.entries(currentShot.bodyPosition).map(([part, info], index) => {
                    const icons = {
                      stance: '🦵',
                      footwork: '👣',
                      shoulders: '💪',
                      head: '🎯',
                      arms: '🦾',
                      weight: '⚖️'
                    };
                    
                    return (
                      <div key={part} className="group relative p-6 bg-white rounded-xl border-2 border-gray-200 hover:border-green-400 transition-all duration-300 hover:shadow-lg">
                        {/* Priority indicator */}
                        <div className="absolute -top-2 -right-2 w-8 h-8 bg-green-500 text-white rounded-full flex items-center justify-center text-sm font-bold">
                          {index + 1}
                        </div>
                        
                        {/* Icon and title */}
                        <div className="flex items-center mb-4">
                          <div className="text-3xl mr-3">{icons[part as keyof typeof icons] || '📍'}</div>
                          <h4 className="font-bold text-gray-900 capitalize text-lg">{part}</h4>
                        </div>
                        
                        {/* Quick summary */}
                        <div className="bg-green-50 rounded-lg p-3 mb-4 border-l-4 border-green-400">
                          <p className="font-semibold text-green-800 text-sm">{info.description}</p>
                        </div>
                        
                        {/* Detailed explanation */}
                        <div className="bg-gray-50 rounded-lg p-4">
                          <h5 className="font-semibold text-gray-900 text-sm mb-2">Technical Details:</h5>
                          <p className="text-gray-700 text-sm leading-relaxed">{info.details}</p>
                        </div>
                        
                        {/* Importance indicator */}
                        <div className="mt-4 flex items-center justify-between">
                          <span className="text-xs text-gray-500">Priority Level</span>
                          <div className="flex space-x-1">
                            {[1, 2, 3, 4, 5].map((level) => (
                              <div key={level} className={`w-2 h-2 rounded-full ${
                                level <= (6 - index) ? 'bg-green-500' : 'bg-gray-300'
                              }`}></div>
                            ))}
                          </div>
                        </div>
                      </div>
                    );
                  })}
                </div>
                
                {/* Quick tips summary */}
                <div className="bg-gradient-to-br from-blue-500 to-blue-600 text-white p-6 rounded-xl">
                  <h3 className="text-lg font-bold mb-3 flex items-center">
                    <span className="mr-2">💡</span>
                    Quick Technique Reminder
                  </h3>
                  <p className="text-blue-100 text-sm leading-relaxed">
                    Remember: Perfect technique comes from coordinating all body parts working together in sequence. 
                    Start with stance and footwork (foundation), then focus on head position (balance), 
                    followed by shoulder and arm coordination (power generation).
                  </p>
                </div>
              </div>
            )}

            {activeTab === 'biomechanics' && (
              <div className="space-y-8">
                {/* Joint Angles */}
                <div>
                  <h3 className="text-xl font-semibold text-gray-900 mb-6 flex items-center">
                    <span className="mr-3">📐</span>
                    Optimal Joint Angles & Biomechanics
                  </h3>
                  <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
                    {Object.entries(currentShot.jointAngles).map(([joint, info]) => (
                      <div key={joint} className="p-6 bg-gradient-to-br from-purple-50 to-purple-100 rounded-lg border border-purple-200">
                        <h4 className="font-bold text-purple-900 capitalize mb-2 text-lg">{joint}</h4>
                        <div className="bg-purple-600 text-white px-3 py-1 rounded-full text-sm font-bold mb-3 inline-block">
                          {info.angle}
                        </div>
                        <p className="text-purple-800 text-sm mb-3">{info.description}</p>
                        <div className="bg-purple-200 p-3 rounded">
                          <p className="text-purple-900 text-sm font-medium">{info.importance}</p>
                        </div>
                      </div>
                    ))}
                  </div>
                </div>

                {/* Biomechanics */}
                <div className="bg-gradient-to-br from-orange-50 to-orange-100 rounded-lg p-6 border border-orange-200">
                  <h4 className="text-lg font-bold text-orange-900 mb-4">Energy Transfer & Muscle Activation</h4>
                  <div className="space-y-4">
                    <p className="text-orange-800">{currentShot.biomechanics.energyTransfer}</p>
                    <div>
                      <h5 className="font-semibold text-orange-900 mb-2">Key Muscle Groups:</h5>
                      <div className="grid grid-cols-1 md:grid-cols-2 gap-2">
                        {currentShot.biomechanics.muscleActivation.map((muscle, index) => (
                          <div key={index} className="bg-orange-200 px-3 py-2 rounded text-orange-900 text-sm">
                            {muscle}
                          </div>
                        ))}
                      </div>
                    </div>
                    <div>
                      <h5 className="font-semibold text-orange-900 mb-2">Timing:</h5>
                      <p className="text-orange-800 text-sm">{currentShot.biomechanics.timing}</p>
                    </div>
                  </div>
                </div>
              </div>
            )}

            {activeTab === 'practice' && (
              <div className="space-y-8">
                {/* Common Mistakes */}
                <div>
                  <h3 className="text-xl font-semibold text-gray-900 mb-6 flex items-center">
                    <span className="mr-3">⚠️</span>
                    Common Mistakes & Corrections
                  </h3>
                  <div className="space-y-4">
                    {currentShot.commonMistakes.map((mistake, index) => (
                      <div key={index} className="bg-red-50 border border-red-200 rounded-lg p-6">
                        <div className="flex items-start space-x-4">
                          <div className="bg-red-500 text-white rounded-full w-8 h-8 flex items-center justify-center text-sm font-bold">
                            {index + 1}
                          </div>
                          <div className="flex-1">
                            <h4 className="font-bold text-red-900 mb-2">❌ {mistake.mistake}</h4>
                            <p className="text-red-800 text-sm mb-3"><strong>Consequence:</strong> {mistake.consequence}</p>
                            <p className="text-red-700 text-sm"><strong>✅ Correction:</strong> {mistake.correction}</p>
                          </div>
                        </div>
                      </div>
                    ))}
                  </div>
                </div>

                {/* Practice Progression */}
                <div>
                  <h3 className="text-xl font-semibold text-gray-900 mb-6 flex items-center">
                    <span className="mr-3">📈</span>
                    Progressive Training Method
                  </h3>
                  <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
                    {Object.entries(currentShot.practiceProgression).map(([level, exercises]) => (
                      <div key={level} className={`p-6 rounded-lg border-2 ${
                        level === 'beginner' ? 'bg-green-50 border-green-200' :
                        level === 'intermediate' ? 'bg-yellow-50 border-yellow-200' :
                        'bg-red-50 border-red-200'
                      }`}>
                        <h4 className={`text-lg font-bold mb-4 capitalize ${
                          level === 'beginner' ? 'text-green-900' :
                          level === 'intermediate' ? 'text-yellow-900' :
                          'text-red-900'
                        }`}>
                          {level === 'beginner' ? '🌱' : level === 'intermediate' ? '🚀' : '🏆'} {level}
                        </h4>
                        <div className="space-y-3">
                          {exercises.map((exercise, index) => (
                            <div key={index} className={`p-3 rounded ${
                              level === 'beginner' ? 'bg-green-100 text-green-800' :
                              level === 'intermediate' ? 'bg-yellow-100 text-yellow-800' :
                              'bg-red-100 text-red-800'
                            }`}>
                              <span className="text-sm">{exercise}</span>
                            </div>
                          ))}
                        </div>
                      </div>
                    ))}
                  </div>
                </div>
              </div>
            )}

            {activeTab === 'mental' && (
              <div className="space-y-8">
                {/* Mental Aspects */}
                <div>
                  <h3 className="text-xl font-semibold text-gray-900 mb-6 flex items-center">
                    <span className="mr-3">🧠</span>
                    Mental Approach & Psychology
                  </h3>
                  <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                    {currentShot.mentalAspects.map((aspect, index) => (
                      <div key={index} className="bg-blue-50 border border-blue-200 rounded-lg p-4">
                        <div className="flex items-center">
                          <span className="text-blue-600 mr-3 text-xl">💭</span>
                          <span className="text-blue-900 font-medium">{aspect}</span>
                        </div>
                      </div>
                    ))}
                  </div>
                </div>

                {/* Match Situations */}
                <div>
                  <h3 className="text-xl font-semibold text-gray-900 mb-6 flex items-center">
                    <span className="mr-3">🏏</span>
                    Match Situations & Applications
                  </h3>
                  <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                    {currentShot.matchSituations.map((situation, index) => (
                      <div key={index} className="bg-green-50 border border-green-200 rounded-lg p-4">
                        <div className="flex items-center">
                          <span className="text-green-600 mr-3 text-xl">🎯</span>
                          <span className="text-green-900 font-medium">{situation}</span>
                        </div>
                      </div>
                    ))}
                  </div>
                </div>
              </div>
            )}
          </div>
        </div>

        {/* Footer Note */}
        <div className="mt-8 p-6 bg-cricket-primary/5 border border-cricket-primary/20 rounded-xl">
          <div className="text-center">
            <h3 className="text-lg font-semibold text-cricket-primary mb-2">🏆 Master the Technique</h3>
            <p className="text-gray-700 max-w-3xl mx-auto">
              Perfect cricket technique requires dedicated practice and attention to detail. Focus on one aspect at a time, 
              master the fundamentals before advancing, and always prioritize proper form over power. Remember, 
              consistent practice with correct technique leads to better performance, fewer injuries, and greater enjoyment of the game.
            </p>
          </div>
        </div>
      </ResponsiveContainer>
    </div>
  );
};

export default TechniqueGuide;