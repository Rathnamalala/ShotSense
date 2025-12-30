# ML Models for Cricket Shot Classification

This directory contains the trained machine learning models required for cricket shot classification and analysis.

## Required Models

The following model files are NOT included in the Git repository due to their large size:

### 1. Cricket Shot Classifier (Required)
- **File**: `cricket_shot_classifier.h5` or `cricket_shot_classifier_fixed.h5`
- **Size**: ~73 MB (main) or ~25 MB (fixed version)
- **Purpose**: Deep learning model for classifying cricket shots
- **Format**: Keras/TensorFlow H5 format

## Download Instructions

### Option 1: Download from Cloud Storage (Recommended)

**You need to upload your models to a cloud storage service and update this section with the download link.**

```bash
# Navigate to the models directory
cd cricket_analysis_backend/models

# Download the model (replace with your actual download link)
# Example using wget:
wget https://your-cloud-storage-link.com/cricket_shot_classifier.h5

# Or using curl:
curl -O https://your-cloud-storage-link.com/cricket_shot_classifier.h5
```

### Option 2: Copy from Local Backup

If you have the models locally:

```bash
# Copy from your backup location to the models directory
cp /path/to/your/backup/cricket_shot_classifier.h5 cricket_analysis_backend/models/
```

### Option 3: Train Your Own Models

If you want to train models from scratch, see the training documentation (coming soon).

## Verification

After downloading, verify the models are in place:

```bash
ls -lh cricket_analysis_backend/models/*.h5
```

You should see:
- `cricket_shot_classifier.h5` (~73 MB)
- OR `cricket_shot_classifier_fixed.h5` (~25 MB)

## Model Files Included in Repository

The following files ARE included in the repository:

- `class_names.json` - List of cricket shot class names
- `shot_standards.json` - Standard reference data for shots
- `.gitkeep` - Placeholder to maintain directory structure

## Troubleshooting

### Models not loading?

1. **Check file path**: Ensure models are in `cricket_analysis_backend/models/`
2. **Check file permissions**: Make sure files are readable
3. **Check file integrity**: Verify file size matches expected size
4. **Check dependencies**: Ensure TensorFlow 2.13+ is installed

### Error: "No such file or directory"

Make sure you're in the correct directory:
```bash
pwd  # Should show: /path/to/cricket/cricket_analysis_backend/models
```

### Error: "Model file corrupted"

Re-download the models or restore from backup.

## Important Notes

- **DO NOT** commit `.h5` files to Git
- Models are excluded in `.gitignore`
- Models must be downloaded separately by each developer
- Keep a secure backup of your trained models

## Cloud Storage Recommendations

Upload your models to one of these services:

1. **Google Drive** - Easy sharing with download links
2. **Dropbox** - Direct download links available
3. **AWS S3** - Professional cloud storage
4. **GitHub Releases** - Can be attached to releases (< 100MB)
5. **Hugging Face Model Hub** - Ideal for ML models

## Next Steps

Once models are in place:

1. Verify models are loaded: Check backend logs on startup
2. Test classification endpoint: Use Postman collection
3. Run tests: `pytest tests/`

---

For questions or issues with models, please:
- Check the main README.md
- Open an issue on GitHub
- Contact the development team
