import { useState, useCallback, useEffect } from 'react';
import { useImageAnalysisStore } from '../../stores/imageAnalysis';
import { MobileHeader, ResponsiveContainer } from '../../components/Layout';
import { useResponsive } from '../../hooks/useResponsive';
import { ImageFile } from '../../types';
import { getShotTypeIcon, getScoreColor } from '../../utils';
import GeminiIntelligentFeedback from '../../components/analysis/GeminiIntelligentFeedback';

const UnifiedAnalysis = () => {
  const {
    currentImage,
    analysis,
    uploadAndAnalyze,
    clearAnalysis,
    setCurrentImage,
  } = useImageAnalysisStore();

  const { isMobile } = useResponsive();
  const [selectedImage, setSelectedImage] = useState<ImageFile | null>(null);
  const [dragActive, setDragActive] = useState(false);

  // DEPRECATED: Hardcoded feedback removed - using Gemini AI instead
  // Direct users to the DetailedAnalysis page for intelligent AI coaching
  const getImprovementSuggestions = () => {
    return []; // Return empty array - feedback now provided by Gemini AI
  };


  // Sync with store
  const isAnalyzing = analysis.status === 'uploading' || analysis.status === 'analyzing';
  const hasResults = analysis.status === 'completed' && analysis.result;
  const hasError = analysis.status === 'error';
  const analysisResult = analysis.result;
  const error = analysis.error;


  // Handle file selection
  const handleFileSelect = useCallback((files: FileList | File[]) => {
    const fileArray = Array.from(files);
    const file = fileArray[0];
    
    if (!file) return;
    
    // Validate file type
    if (!file.type.startsWith('image/')) {
      return;
    }

    // Validate file size (max 10MB)
    if (file.size > 10 * 1024 * 1024) {
      return;
    }

    // Create ImageFile object
    const imageFile: ImageFile = {
      file,
      url: URL.createObjectURL(file),
      name: file.name,
      size: file.size,
      type: file.type
    };

    setSelectedImage(imageFile);
    setCurrentImage(imageFile);
  }, [setCurrentImage]);

  // Handle drag events
  const handleDragOver = useCallback((e: React.DragEvent) => {
    e.preventDefault();
    setDragActive(true);
  }, []);

  const handleDragLeave = useCallback((e: React.DragEvent) => {
    e.preventDefault();
    setDragActive(false);
  }, []);

  const handleDrop = useCallback((e: React.DragEvent) => {
    e.preventDefault();
    setDragActive(false);
    
    const files = e.dataTransfer.files;
    handleFileSelect(files);
  }, [handleFileSelect]);

  // Handle file input change
  const handleInputChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    if (e.target.files) {
      handleFileSelect(e.target.files);
    }
  };

  // Start analysis
  const handleAnalyze = async () => {
    if (!selectedImage) return;

    try {
      await uploadAndAnalyze(selectedImage.file, {
        title: `Analysis - ${new Date().toLocaleDateString()}`,
        description: 'Batting technique analysis',
      });
    } catch (err) {
      console.error('Analysis failed:', err);
    }
  };

  // Clear everything and start over
  const handleStartOver = () => {
    setSelectedImage(null);
    clearAnalysis();
  };

  // Get image URL for display
  const getImageUrl = () => {
    if (selectedImage) {
      return selectedImage.url;
    }
    if (analysisResult?.id) {
      return `/api/analysis/${analysisResult.id}/image`;
    }
    return null;
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-gray-50 to-blue-50">
      <MobileHeader />
      
      <ResponsiveContainer className="py-6">
        <div className="max-w-6xl mx-auto">
          {/* Header */}
          <div className="text-center mb-8">
            <div className="w-16 h-16 bg-gradient-to-r from-cricket-primary to-cricket-primary-dark rounded-full mx-auto mb-4 flex items-center justify-center">
              <span className="text-2xl text-white">🏏</span>
            </div>
            <h1 className="text-3xl font-bold text-gray-900 mb-2">
              AI Cricket Analysis
            </h1>
            <p className="text-gray-600">
              Upload your batting photo and get instant professional feedback
            </p>
          </div>

          <div className={hasResults ? "w-full" : "grid grid-cols-1 lg:grid-cols-2 gap-8"}>
            {/* Left Side - Upload/Image */}
            {!hasResults && (
            <div className="space-y-6">
              {/* Upload Section */}
              {!selectedImage && (
                <div className="bg-white rounded-2xl shadow-lg p-8">
                  <h2 className="text-xl font-bold text-gray-900 mb-4">Upload Your Photo</h2>
                  
                  <div
                    className={`border-2 border-dashed rounded-xl p-8 text-center transition-colors ${
                      dragActive 
                        ? 'border-cricket-primary bg-cricket-primary/5' 
                        : 'border-gray-300 hover:border-cricket-primary hover:bg-cricket-primary/5'
                    }`}
                    onDragOver={handleDragOver}
                    onDragLeave={handleDragLeave}
                    onDrop={handleDrop}
                  >
                    <div className="w-16 h-16 bg-cricket-primary/10 rounded-full mx-auto mb-4 flex items-center justify-center">
                      <span className="text-2xl">📸</span>
                    </div>
                    
                    <h3 className="text-lg font-semibold text-gray-900 mb-2">
                      Drop your image here
                    </h3>
                    <p className="text-gray-600 mb-4">
                      or click to browse files
                    </p>
                    
                    <input
                      type="file"
                      accept="image/*"
                      onChange={handleInputChange}
                      className="hidden"
                      id="file-input"
                    />
                    <label
                      htmlFor="file-input"
                      className="inline-block bg-cricket-primary text-white px-6 py-3 rounded-lg font-semibold hover:bg-cricket-primary-dark transition-colors cursor-pointer"
                    >
                      Choose Photo
                    </label>
                    
                    <p className="text-xs text-gray-500 mt-4">
                      Supports JPG, PNG, WEBP • Max 10MB
                    </p>
                  </div>

                  {/* Tips */}
                  <div className="mt-6 p-4 bg-blue-50 rounded-lg">
                    <h4 className="font-semibold text-blue-900 mb-2">📝 Photo Tips</h4>
                    <ul className="text-sm text-blue-800 space-y-1">
                      <li>• Take photo from the side for best analysis</li>
                      <li>• Include full body from head to feet</li>
                      <li>• Ensure good lighting and clear visibility</li>
                    </ul>
                  </div>
                </div>
              )}

              {/* Selected Image Display */}
              {selectedImage && (
                <div className="bg-white rounded-2xl shadow-lg p-6">
                  <div className="flex justify-between items-center mb-4">
                    <h2 className="text-xl font-bold text-gray-900">Your Photo</h2>
                    <button
                      onClick={handleStartOver}
                      className="text-gray-500 hover:text-red-500 transition-colors"
                    >
                      <span className="text-xl">🗑️</span>
                    </button>
                  </div>
                  
                  <div className="aspect-square bg-gray-100 rounded-xl overflow-hidden mb-4">
                    <img 
                      src={getImageUrl()!} 
                      alt="Selected cricket photo" 
                      className="w-full h-full object-cover"
                    />
                  </div>

                  <div className="flex justify-between items-center text-sm text-gray-600 mb-4">
                    <span>{selectedImage.name}</span>
                    <span>{Math.round(selectedImage.size / 1024)} KB</span>
                  </div>

                  {!hasResults && !isAnalyzing && (
                    <button
                      onClick={handleAnalyze}
                      className="w-full bg-cricket-primary text-white py-3 rounded-lg font-semibold hover:bg-cricket-primary-dark transition-colors"
                    >
                      🔍 Analyze Technique
                    </button>
                  )}
                </div>
              )}

              {/* Error Display */}
              {error && (
                <div className="bg-red-50 border border-red-200 rounded-lg p-4">
                  <div className="flex items-center">
                    <span className="text-red-500 text-xl mr-3">⚠️</span>
                    <p className="text-red-800">{error}</p>
                  </div>
                </div>
              )}
            </div>
            )}

            {/* Analysis Results - Full Screen or Right Side */}
            <div className={hasResults ? "w-full" : "space-y-6"}>
              {/* Analysis Progress */}
              {isAnalyzing && (
                <div className="bg-white rounded-2xl shadow-lg p-8 text-center">
                  <div className="w-16 h-16 bg-cricket-primary/10 rounded-full mx-auto mb-4 flex items-center justify-center">
                    <div className="animate-spin w-8 h-8 border-3 border-cricket-primary border-t-transparent rounded-full"></div>
                  </div>
                  <h3 className="text-xl font-bold text-gray-900 mb-2">
                    Analyzing Your Technique
                  </h3>
                  <p className="text-gray-600 mb-4">
                    Our AI is processing your photo...
                  </p>
                  <div className="w-full bg-gray-200 rounded-full h-2">
                    <div 
                      className="bg-cricket-primary h-2 rounded-full transition-all duration-300" 
                      style={{width: `${Math.max(analysis.progress, 10)}%`}}
                    ></div>
                  </div>
                  <p className="text-sm text-gray-500 mt-2">This usually takes 10-30 seconds</p>
                </div>
              )}

              {/* Results Display - Full Screen Layout */}
              {hasResults && analysisResult && (
                <div className="grid grid-cols-1 lg:grid-cols-2 gap-8">
                  {/* Left Column - Image and Key Metrics */}
                  <div className="space-y-6">
                    {/* Image Display */}
                    <div className="bg-white rounded-2xl shadow-lg p-6">
                      <h3 className="text-lg font-bold text-gray-900 mb-4 text-center">Your Analysis Photo</h3>
                      <div className="aspect-square bg-gray-100 rounded-xl overflow-hidden">
                        {getImageUrl() ? (
                          <img 
                            src={getImageUrl()!} 
                            alt="Cricket Analysis" 
                            className="w-full h-full object-cover"
                            onError={(e) => {
                              const target = e.target as HTMLImageElement;
                              target.style.display = 'none';
                              const placeholder = target.nextSibling as HTMLElement;
                              if (placeholder) placeholder.style.display = 'flex';
                            }}
                          />
                        ) : (
                          <div className="w-full h-full flex items-center justify-center text-gray-500">
                            <div className="text-center">
                              <span className="text-4xl block mb-2">🏏</span>
                              <p>Image not available</p>
                            </div>
                          </div>
                        )}
                      </div>
                    </div>

                  {/* Overall Score */}
                  <div className="bg-white rounded-2xl shadow-lg p-6">
                    <div className="text-center">
                      <div className="w-20 h-20 bg-gradient-to-r from-cricket-primary to-cricket-primary-dark rounded-full mx-auto mb-4 flex items-center justify-center">
                        <span className="text-2xl text-white">⭐</span>
                      </div>
                      <div className="text-4xl font-bold text-cricket-primary mb-2">
                        {Math.round(analysisResult.overall_score || 0)}
                      </div>
                      <div className="text-sm text-gray-600 uppercase tracking-wide mb-4">
                        Overall Score
                      </div>
                      
                      {/* Shot Type */}
                      {analysisResult.shot_classification && (
                        <div className="bg-blue-50 rounded-lg p-4">
                          <div className="text-2xl mb-2">
                            {getShotTypeIcon(analysisResult.shot_classification.predicted_shot)}
                          </div>
                          <div className="font-bold text-blue-900">
                            {analysisResult.shot_classification.predicted_shot}
                          </div>
                          <div className="text-sm text-blue-600">
                            {Math.round(analysisResult.shot_classification.confidence * 100)}% confidence
                          </div>
                        </div>
                      )}
                    </div>
                  </div>

                  </div>
                  
                  {/* Right Column - Comprehensive Feedback */}
                  <div className="space-y-6">
                    {/* Comprehensive Feedback */}
                  <div className="bg-white rounded-2xl shadow-lg p-6">
                    <div className="flex items-center mb-6">
                      <div className="w-12 h-12 bg-blue-100 rounded-lg flex items-center justify-center mr-4">
                        <span className="text-2xl">💡</span>
                      </div>
                      <div>
                        <h3 className="text-lg font-bold text-gray-900">Personalized Feedback</h3>
                        <p className="text-sm text-gray-600">AI-powered recommendations for your technique</p>
                      </div>
                    </div>
                    
                    {/* Primary Improvements */}
                    {getImprovementSuggestions().length > 0 && (
                      <div className="mb-6">
                        <h4 className="font-semibold text-gray-900 mb-3 flex items-center">
                          <span className="w-2 h-2 bg-red-500 rounded-full mr-2"></span>
                          Priority Areas
                        </h4>
                        <div className="space-y-3">
                          {getImprovementSuggestions().slice(0, 3).map((improvement: string, index: number) => (
                            <div key={index} className="flex items-start p-4 bg-red-50 rounded-lg border-l-4 border-red-500">
                              <div className="w-6 h-6 bg-red-500 rounded-full flex items-center justify-center mr-3 mt-0.5 flex-shrink-0">
                                <span className="text-white text-sm">{index + 1}</span>
                              </div>
                              <div>
                                <p className="text-red-900 font-medium leading-relaxed">{improvement}</p>
                                <p className="text-red-700 text-xs mt-1">Focus on this to see immediate improvement</p>
                              </div>
                            </div>
                          ))}
                        </div>
                      </div>
                    )}

                      {/* Additional Suggestions */}
                      {getImprovementSuggestions().length > 3 && (
                        <div className="mb-6">
                          <h4 className="font-semibold text-gray-900 mb-3 flex items-center">
                            <span className="w-2 h-2 bg-yellow-500 rounded-full mr-2"></span>
                            Additional Suggestions
                          </h4>
                          <div className="space-y-2">
                            {getImprovementSuggestions().slice(3).map((improvement: string, index: number) => (
                              <div key={index + 3} className="flex items-start p-3 bg-yellow-50 rounded-lg border-l-4 border-yellow-500">
                                <div className="w-5 h-5 bg-yellow-500 rounded-full flex items-center justify-center mr-3 mt-0.5 flex-shrink-0">
                                  <span className="text-white text-xs">{index + 4}</span>
                                </div>
                                <p className="text-yellow-900 text-sm leading-relaxed">{improvement}</p>
                              </div>
                            ))}
                          </div>
                        </div>
                      )}

                      {/* AI-Powered Gemini Feedback */}
                      {analysisResult.id && (
                        <div className="mt-6">
                          <GeminiIntelligentFeedback analysisId={analysisResult.id} />
                        </div>
                      )}

                    </div>

                    {/* Actions */}
                    <div className="bg-white rounded-2xl shadow-lg p-6 text-center">
                      <div className="flex flex-col sm:flex-row gap-4">
                        <button
                          onClick={handleStartOver}
                          className="flex-1 bg-cricket-primary text-white py-3 rounded-lg font-semibold hover:bg-cricket-primary-dark transition-colors"
                        >
                          🔄 Analyze Another Photo
                        </button>
                        <button
                          onClick={() => window.print()}
                          className="flex-1 bg-gray-100 text-gray-700 py-3 rounded-lg font-semibold hover:bg-gray-200 transition-colors"
                        >
                          📄 Save Results
                        </button>
                      </div>
                      
                      <div className="mt-4 pt-4 border-t border-gray-200">
                        <div className="flex items-center justify-center text-green-600 text-sm">
                          <span className="w-2 h-2 bg-green-500 rounded-full mr-2"></span>
                          <span>Results automatically saved</span>
                        </div>
                      </div>
                    </div>
                  </div>
                </div>
              )}

              {/* Error Display */}
              {hasError && (
                <div className="bg-white rounded-2xl shadow-lg p-8 text-center">
                  <div className="w-16 h-16 bg-red-100 rounded-full mx-auto mb-4 flex items-center justify-center">
                    <span className="text-2xl text-red-600">⚠️</span>
                  </div>
                  <h3 className="text-xl font-bold text-gray-900 mb-2">
                    Analysis Failed
                  </h3>
                  <p className="text-red-600 mb-4">
                    {error || 'Something went wrong during analysis.'}
                  </p>
                  <div className="flex flex-col sm:flex-row gap-4 justify-center">
                    <button
                      onClick={handleAnalyze}
                      className="bg-cricket-primary text-white py-3 px-6 rounded-lg font-semibold hover:bg-cricket-primary-dark transition-colors"
                    >
                      🔄 Try Again
                    </button>
                    <button
                      onClick={handleStartOver}
                      className="bg-gray-100 text-gray-700 py-3 px-6 rounded-lg font-semibold hover:bg-gray-200 transition-colors"
                    >
                      📸 Choose New Photo
                    </button>
                  </div>
                </div>
              )}

              {/* Empty State */}
              {!selectedImage && !isAnalyzing && !hasResults && !hasError && (
                <div className="bg-white rounded-2xl shadow-lg p-12 text-center">
                  <div className="text-6xl mb-6">🏏</div>
                  <h3 className="text-2xl font-bold text-gray-900 mb-4">
                    Ready to Analyze?
                  </h3>
                  <p className="text-gray-600 mb-6">
                    Upload your batting photo to get instant AI-powered feedback on your technique
                  </p>
                  <div className="text-cricket-primary font-semibold">
                    👈 Start by uploading a photo
                  </div>
                </div>
              )}
            </div>
          </div>
        </div>
      </ResponsiveContainer>
    </div>
  );
};

export default UnifiedAnalysis;