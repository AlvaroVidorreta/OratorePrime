import 'package:flutter/material.dart';
import '../models/models.dart';
import 'widgets.dart';

/// Example usage of the reusable UI components
class WidgetExampleScreen extends StatelessWidget {
  const WidgetExampleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Sample data for demonstration
    final sampleAnalysisResult = AnalysisResult(
      overallScore: 85,
      structure: const ScoreDetail(score: 80, feedback: 'Good structure'),
      clarity: const ScoreDetail(score: 90, feedback: 'Very clear'),
      fluency: const ScoreDetail(score: 85, feedback: 'Smooth delivery'),
      fillerWords: const FillerWordsAnalysis(count: 3, examples: ['eh', 'um']),
      pauses: const PauseAnalysis(longPausesCount: 2, averageGapSeconds: 1.5),
      suggestions: const ['Practice more transitions', 'Reduce filler words'],
    );

    final sampleSession = PracticeSession(
      id: 'sample-1',
      mode: PracticeMode.free,
      duration: SessionDuration.medium,
      difficulty: DifficultyLevel.moderate,
      topic: 'Technology in Education',
      transcript: 'This is a sample transcript...',
      feedback: sampleAnalysisResult,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Widget Examples'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Practice Mode Cards
            const Text(
              'Practice Mode Cards',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 1.2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: PracticeMode.values.map((mode) {
                return PracticeModeCard(
                  mode: mode,
                  isSelected: mode == PracticeMode.free,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Selected ${mode.title}')),
                    );
                  },
                );
              }).toList(),
            ),
            
            const SizedBox(height: 32),
            
            // Recording Visualizer
            const Text(
              'Recording Visualizer',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const RecordingVisualizer(
              isRecording: false,
              amplitude: 0.0,
            ),
            
            const SizedBox(height: 16),
            
            const RecordingVisualizer(
              isRecording: true,
              amplitude: 0.7,
            ),
            
            const SizedBox(height: 32),
            
            // Feedback Score Card
            const Text(
              'Feedback Score Card',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            FeedbackScoreCard(
              analysisResult: sampleAnalysisResult,
              showAnimation: false, // Disable animation for example
            ),
            
            const SizedBox(height: 32),
            
            // Session History Tiles
            const Text(
              'Session History Tiles',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SessionHistoryTile(
              session: sampleSession,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Session tapped')),
                );
              },
            ),
            
            SessionHistoryTile(
              session: sampleSession.copyWith(
                mode: PracticeMode.debate,
                feedback: null, // Incomplete session
                transcript: null,
              ),
              showDeleteButton: true,
              onDelete: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Delete tapped')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}