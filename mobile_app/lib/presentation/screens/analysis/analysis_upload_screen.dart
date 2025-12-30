import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../../providers/analysis_provider.dart';

class AnalysisUploadScreen extends StatefulWidget {
  const AnalysisUploadScreen({super.key});

  @override
  State<AnalysisUploadScreen> createState() => _AnalysisUploadScreenState();
}

class _AnalysisUploadScreenState extends State<AnalysisUploadScreen> {
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking image: $e')),
        );
      }
    }
  }

  Future<void> _uploadAndAnalyze() async {
    if (_selectedImage == null) return;

    final analysisProvider = Provider.of<AnalysisProvider>(context, listen: false);

    try {
      // Upload image and get analysis
      final analysis = await analysisProvider.uploadImage(
        imageFile: _selectedImage!,
        title: 'Cricket Shot Analysis',
      );

      if (!mounted) return;

      if (analysis != null) {
        // Navigate to results for all analyses (failed, incomplete, or completed)
        // The results screen will handle displaying appropriate warnings for failed/incomplete analyses
        Navigator.of(context).pushNamed(
          '/analysis-results',
          arguments: {
            'analysisId': analysis.id,
            'analysis': analysis,
          },
        );
      } else {
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(analysisProvider.errorMessage ?? 'Upload failed. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  // Cricket facts for engagement during analysis
  final List<String> _cricketFacts = [
    'The fastest recorded cricket ball was bowled at 161.3 km/h by Shoaib Akhtar.',
    'A cricket bat can weigh between 1.1 to 1.4 kg.',
    'The perfect batting stance includes a slight knee bend and weight on the balls of your feet.',
    'Proper head position is crucial - your eyes should be level and watching the ball.',
    'Follow-through is as important as the initial contact with the ball.',
    'Professional batsmen practice their shots over 10,000 times to perfect them.',
  ];

  String _getRandomCricketFact() {
    final random = DateTime.now().millisecondsSinceEpoch % _cricketFacts.length;
    return _cricketFacts[random];
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AnalysisProvider>(
      builder: (context, analysisProvider, _) {
        final isUploading = analysisProvider.isUploading;
        final uploadProgress = analysisProvider.uploadProgress;
        final analysisStatus = analysisProvider.analysisStatus;
        final analysisProgress = analysisProvider.analysisProgress;

        return Scaffold(
          appBar: AppBar(
            title: const Text('New Analysis'),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Instructions
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: Theme.of(context).primaryColor,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Tips for best results',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text('• Ensure good lighting'),
                        const Text('• Capture full batting stance'),
                        const Text('• Avoid blurry images'),
                        const Text('• Use side-angle view when possible'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Image Preview or Upload Button
                if (_selectedImage == null)
              GestureDetector(
                onTap: _showImageSourceDialog,
                child: Container(
                  height: 300,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).primaryColor,
                      width: 2,
                      style: BorderStyle.solid,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_a_photo,
                        size: 64,
                        color: Theme.of(context).primaryColor,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Tap to add image',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'From camera or gallery',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      _selectedImage!,
                      height: 300,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            setState(() {
                              _selectedImage = null;
                            });
                          },
                          icon: const Icon(Icons.close),
                          label: const Text('Remove'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _showImageSourceDialog,
                          icon: const Icon(Icons.swap_horiz),
                          label: const Text('Change'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            const SizedBox(height: 24),

                // Analyze Button
                if (_selectedImage != null)
                  ElevatedButton(
                    onPressed: isUploading ? null : _uploadAndAnalyze,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                    ),
                    child: isUploading
                        ? const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              ),
                              SizedBox(width: 12),
                              Text('Uploading...'),
                            ],
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.analytics),
                              SizedBox(width: 8),
                              Text('Analyze Technique'),
                            ],
                          ),
                  ),

                if (isUploading) ...[
                  const SizedBox(height: 16),
                  LinearProgressIndicator(value: uploadProgress),
                  const SizedBox(height: 8),
                  Text(
                    'Uploading: ${(uploadProgress * 100).toStringAsFixed(0)}%',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],

                // Analysis Progress Section
                if (analysisStatus == 'analyzing') ...[
                  const SizedBox(height: 24),
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 3,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Analyzing your technique...',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Step 1: Image preprocessing (30%)
                          _AnalysisStep(
                            label: 'Image preprocessing and pose detection',
                            completed: analysisProgress >= 30,
                            icon: Icons.image_search,
                          ),
                          const SizedBox(height: 12),

                          // Step 2: Technique scoring (60%)
                          _AnalysisStep(
                            label: 'Technique scoring and shot classification',
                            completed: analysisProgress >= 60,
                            icon: Icons.analytics,
                          ),
                          const SizedBox(height: 12),

                          // Step 3: Recommendations (90%)
                          _AnalysisStep(
                            label: 'Generating personalized recommendations',
                            completed: analysisProgress >= 90,
                            icon: Icons.lightbulb,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Cricket Fact
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.blue.shade100,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Colors.blue.shade700,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Did you know?',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.blue.shade900,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _getRandomCricketFact(),
                                style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 13,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

// Analysis Step Widget
class _AnalysisStep extends StatelessWidget {
  final String label;
  final bool completed;
  final IconData icon;

  const _AnalysisStep({
    required this.label,
    required this.completed,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Checkbox/Loading indicator
        SizedBox(
          width: 24,
          height: 24,
          child: completed
              ? Icon(
                  Icons.check_circle,
                  color: Colors.green.shade600,
                  size: 24,
                )
              : Container(
                  padding: const EdgeInsets.all(4),
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(
                      Theme.of(context).primaryColor,
                    ),
                  ),
                ),
        ),
        const SizedBox(width: 12),

        // Icon
        Icon(
          icon,
          size: 20,
          color: completed ? Colors.green.shade600 : Colors.grey,
        ),
        const SizedBox(width: 8),

        // Label
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: completed ? Colors.black87 : Colors.grey.shade600,
              fontWeight: completed ? FontWeight.w500 : FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}
