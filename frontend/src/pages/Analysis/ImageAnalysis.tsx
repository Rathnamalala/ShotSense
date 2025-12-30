import { useState, useEffect } from 'react';
import { useImageAnalysisStore } from '../../stores/imageAnalysis';
import { ImageUploadZone } from '../../components/ImageUpload';
import { AnalysisProgress, AnalysisResults } from '../../components/Analysis';
import { MobileHeader, ResponsiveContainer } from '../../components/Layout';
import { useResponsive } from '../../hooks/useResponsive';
import { ImageFile } from '../../types';

const ImageAnalysis = () => {
  const {
    currentImage,
    analysis,
    setCurrentImage,
    uploadAndAnalyze,
    clearAnalysis,
    retryAnalysis,
  } = useImageAnalysisStore();

  const { isMobile, isTablet } = useResponsive();
  const [selectedImage, setSelectedImage] = useState<ImageFile | null>(null);

  useEffect(() => {
    if (selectedImage) {
      setCurrentImage(selectedImage);
    }
  }, [selectedImage, setCurrentImage]);

  const handleImageSelect = async (image: ImageFile) => {
    setSelectedImage(image);
    
    // Auto-start analysis
    const analysisId = await uploadAndAnalyze(image.file, {
      title: `Analysis - ${new Date().toLocaleDateString()}`,
      description: 'Batting technique analysis',
    });
    
    if (analysisId) {
      console.log('Analysis started with ID:', analysisId);
    }
  };

  const handleImageClear = () => {
    setSelectedImage(null);
    clearAnalysis();
  };

  const handleRetryAnalysis = async () => {
    if (currentImage) {
      await retryAnalysis();
    }
  };


  const isAnalyzing = analysis.status === 'uploading' || analysis.status === 'analyzing';
  const hasResults = analysis.status === 'completed' && analysis.result;
  const hasError = analysis.status === 'error';

  return (
    <div className="min-h-screen bg-gradient-to-br from-gray-50 to-blue-50">
      {/* Mobile Header */}
      <MobileHeader />
      
      {/* Professional Hero Header */}
      <div className="bg-white shadow-sm border-b border-gray-100">
        <ResponsiveContainer>
          <div className="py-8 text-center">
            <div className="w-16 h-16 bg-gradient-to-r from-cricket-primary to-cricket-primary-dark rounded-full mx-auto mb-4 flex items-center justify-center">
              <span className="text-2xl text-white">🏏</span>
            </div>
            <h1 className="text-3xl lg:text-4xl font-bold text-gray-900 mb-2">
              AI Cricket Coach
            </h1>
            <p className="text-lg text-gray-600 max-w-2xl mx-auto">
              Upload your batting photo and get instant professional feedback from our AI coach
            </p>
            
            {/* Trust Indicators */}
            <div className="flex justify-center items-center space-x-6 mt-6">
              <div className="flex items-center text-sm text-gray-500">
                <span className="w-2 h-2 bg-green-500 rounded-full mr-2"></span>
                AI Powered Analysis
              </div>
              <div className="flex items-center text-sm text-gray-500">
                <span className="w-2 h-2 bg-blue-500 rounded-full mr-2"></span>
                Instant Results
              </div>
              <div className="flex items-center text-sm text-gray-500">
                <span className="w-2 h-2 bg-purple-500 rounded-full mr-2"></span>
                Professional Grade
              </div>
            </div>
          </div>
        </ResponsiveContainer>
      </div>

      <ResponsiveContainer className="py-8">
        {/* Main Analysis Section */}
        {!hasResults && (
          <div className="max-w-4xl mx-auto">
            {/* Upload Section */}
            <div className="bg-white rounded-2xl shadow-lg p-8 mb-8">
              <div className="text-center mb-8">
                <h2 className="text-2xl font-bold text-gray-900 mb-2">
                  {!currentImage ? 'Upload Your Batting Photo' : 'Analyzing Your Technique'}
                </h2>
                <p className="text-gray-600">
                  {!currentImage 
                    ? 'Choose a clear side-view photo of your batting stance or swing'
                    : 'Please wait while our AI analyzes your technique...'
                  }
                </p>
              </div>

              <div className="max-w-2xl mx-auto">
                <ImageUploadZone
                  onImageSelect={handleImageSelect}
                  onImageClear={handleImageClear}
                  currentImage={currentImage}
                  isLoading={isAnalyzing}
                />
              </div>

              {/* Analysis Progress */}
              {(isAnalyzing || hasError) && (
                <div className="mt-8">
                  <AnalysisProgress
                    progress={analysis.progress}
                    status={analysis.status}
                    message={analysis.error || undefined}
                  />
                </div>
              )}
            </div>

            {/* Professional Tips Section */}
            {!currentImage && (
              <div className="grid md:grid-cols-2 gap-8 mb-8">
                {/* Photo Guidelines */}
                <div className="bg-white rounded-2xl shadow-lg p-6">
                  <div className="flex items-center mb-4">
                    <div className="w-12 h-12 bg-blue-100 rounded-lg flex items-center justify-center mr-4">
                      <span className="text-2xl">📸</span>
                    </div>
                    <h3 className="text-xl font-bold text-gray-900">Photo Guidelines</h3>
                  </div>
                  
                  <div className="space-y-4">
                    <div className="flex items-start">
                      <div className="w-6 h-6 bg-green-100 rounded-full flex items-center justify-center mr-3 mt-0.5">
                        <span className="text-green-600 text-sm">✓</span>
                      </div>
                      <div>
                        <p className="font-medium text-gray-900">Side-on View</p>
                        <p className="text-sm text-gray-600">Capture from the side for best analysis</p>
                      </div>
                    </div>
                    
                    <div className="flex items-start">
                      <div className="w-6 h-6 bg-green-100 rounded-full flex items-center justify-center mr-3 mt-0.5">
                        <span className="text-green-600 text-sm">✓</span>
                      </div>
                      <div>
                        <p className="font-medium text-gray-900">Full Body Frame</p>
                        <p className="text-sm text-gray-600">Include head to feet for complete analysis</p>
                      </div>
                    </div>
                    
                    <div className="flex items-start">
                      <div className="w-6 h-6 bg-green-100 rounded-full flex items-center justify-center mr-3 mt-0.5">
                        <span className="text-green-600 text-sm">✓</span>
                      </div>
                      <div>
                        <p className="font-medium text-gray-900">Good Lighting</p>
                        <p className="text-sm text-gray-600">Well-lit photos give better results</p>
                      </div>
                    </div>
                  </div>
                </div>

                {/* What We Analyze */}
                <div className="bg-white rounded-2xl shadow-lg p-6">
                  <div className="flex items-center mb-4">
                    <div className="w-12 h-12 bg-cricket-primary/10 rounded-lg flex items-center justify-center mr-4">
                      <span className="text-2xl">🎯</span>
                    </div>
                    <h3 className="text-xl font-bold text-gray-900">AI Analysis</h3>
                  </div>
                  
                  <div className="grid grid-cols-2 gap-4">
                    <div className="text-center p-4 bg-gray-50 rounded-xl">
                      <div className="text-3xl mb-2">⚖️</div>
                      <div className="font-semibold text-gray-900">Balance</div>
                      <div className="text-sm text-gray-600">Weight distribution</div>
                    </div>
                    
                    <div className="text-center p-4 bg-gray-50 rounded-xl">
                      <div className="text-3xl mb-2">🏏</div>
                      <div className="font-semibold text-gray-900">Shot Type</div>
                      <div className="text-sm text-gray-600">Technique identification</div>
                    </div>
                    
                    <div className="text-center p-4 bg-gray-50 rounded-xl">
                      <div className="text-3xl mb-2">📐</div>
                      <div className="font-semibold text-gray-900">Posture</div>
                      <div className="text-sm text-gray-600">Body alignment</div>
                    </div>
                    
                    <div className="text-center p-4 bg-gray-50 rounded-xl">
                      <div className="text-3xl mb-2">👟</div>
                      <div className="font-semibold text-gray-900">Footwork</div>
                      <div className="text-sm text-gray-600">Stance quality</div>
                    </div>
                  </div>
                </div>
              </div>
            )}
          </div>
        )}

        {/* Results Section - Full Width */}
        {hasResults && analysis.result && (
          <div className="max-w-7xl mx-auto">
            {/* Results Header */}
            <div className="text-center mb-8">
              <div className="w-16 h-16 bg-green-100 rounded-full mx-auto mb-4 flex items-center justify-center">
                <span className="text-2xl text-green-600">✓</span>
              </div>
              <h2 className="text-3xl font-bold text-gray-900 mb-2">
                Analysis Complete!
              </h2>
              <p className="text-lg text-gray-600">
                Here's your personalized cricket technique feedback
              </p>
            </div>

            {/* Action Buttons */}
            <div className="flex justify-center space-x-4 mb-8">
              <button
                onClick={handleImageClear}
                className="px-6 py-3 bg-cricket-primary text-white rounded-lg font-semibold hover:bg-cricket-primary-dark transition-colors"
              >
                Analyze Another Photo
              </button>
              <button
                onClick={() => window.print()}
                className="px-6 py-3 bg-gray-100 text-gray-700 rounded-lg font-semibold hover:bg-gray-200 transition-colors"
              >
                Save Results
              </button>
            </div>

            {/* Analysis Results */}
            <AnalysisResults analysis={analysis.result} />
          </div>
        )}

        {/* Empty State */}
        {!currentImage && !isAnalyzing && !hasResults && !hasError && (
          <div className="max-w-2xl mx-auto text-center">
            <div className="bg-white rounded-2xl shadow-lg p-12">
              <div className="text-6xl mb-6">🏏</div>
              <h3 className="text-2xl font-bold text-gray-900 mb-4">
                Ready to Improve Your Game?
              </h3>
              <p className="text-lg text-gray-600 mb-8">
                Get instant feedback on your batting technique from our AI coach. 
                Upload your photo above to get started!
              </p>
              
              {/* Quick Start Button */}
              <div className="inline-flex items-center px-6 py-3 bg-cricket-primary/10 text-cricket-primary rounded-lg">
                <span className="mr-2">👆</span>
                Click "Choose Photo" above to begin
              </div>
            </div>
          </div>
        )}
      </ResponsiveContainer>
    </div>
  );
};

export default ImageAnalysis;