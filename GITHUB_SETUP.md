# GitHub Setup Guide

This guide will help you push your Cricket Analysis Platform to GitHub.

## Prerequisites

- Git installed on your system
- GitHub account created
- Repository created on GitHub (optional - can be created during push)

## Step-by-Step Instructions

### 1. Initialize Git Repository

```bash
cd D:\cricket
git init
```

### 2. Add All Files

```bash
git add .
```

### 3. Create Initial Commit

```bash
git commit -m "Initial commit: Cricket Analysis Platform with AI/ML capabilities"
```

### 4. Create GitHub Repository

Option A: **Using GitHub CLI** (recommended)
```bash
gh repo create cricket-analysis --public --source=. --remote=origin
git push -u origin main
```

Option B: **Using GitHub Web Interface**
1. Go to [GitHub](https://github.com/new)
2. Create a new repository named `cricket-analysis`
3. Don't initialize with README (we already have one)
4. Copy the repository URL

### 5. Connect to GitHub Repository

```bash
git remote add origin https://github.com/YOUR_USERNAME/cricket-analysis.git
git branch -M main
git push -u origin main
```

Replace `YOUR_USERNAME` with your actual GitHub username.

## Important Notes

### Files That Are NOT Committed (in .gitignore)

The following files/folders are excluded from Git and won't be uploaded to GitHub:

- `.env` files (contains sensitive API keys and credentials)
- `node_modules/` (large dependency folder - users will run `npm install`)
- `venv/` and `venv311/` (Python virtual environments)
- `build/` and `dist/` folders
- `uploads/` (user-uploaded videos)
- `logs/` (application logs)
- Temporary and cache files

### Large Files Warning

Some files might be too large for GitHub (>100MB):

- **ML Models** in `cricket_analysis_backend/models/`
  - `cricket_shot_classifier.h5`
  - `cricket_shot_classifier_fixed.h5`

**Options for handling large models:**

1. **Use Git LFS (Large File Storage)**
   ```bash
   git lfs install
   git lfs track "*.h5"
   git add .gitattributes
   git add cricket_analysis_backend/models/*.h5
   git commit -m "Add ML models with Git LFS"
   ```

2. **Host models separately**
   - Upload to cloud storage (AWS S3, Google Drive, etc.)
   - Update code to download models on first run
   - Add download instructions to README

3. **Exclude from repository** (recommended if models are very large)
   - Add to `.gitignore`:
     ```
     cricket_analysis_backend/models/*.h5
     ```
   - Provide download link in README
   - Users download separately after cloning

### Required Environment Variables

After cloning, users must create `.env` files from the `.env.example` templates:

**Backend** (`cricket_analysis_backend/.env`):
- `SECRET_KEY` - Generate with: `python -c "import secrets; print(secrets.token_urlsafe(32))"`
- `JWT_SECRET_KEY` - Generate with same command
- `MONGODB_URI` - MongoDB connection string
- `GEMINI_API_KEY` - Google Gemini API key

**Frontend** (`frontend/.env`):
- `VITE_API_BASE_URL` - Backend API URL (default: http://localhost:5000)

## Next Steps After Pushing

1. **Update Repository Settings**
   - Add description and tags on GitHub
   - Enable Issues and Discussions
   - Add topics: `cricket`, `ai`, `machine-learning`, `flutter`, `react`, `flask`

2. **Add Branch Protection**
   - Protect main branch
   - Require pull request reviews
   - Require status checks

3. **Set Up CI/CD** (Optional)
   - GitHub Actions for automated testing
   - Automatic deployment to staging/production

4. **Add Documentation**
   - API documentation
   - Deployment guides
   - Troubleshooting guide

5. **Create Releases**
   - Tag versions (v1.0.0, v1.1.0, etc.)
   - Write release notes
   - Attach pre-built binaries

## Useful Git Commands

```bash
# Check status
git status

# View commit history
git log --oneline

# Create a new branch
git checkout -b feature-name

# Push a branch
git push origin feature-name

# Pull latest changes
git pull origin main

# View remote repository
git remote -v
```

## Troubleshooting

### Issue: "File too large" error

**Solution**: Use Git LFS or exclude the file
```bash
git lfs install
git lfs track "*.h5"
```

### Issue: Accidentally committed .env file

**Solution**: Remove from Git history
```bash
git rm --cached .env
git commit -m "Remove .env from repository"
```

### Issue: Too many files to upload

**Solution**: Check .gitignore is working
```bash
git status
# Should not show node_modules, venv, etc.
```

## Security Checklist

Before pushing, ensure:

- [ ] No `.env` files are committed
- [ ] No API keys in code
- [ ] No database passwords in code
- [ ] `.gitignore` is properly configured
- [ ] Sensitive data is excluded
- [ ] `.env.example` has placeholder values only

## Support

If you encounter issues:
- Check [GitHub's documentation](https://docs.github.com/)
- Search [Stack Overflow](https://stackoverflow.com/questions/tagged/git)
- Ask in GitHub Discussions (once repository is created)

---

**Ready to share your Cricket Analysis Platform with the world!** 🚀
