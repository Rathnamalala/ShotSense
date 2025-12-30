import React, { useState } from 'react';
import { ResponsiveContainer } from '../components/Layout';

const HelpAndTips: React.FC = () => {
  const [activeCategory, setActiveCategory] = useState<'getting-started' | 'analysis' | 'technique' | 'troubleshooting'>('getting-started');
  const [expandedFaq, setExpandedFaq] = useState<number | null>(null);

  const categories = [
    { id: 'getting-started', label: 'Getting Started', icon: '🚀' },
    { id: 'analysis', label: 'Analysis Tips', icon: '📊' },
    { id: 'technique', label: 'Technique Guide', icon: '🏏' },
    { id: 'troubleshooting', label: 'Troubleshooting', icon: '🔧' },
  ];

  const gettingStartedContent = [
    {
      title: 'Creating Your First Analysis',
      steps: [
        'Navigate to the Analysis page from the main menu',
        'Upload a clear photo or video of your batting stance or shot',
        'Wait for the AI to process your upload (usually takes 10-30 seconds)',
        'Review your detailed analysis results including scores and feedback',
      ],
      tip: 'For best results, ensure good lighting and capture your full body in the frame',
    },
    {
      title: 'Understanding Your Scores',
      steps: [
        'Overall Score: Comprehensive rating of your batting technique (0-100)',
        'Balance: Weight distribution and stability during the shot',
        'Timing: Hand-eye coordination and shot execution timing',
        'Posture: Body alignment and head position',
        'Footwork: Foot positioning and movement quality',
      ],
      tip: 'Scores above 80 indicate excellent technique, 60-79 is good, 40-59 needs improvement',
    },
  ];

  const analysisContent = [
    {
      title: 'Getting Accurate Results',
      tips: [
        'Use high-resolution images (at least 1080p) for better pose detection',
        'Ensure the entire body is visible in the frame, from head to toe',
        'Choose a plain background to help the AI focus on your form',
        'Capture shots at the point of impact or follow-through for best analysis',
        'Avoid blurry or motion-distorted images',
      ],
    },
    {
      title: 'Best Practices for Video Analysis',
      tips: [
        'Record from the side view for optimal body position analysis',
        'Keep the camera steady or use a tripod',
        'Record at 30fps or higher for smooth motion analysis',
        'Ensure consistent lighting throughout the video',
        'Focus on one shot type per video for specific feedback',
      ],
    },
  ];

  const techniqueContent = [
    {
      shotType: 'Cover Drive',
      keyPoints: [
        'Get to the pitch of the ball with a good stride',
        'Keep your head still and eyes level',
        'Lead with the front elbow, keeping it high',
        'Transfer weight smoothly from back foot to front foot',
        'Follow through towards the target',
      ],
      commonMistakes: [
        'Playing away from the body',
        'Falling over to the off-side',
        'Not getting to the pitch of the ball',
      ],
    },
    {
      shotType: 'Pull Shot',
      keyPoints: [
        'Quick transfer of weight onto the back foot',
        'Get into position early with good footwork',
        'Keep your eyes on the ball until impact',
        'Rotate your torso and shoulders powerfully',
        'Keep the ball down with a controlled finish',
      ],
      commonMistakes: [
        'Playing too early or too late',
        'Not getting into position quickly enough',
        'Hitting in the air without control',
      ],
    },
  ];

  const faqs = [
    {
      question: 'Why is my analysis taking longer than expected?',
      answer: 'Analysis time depends on image quality, file size, and server load. High-resolution images may take 30-60 seconds. If it takes longer than 2 minutes, try refreshing the page or re-uploading.',
    },
    {
      question: 'Can I analyze multiple shots in one session?',
      answer: 'Yes! You can upload multiple images or videos. Each will be analyzed separately, allowing you to track progress across different shot types.',
    },
    {
      question: 'How does the AI scoring system work?',
      answer: 'Our AI analyzes your pose using computer vision to detect body positions, joint angles, balance, and movement patterns. It compares these against professional batting techniques to generate scores.',
    },
    {
      question: 'What image formats are supported?',
      answer: 'We support JPG, PNG, and WebP for images, and MP4, MOV for videos. Maximum file size is 50MB.',
    },
    {
      question: 'How can I improve my scores?',
      answer: 'Focus on the feedback provided in each analysis. Work on specific areas mentioned in "Areas for Improvement" and practice regularly. Track your progress over time to see what techniques are working.',
    },
    {
      question: 'Is my data private and secure?',
      answer: 'Yes! All your uploads and analysis results are private and encrypted. We never share your personal data or videos with third parties.',
    },
  ];

  return (
    <div className="min-h-screen bg-gray-50">
      <ResponsiveContainer className="py-6">
        {/* Logo Header */}
        <div className="flex items-center justify-center mb-8">
          <img
            src="/cricketlogo.png"
            alt="ShotSense Logo"
            className="w-16 h-16 object-contain mr-3"
          />
          <div className="text-center">
            <h1 className="text-3xl font-bold bg-gradient-to-r from-green-600 to-blue-600 bg-clip-text text-transparent">
              ShotSense
            </h1>
            <p className="text-sm text-gray-600">Help & Tips</p>
          </div>
        </div>

        {/* Category Navigation */}
        <div className="bg-white rounded-xl p-4 shadow-sm border border-gray-200 mb-6">
          <div className="grid grid-cols-2 md:grid-cols-4 gap-3">
            {categories.map((category) => (
              <button
                key={category.id}
                onClick={() => setActiveCategory(category.id as any)}
                className={`flex flex-col items-center justify-center p-4 rounded-lg transition-all ${
                  activeCategory === category.id
                    ? 'bg-cricket-primary text-white shadow-md'
                    : 'bg-gray-50 text-gray-700 hover:bg-gray-100'
                }`}
              >
                <span className="text-3xl mb-2">{category.icon}</span>
                <span className="font-medium text-sm text-center">{category.label}</span>
              </button>
            ))}
          </div>
        </div>

        {/* Content Area */}
        <div className="bg-white rounded-xl p-6 shadow-sm border border-gray-200">
          {/* Getting Started */}
          {activeCategory === 'getting-started' && (
            <div className="space-y-8">
              <div>
                <h2 className="text-2xl font-bold text-gray-900 mb-6">Getting Started with ShotSense</h2>
                <p className="text-gray-600 mb-6">
                  Welcome to ShotSense! Here's everything you need to know to start analyzing and improving your cricket batting technique.
                </p>
              </div>

              {gettingStartedContent.map((item, index) => (
                <div key={index} className="border-l-4 border-cricket-primary pl-6">
                  <h3 className="text-xl font-semibold text-gray-900 mb-4">{item.title}</h3>
                  <ol className="space-y-3 mb-4">
                    {item.steps.map((step, stepIndex) => (
                      <li key={stepIndex} className="flex items-start">
                        <span className="inline-flex items-center justify-center w-6 h-6 bg-cricket-primary text-white rounded-full text-sm font-bold mr-3 flex-shrink-0">
                          {stepIndex + 1}
                        </span>
                        <span className="text-gray-700">{step}</span>
                      </li>
                    ))}
                  </ol>
                  <div className="bg-blue-50 border border-blue-200 rounded-lg p-4">
                    <div className="flex items-start">
                      <span className="text-2xl mr-3">💡</span>
                      <div>
                        <div className="font-semibold text-blue-900 mb-1">Pro Tip</div>
                        <div className="text-blue-800 text-sm">{item.tip}</div>
                      </div>
                    </div>
                  </div>
                </div>
              ))}
            </div>
          )}

          {/* Analysis Tips */}
          {activeCategory === 'analysis' && (
            <div className="space-y-8">
              <div>
                <h2 className="text-2xl font-bold text-gray-900 mb-6">Analysis Tips</h2>
                <p className="text-gray-600 mb-6">
                  Get the most accurate and helpful analysis results with these expert tips.
                </p>
              </div>

              {analysisContent.map((section, index) => (
                <div key={index} className="bg-gradient-to-br from-green-50 to-blue-50 rounded-xl p-6 border border-green-200">
                  <h3 className="text-xl font-semibold text-gray-900 mb-4 flex items-center">
                    <span className="text-2xl mr-2">✨</span>
                    {section.title}
                  </h3>
                  <ul className="space-y-3">
                    {section.tips.map((tip, tipIndex) => (
                      <li key={tipIndex} className="flex items-start">
                        <span className="text-green-600 mr-3 text-lg">✓</span>
                        <span className="text-gray-700">{tip}</span>
                      </li>
                    ))}
                  </ul>
                </div>
              ))}
            </div>
          )}

          {/* Technique Guide */}
          {activeCategory === 'technique' && (
            <div className="space-y-8">
              <div>
                <h2 className="text-2xl font-bold text-gray-900 mb-6">Technique Guide</h2>
                <p className="text-gray-600 mb-6">
                  Master the fundamental cricket shots with proper technique and avoid common mistakes.
                </p>
              </div>

              {techniqueContent.map((shot, index) => (
                <div key={index} className="border border-gray-200 rounded-xl overflow-hidden">
                  <div className="bg-cricket-primary text-white p-4">
                    <h3 className="text-xl font-bold flex items-center">
                      <span className="mr-2">🏏</span>
                      {shot.shotType}
                    </h3>
                  </div>
                  <div className="p-6 grid grid-cols-1 md:grid-cols-2 gap-6">
                    <div>
                      <h4 className="font-semibold text-gray-900 mb-3 flex items-center">
                        <span className="text-green-600 mr-2">✓</span>
                        Key Points
                      </h4>
                      <ul className="space-y-2">
                        {shot.keyPoints.map((point, pointIndex) => (
                          <li key={pointIndex} className="text-gray-700 text-sm pl-6 relative">
                            <span className="absolute left-0 text-green-500">•</span>
                            {point}
                          </li>
                        ))}
                      </ul>
                    </div>
                    <div>
                      <h4 className="font-semibold text-gray-900 mb-3 flex items-center">
                        <span className="text-red-600 mr-2">✗</span>
                        Common Mistakes
                      </h4>
                      <ul className="space-y-2">
                        {shot.commonMistakes.map((mistake, mistakeIndex) => (
                          <li key={mistakeIndex} className="text-gray-700 text-sm pl-6 relative">
                            <span className="absolute left-0 text-red-500">•</span>
                            {mistake}
                          </li>
                        ))}
                      </ul>
                    </div>
                  </div>
                </div>
              ))}
            </div>
          )}

          {/* Troubleshooting / FAQ */}
          {activeCategory === 'troubleshooting' && (
            <div className="space-y-6">
              <div>
                <h2 className="text-2xl font-bold text-gray-900 mb-6">Frequently Asked Questions</h2>
                <p className="text-gray-600 mb-6">
                  Find answers to common questions and troubleshooting tips.
                </p>
              </div>

              <div className="space-y-4">
                {faqs.map((faq, index) => (
                  <div key={index} className="border border-gray-200 rounded-lg overflow-hidden">
                    <button
                      onClick={() => setExpandedFaq(expandedFaq === index ? null : index)}
                      className="w-full flex items-center justify-between p-4 bg-gray-50 hover:bg-gray-100 transition-colors"
                    >
                      <span className="font-semibold text-gray-900 text-left">{faq.question}</span>
                      <span className="text-2xl text-gray-600 ml-4">
                        {expandedFaq === index ? '−' : '+'}
                      </span>
                    </button>
                    {expandedFaq === index && (
                      <div className="p-4 bg-white border-t border-gray-200">
                        <p className="text-gray-700">{faq.answer}</p>
                      </div>
                    )}
                  </div>
                ))}
              </div>
            </div>
          )}
        </div>

        {/* Contact Support */}
        <div className="bg-gradient-to-r from-cricket-primary to-blue-600 rounded-xl p-8 text-white text-center mt-6">
          <h3 className="text-2xl font-bold mb-3">Still Need Help?</h3>
          <p className="mb-6 text-cricket-primary-light">
            Our support team is here to assist you with any questions or issues.
          </p>
          <div className="flex flex-col sm:flex-row gap-4 justify-center">
            <button className="px-6 py-3 bg-white text-cricket-primary rounded-lg font-semibold hover:bg-gray-100 transition-colors">
              Contact Support
            </button>
            <button className="px-6 py-3 bg-transparent border-2 border-white text-white rounded-lg font-semibold hover:bg-white/10 transition-colors">
              View Documentation
            </button>
          </div>
        </div>
      </ResponsiveContainer>
    </div>
  );
};

export default HelpAndTips;
