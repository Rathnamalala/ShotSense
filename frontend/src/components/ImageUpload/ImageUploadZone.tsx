import { useCallback, useState } from 'react';
import { useDropzone } from 'react-dropzone';
import { validateImageFile, createImagePreview } from '../../utils';
import { ImageFile } from '../../types';
import toast from 'react-hot-toast';

interface ImageUploadZoneProps {
  onImageSelect: (image: ImageFile) => void;
  onImageClear: () => void;
  currentImage: ImageFile | null;
  isLoading?: boolean;
}

const ImageUploadZone = ({ 
  onImageSelect, 
  onImageClear, 
  currentImage, 
  isLoading = false 
}: ImageUploadZoneProps) => {
  const [dragActive, setDragActive] = useState(false);

  const onDrop = useCallback(async (acceptedFiles: File[]) => {
    if (acceptedFiles.length === 0) return;

    const file = acceptedFiles[0];
    
    // Validate the image
    const validation = validateImageFile(file);
    if (!validation.isValid) {
      toast.error(validation.error || 'Invalid file');
      return;
    }

    try {
      // Create preview
      const preview = await createImagePreview(file);
      
      const imageFile: ImageFile = {
        file,
        preview,
        name: file.name,
        size: file.size,
        type: file.type,
        uploadedAt: new Date().toISOString(),
      };

      onImageSelect(imageFile);
      toast.success('Image selected successfully!');
    } catch (error) {
      toast.error('Failed to process image');
    }
  }, [onImageSelect]);

  const { getRootProps, getInputProps, isDragActive } = useDropzone({
    onDrop,
    accept: {
      'image/*': ['.jpeg', '.jpg', '.png', '.gif']
    },
    multiple: false,
    disabled: isLoading,
    onDragEnter: () => setDragActive(true),
    onDragLeave: () => setDragActive(false),
  });

  if (currentImage) {
    return (
      <div className="relative">
        <div className="relative rounded-xl overflow-hidden bg-gray-100 border-2 border-gray-200">
          <img
            src={currentImage.preview}
            alt={currentImage.name}
            className="w-full h-64 sm:h-80 object-contain"
          />
          
          {/* Image overlay */}
          <div className="absolute inset-0 bg-black bg-opacity-0 hover:bg-opacity-20 transition-all duration-200 flex items-center justify-center opacity-0 hover:opacity-100">
            <button
              onClick={onImageClear}
              disabled={isLoading}
              className="bg-red-500 hover:bg-red-600 text-white px-4 py-2 rounded-lg font-medium transition-colors disabled:opacity-50"
            >
              Remove Image
            </button>
          </div>
        </div>

        {/* Image info */}
        <div className="mt-4 p-4 bg-gray-50 rounded-lg">
          <div className="flex items-center justify-between">
            <div>
              <p className="font-medium text-gray-900 truncate">{currentImage.name}</p>
              <p className="text-sm text-gray-500">
                {(currentImage.size / (1024 * 1024)).toFixed(2)} MB
              </p>
            </div>
            <div className="flex items-center space-x-2">
              <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-green-100 text-green-800">
                ✓ Ready for Analysis
              </span>
            </div>
          </div>
        </div>
      </div>
    );
  }

  return (
    <div
      {...getRootProps()}
      className={`relative border-2 border-dashed rounded-xl p-8 text-center cursor-pointer transition-all duration-200 ${
        isDragActive || dragActive
          ? 'border-cricket-primary bg-cricket-primary/5 scale-[1.02]'
          : 'border-gray-300 hover:border-cricket-primary hover:bg-gray-50'
      } ${isLoading ? 'opacity-50 cursor-not-allowed' : ''}`}
    >
      <input {...getInputProps()} />
      
      <div className="space-y-4">
        {/* Upload icon */}
        <div className={`mx-auto w-16 h-16 rounded-full flex items-center justify-center transition-colors ${
          isDragActive || dragActive
            ? 'bg-cricket-primary text-white'
            : 'bg-gray-100 text-gray-400'
        }`}>
          <svg className="w-8 h-8" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M7 16a4 4 0 01-.88-7.903A5 5 0 1115.9 6L16 6a5 5 0 011 9.9M15 13l-3-3m0 0l-3 3m3-3v12" />
          </svg>
        </div>

        {/* Text content */}
        <div>
          <h3 className={`text-lg font-semibold mb-2 transition-colors ${
            isDragActive || dragActive ? 'text-cricket-primary' : 'text-gray-900'
          }`}>
            {isDragActive ? 'Drop your batting image here' : 'Upload Batting Image'}
          </h3>
          
          <p className="text-gray-600 mb-4">
            Drag and drop an image or{' '}
            <span className="text-cricket-primary font-medium">browse files</span>
          </p>

          <div className="space-y-2 text-sm text-gray-500">
            <p>Supported formats: JPEG, PNG, GIF</p>
            <p>Maximum size: 10MB</p>
          </div>
        </div>

        {/* Cricket tips */}
        <div className="mt-6 p-4 bg-cricket-primary/5 rounded-lg border border-cricket-primary/20">
          <h4 className="text-sm font-semibold text-cricket-primary mb-2 flex items-center">
            <span className="mr-2">💡</span>
            Tips for Best Results
          </h4>
          <ul className="text-xs text-gray-600 space-y-1 text-left">
            <li>• Ensure good lighting and clear image quality</li>
            <li>• Capture the full batting stance or shot</li>
            <li>• Avoid blurry or heavily shadowed images</li>
            <li>• Side-on view works best for technique analysis</li>
          </ul>
        </div>
      </div>

      {isLoading && (
        <div className="absolute inset-0 bg-white bg-opacity-75 flex items-center justify-center rounded-xl">
          <div className="flex items-center space-x-2">
            <div className="animate-spin rounded-full h-6 w-6 border-b-2 border-cricket-primary"></div>
            <span className="text-cricket-primary font-medium">Processing...</span>
          </div>
        </div>
      )}
    </div>
  );
};

export default ImageUploadZone;