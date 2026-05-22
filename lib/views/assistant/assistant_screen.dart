import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../viewmodels/study_viewmodel.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/section_header.dart';

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final _controller = TextEditingController(
    text:
        'Flutter uses widgets, state management, async services, and platform channels to create cross-platform apps.',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final study = context.watch<StudyViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('AI Assistant')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GlassCard(
            gradient: AppTheme.premiumGradient(opacity: 0.95),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.auto_awesome_rounded,
                  color: Colors.white,
                  size: 34,
                ),
                const SizedBox(height: 12),
                Text(
                  'Study Copilot',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'OpenAI-compatible service with local fallback for offline demos.',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            minLines: 6,
            maxLines: 10,
            decoration: const InputDecoration(
              labelText: 'Paste topic or notes',
              alignLabelWithHint: true,
              prefixIcon: Icon(Icons.article_rounded),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: study.isBusy
                    ? null
                    : () => study.generateSummary(_controller.text),
                icon: const Icon(Icons.summarize_rounded),
                label: const Text('Summary'),
              ),
              FilledButton.icon(
                onPressed: study.isBusy
                    ? null
                    : () => study.generateQuiz(_controller.text),
                icon: const Icon(Icons.quiz_rounded),
                label: const Text('Quiz'),
              ),
              OutlinedButton.icon(
                onPressed:
                    study.isBusy ? null : () => study.explain(_controller.text),
                icon: const Icon(Icons.lightbulb_rounded),
                label: const Text('Explain'),
              ),
              OutlinedButton.icon(
                onPressed: study.isBusy ? null : study.generateStudyPlan,
                icon: const Icon(Icons.map_rounded),
                label: const Text('Plan'),
              ),
              OutlinedButton.icon(
                onPressed: study.isBusy ? null : study.motivation,
                icon: const Icon(Icons.psychology_alt_rounded),
                label: const Text('Motivate'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'AI Output'),
          const SizedBox(height: 8),
          GlassCard(
            child: study.isBusy
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(28),
                      child: CircularProgressIndicator(),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        study.aiOutput ??
                            'Choose an AI action to generate learning support.',
                      ),
                      if (study.quiz.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        for (var i = 0; i < study.quiz.length; i++)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(child: Text('${i + 1}')),
                            title: Text(study.quiz[i]),
                          ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
