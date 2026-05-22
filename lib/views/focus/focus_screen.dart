import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/services/notification_service.dart';
import '../../core/theme/app_theme.dart';
import '../../viewmodels/study_viewmodel.dart';
import '../../widgets/glass_card.dart';

class FocusScreen extends StatefulWidget {
  const FocusScreen({super.key});

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  Timer? _timer;
  int _totalSeconds = 25 * 60;
  int _remainingSeconds = 25 * 60;
  bool _running = false;
  bool _breakMode = false;
  bool _fullscreen = false;
  bool _focusMusic = false;
  String _category = 'Programming';

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final study = context.watch<StudyViewModel>();
    final quote = AppConstants
        .focusQuotes[DateTime.now().minute % AppConstants.focusQuotes.length];
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');

    return Scaffold(
      appBar: _fullscreen
          ? null
          : AppBar(
              title: const Text('Focus Mode'),
              actions: [
                IconButton(
                  tooltip: 'Fullscreen',
                  onPressed: () => setState(() => _fullscreen = true),
                  icon: const Icon(Icons.fullscreen_rounded),
                ),
              ],
            ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  if (_fullscreen)
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        tooltip: 'Exit fullscreen',
                        onPressed: () => setState(() => _fullscreen = false),
                        icon: const Icon(Icons.fullscreen_exit_rounded),
                      ),
                    ),
                  GlassCard(
                    gradient: _breakMode
                        ? const LinearGradient(
                            colors: [AppTheme.mint, AppTheme.cyan],
                          )
                        : AppTheme.premiumGradient(opacity: 0.96),
                    child: Column(
                      children: [
                        Text(
                          _breakMode ? 'Break Timer' : 'Deep Focus',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: Colors.white70,
                                    fontWeight: FontWeight.w800,
                                  ),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: min(
                            MediaQuery.of(context).size.width - 80,
                            260,
                          ),
                          height: min(
                            MediaQuery.of(context).size.width - 80,
                            260,
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              CircularProgressIndicator(
                                value: 1 - (_remainingSeconds / _totalSeconds),
                                strokeWidth: 14,
                                backgroundColor: Colors.white24,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                              Center(
                                child: Text(
                                  '$minutes:$seconds',
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayMedium
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w900,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          quote,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 22),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            FilledButton.icon(
                              onPressed: _running ? _pause : _start,
                              icon: Icon(
                                _running
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                              ),
                              label: Text(_running ? 'Pause' : 'Start'),
                            ),
                            OutlinedButton.icon(
                              onPressed: _reset,
                              icon: const Icon(Icons.restart_alt_rounded),
                              label: const Text('Reset'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  GlassCard(
                    child: Column(
                      children: [
                        SegmentedButton<int>(
                          segments: const [
                            ButtonSegment(
                              value: 25,
                              label: Text('25m'),
                              icon: Icon(Icons.timer_rounded),
                            ),
                            ButtonSegment(
                              value: 45,
                              label: Text('45m'),
                              icon: Icon(Icons.hourglass_bottom_rounded),
                            ),
                            ButtonSegment(
                              value: 5,
                              label: Text('Break'),
                              icon: Icon(Icons.coffee_rounded),
                            ),
                          ],
                          selected: {_totalSeconds ~/ 60},
                          onSelectionChanged: _running
                              ? null
                              : (value) {
                                  final minutes = value.first;
                                  setState(() {
                                    _breakMode = minutes == 5;
                                    _totalSeconds = minutes * 60;
                                    _remainingSeconds = _totalSeconds;
                                  });
                                },
                        ),
                        const SizedBox(height: 12),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Focus music mode'),
                          subtitle: Text(
                            _focusMusic
                                ? 'Lo-fi ambience enabled'
                                : 'Quiet mode',
                          ),
                          value: _focusMusic,
                          onChanged: (value) =>
                              setState(() => _focusMusic = value),
                        ),
                        DropdownButtonFormField<String>(
                          initialValue: _category,
                          decoration: const InputDecoration(
                            labelText: 'Session category',
                            prefixIcon: Icon(Icons.category_rounded),
                          ),
                          items: AppConstants.categories
                              .map(
                                (category) => DropdownMenuItem(
                                  value: category,
                                  child: Text(category),
                                ),
                              )
                              .toList(),
                          onChanged: (value) =>
                              setState(() => _category = value ?? _category),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  GlassCard(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _FocusStat(
                          label: 'Today',
                          value: '${study.studyMinutesToday}m',
                        ),
                        _FocusStat(
                          label: 'Sessions',
                          value: '${study.sessions.length}',
                        ),
                        _FocusStat(
                          label: 'Score',
                          value: study.focusScore.round().toString(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _start() {
    setState(() => _running = true);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (_remainingSeconds <= 1) {
        timer.cancel();
        setState(() {
          _remainingSeconds = 0;
          _running = false;
        });
        if (!_breakMode) {
          await context.read<StudyViewModel>().completeFocusSession(
                minutes: _totalSeconds ~/ 60,
                category: _category,
              );
        }
        if (mounted) {
          await context.read<NotificationService>().showDeadlineReminder(
                title:
                    _breakMode ? 'Break finished' : 'Focus session completed',
                body: _breakMode
                    ? 'Ready for the next study block?'
                    : 'Great work. Log your notes while the idea is fresh.',
              );
        }
        return;
      }
      setState(() => _remainingSeconds--);
    });
  }

  void _pause() {
    _timer?.cancel();
    setState(() => _running = false);
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _remainingSeconds = _totalSeconds;
    });
  }
}

class _FocusStat extends StatelessWidget {
  const _FocusStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
        ),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
