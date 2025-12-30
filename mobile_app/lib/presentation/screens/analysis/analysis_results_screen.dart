import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/analysis_provider.dart';
import '../../../data/models/analysis_model.dart';

class AnalysisResultsScreen extends StatefulWidget {
  final AnalysisModel analysis;

  const AnalysisResultsScreen({
    super.key,
    required this.analysis,
  });

  @override
  State<AnalysisResultsScreen> createState() => _AnalysisResultsScreenState();
}

class _AnalysisResultsScreenState extends State<AnalysisResultsScreen> {
  // AI coaching and analysis reuse removed per product decision - keep results read-only on mobile

  @override
  Widget build(BuildContext context) {
    // Always show results, regardless of status
    // Display warning banner for failed or incomplete analyses
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analysis Results'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              // TODO: Implement share functionality
            },
          ),
          IconButton(
            icon: const Icon(Icons.bookmark_outline),
            onPressed: () {
              // TODO: Implement save to favorites
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image display removed on mobile (images are not stored locally in the app).
            // If you later want a lightweight placeholder, we can add a static asset here.

            // Warning banner for failed or incomplete analyses
            if (widget.analysis.isFailed || !widget.analysis.isCompleted || widget.analysis.overallScore == null) ...[
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: widget.analysis.isFailed ? Colors.red.shade50 : Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: widget.analysis.isFailed ? Colors.red.shade200 : Colors.orange.shade200,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      widget.analysis.isFailed ? Icons.error_outline : Icons.warning_amber_rounded,
                      color: widget.analysis.isFailed ? Colors.red.shade700 : Colors.orange.shade700,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.analysis.isFailed ? 'Analysis Failed' : 'Analysis Incomplete',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: widget.analysis.isFailed ? Colors.red.shade900 : Colors.orange.shade900,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.analysis.isFailed
                                ? (widget.analysis.errorMessage ?? 'The image could not be analyzed properly. Some data may be missing or incomplete.')
                                : 'This analysis is still processing or has missing data. Some information may not be available yet.',
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontSize: 14,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Status: ${widget.analysis.status}',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 13,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Overall Score Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    // Shot type with confidence badge
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            _getShotDisplayName(widget.analysis.shotClassification?.predictedShot),
                            style: Theme.of(context).textTheme.headlineSmall,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${((widget.analysis.shotClassification?.confidence ?? 0) * 100).toStringAsFixed(0)}%',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blue.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'confidence',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 150,
                          height: 150,
                          child: CircularProgressIndicator(
                            value: widget.analysis.overallScore != null
                                ? widget.analysis.overallScore!.toInt() / 100
                                : 0,
                            strokeWidth: 12,
                            backgroundColor: Colors.grey.withAlpha((0.2 * 255).round()),
                            valueColor: AlwaysStoppedAnimation(
                              widget.analysis.overallScore != null
                                  ? _getScoreColor(widget.analysis.overallScore!.toInt())
                                  : Colors.grey,
                            ),
                          ),
                        ),
                        Column(
                          children: [
                            Text(
                              widget.analysis.overallScore != null
                                  ? '${widget.analysis.overallScore!.toInt()}'
                                  : 'N/A',
                              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: widget.analysis.overallScore != null
                                    ? _getScoreColor(widget.analysis.overallScore!.toInt())
                                    : Colors.grey,
                              ),
                            ),
                            Text(
                              'Overall Score',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      widget.analysis.overallScore != null
                          ? _getScoreMessage(widget.analysis.overallScore!.toInt())
                          : 'Score not available. Please try analyzing again.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: widget.analysis.overallScore == null ? Colors.grey : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Compact header that mirrors the website
            Center(
              child: Column(
                children: [
                  const Text('🏏', style: TextStyle(fontSize: 28)),
                  const SizedBox(height: 6),
                  Text('AI Cricket Analysis', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text('Upload your batting photo and get instant professional feedback', style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Key results (score + shot type + confidence) — compact card like website
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  colors: [Colors.deepPurple.shade400, Colors.purple.shade600],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 18.0, horizontal: 16.0),
                child: Column(
                  children: [
                    // Top row: small star label and score
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('⭐', style: TextStyle(fontSize: 18, color: Colors.white)),
                        const SizedBox(width: 8),
                        Text(
                          widget.analysis.overallScore != null ? '${widget.analysis.overallScore!.toInt()}' : 'N/A',
                          style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('Overall Score', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70)),
                    const SizedBox(height: 12),

                    // Shot type + confidence
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('💪', style: TextStyle(fontSize: 20, color: Colors.white)),
                        const SizedBox(width: 8),
                        Text(
                          _getShotDisplayName(widget.analysis.shotType),
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        if (widget.analysis.shotClassification != null &&
                            widget.analysis.shotClassification!.predictedShot.toLowerCase() != 'unknown')
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${((widget.analysis.shotClassification?.confidence ?? 0) * 100).toStringAsFixed(0)}% confidence',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            
            // Personalized Feedback header (show exactly two sentences like website)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text('💡', style: TextStyle(fontSize: 20)),
                        const SizedBox(width: 8),
                        Text('Personalized Feedback', style: Theme.of(context).textTheme.titleMedium),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Consumer<AnalysisProvider>(builder: (context, provider, _) {
                      // Prefer AI feedback from provider if available, else fall back to analysis summary
                      String text = '';
                      if (provider.currentFeedback?.executiveSummary != null && provider.currentFeedback!.executiveSummary!.trim().isNotEmpty) {
                        text = provider.currentFeedback!.executiveSummary!;
                      } else if (provider.currentFeedback?.overallAssessment?.summary != null && provider.currentFeedback!.overallAssessment!.summary!.trim().isNotEmpty) {
                        text = provider.currentFeedback!.overallAssessment!.summary!;
                      } else {
                        text = widget.analysis.analysisSummary ?? '';
                      }

                      // Extract first two sentences
                      final sentences = text.split(RegExp(r'(?<=[.!?])\s+')).map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
                      if (sentences.isEmpty) {
                        return Text('AI-powered recommendations for your technique', style: Theme.of(context).textTheme.bodyMedium);
                      }

                      final display = sentences.length <= 2 ? sentences.join(' ') : '${sentences[0]} ${sentences[1]}';
                      return Text(display.trim(), style: Theme.of(context).textTheme.bodyMedium);
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Sections list (expandable) mirroring website sections
            ExpansionTile(
              title: const Text('🎯 Performance Assessment'),
              children: [
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Text(widget.analysis.overallScore != null ? _getScoreMessage(widget.analysis.overallScore!.toInt()) : 'No performance summary available.'),
                ),
              ],
            ),
            ExpansionTile(
              title: const Text('👁️ Visual Observation'),
              children: [
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Text(widget.analysis.poseData?.overallConfidence != null
                      ? 'Pose confidence: ${(widget.analysis.poseData!.overallConfidence! * 100).toStringAsFixed(0)}%'
                      : 'Visual observations are included in the detailed feedback.'),
                ),
              ],
            ),
            const ExpansionTile(
              title: Text('⚙️ Power Analysis'),
              children: [
                Padding(padding: EdgeInsets.all(12.0), child: Text('Power metrics and swing velocity are available in the detailed view.')),
              ],
            ),
            ExpansionTile(
              title: const Text('📐 Key Angles'),
              children: [
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: widget.analysis.angleAnalysis != null
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (widget.analysis.angleAnalysis!.batSwingAngle != null)
                              Text('Bat swing angle: ${widget.analysis.angleAnalysis!.batSwingAngle!.toStringAsFixed(1)}°'),
                            if (widget.analysis.angleAnalysis!.battingStanceAngle != null)
                              Text('Stance angle: ${widget.analysis.angleAnalysis!.battingStanceAngle!.toStringAsFixed(1)}°'),
                          ],
                        )
                      : const Text('Key angle measurements are not available for this analysis.'),
                ),
              ],
            ),
            ExpansionTile(
              title: const Text('🎯 Focus Areas'),
              children: [Padding(padding: const EdgeInsets.all(12.0), child: Text(widget.analysis.analysisSummary ?? 'Focus areas will be suggested here.'))],
            ),
            const ExpansionTile(
              title: Text('📅 Practice Focus'),
              children: [Padding(padding: EdgeInsets.all(12.0), child: Text('Suggested practice drills and focus areas are available.'))],
            ),
            const ExpansionTile(
              title: Text('💚 Encouragement'),
              children: [Padding(padding: EdgeInsets.all(12.0), child: Text('Great work — keep practicing and you will improve!'))],
            ),
            const ExpansionTile(
              title: Text('🛡️ Safety Note'),
              children: [Padding(padding: EdgeInsets.all(12.0), child: Text('Always warm up before practicing and use appropriate protective equipment.'))],
            ),
            const ExpansionTile(
              title: Text('🏏 Equipment'),
              children: [Padding(padding: EdgeInsets.all(12.0), child: Text('Ensure your bat and protective gear fit correctly for safe practice.'))],
            ),
            const SizedBox(height: 12),
            // Action Buttons removed: Analyze Another Photo and Save Results are not available on mobile

            // AI Coaching removed: mobile app will not fetch or display AI coaching feedback

            // Single Close action (mobile is read-only for results)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.close),
                label: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  

  String _getShotDisplayName(String? shotName) {
    if (shotName == null || shotName.isEmpty) {
      return 'Analyzing Shot...';
    }
    if (shotName.toLowerCase() == 'unknown') {
      return 'Cricket Shot';
    }
    return shotName;
  }

  Color _getScoreColor(int score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.orange;
    return Colors.red;
  }

  String _getScoreMessage(int score) {
    if (score >= 80) return 'Excellent technique! Keep up the great work.';
    if (score >= 60) return 'Good technique with room for improvement.';
    return 'Needs improvement. Focus on the recommendations below.';
  }
}


// AI feedback UI removed from mobile. Kept server/provider code intact for backend usage.
