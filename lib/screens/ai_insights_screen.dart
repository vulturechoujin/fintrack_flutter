import 'package:flutter/material.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';
import 'package:fintrack_flutter/utils/base_screen.dart';

class AiInsightSection {
  final String label;
  final String content;
  const AiInsightSection({required this.label, required this.content});
}

class AiInsightsScreen extends StatefulWidget {
  const AiInsightsScreen({super.key});

  @override
  State<AiInsightsScreen> createState() => _AiInsightsScreenState();
}

class _AiInsightsScreenState extends State<AiInsightsScreen> {
  bool _isLoading = false;
  DateTime? _lastRunAt;
  List<AiInsightSection>? _insights;

  // TODO: Replace with POST /ai/insights — send user's transactions + goals,
  // expect back a structured response (list of {label, content} sections)
  // rather than one free-form blob, so the UI can render labeled sections.
  Future<void> _generateInsights() async {
    setState(() => _isLoading = true);

    await Future.delayed(const Duration(seconds: 2)); // TODO: real Gemini call

    setState(() {
      _isLoading = false;
      _lastRunAt = DateTime.now();
      _insights = const [
        AiInsightSection(
          label: 'Spending pattern',
          content: 'Food and dining made up 34% of spending this month, up from 22% last month, mostly driven by weekday lunches near campus.',
        ),
        AiInsightSection(
          label: 'Goal progress',
          content: 'Emergency fund growth has slowed over the past three weeks. At the current pace it will miss its target date by about two months.',
        ),
        AiInsightSection(
          label: 'Suggestion',
          content: 'Shifting 10% of the dining budget toward the emergency fund would bring it back on track without a big lifestyle change.',
        ),
      ];
    });
  }

  String get _lastRunLabel {
    if (_lastRunAt == null) return 'Not run yet';
    final diff = DateTime.now().difference(_lastRunAt!);
    if (diff.inMinutes < 1) return 'Last run just now';
    if (diff.inMinutes < 60) return 'Last run ${diff.inMinutes}m ago';
    return 'Last run ${diff.inHours}h ago';
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreenLayout(
      title: 'AI Insights',
      onBackPress: () => Navigator.maybePop(context),
      bodyChildren: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 3, offset: const Offset(0, 1)),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F1FB),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.auto_awesome, color: Color(0xFF185FA5), size: 16),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Generate insights', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textDark)),
                    Text(_lastRunLabel, style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: _isLoading ? null : _generateInsights,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 14, height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Run', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (_insights != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 3, offset: const Offset(0, 1)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final section in _insights!) ...[
                  Text(
                    section.label.toUpperCase(),
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textGrey, letterSpacing: 0.5),
                  ),
                  const SizedBox(height: 8),
                  Text(section.content, style: const TextStyle(fontSize: 13, color: Color(0xFF374151), height: 1.6)),
                  const SizedBox(height: 16),
                ],
                Center(
                  child: GestureDetector(
                    onTap: _isLoading ? null : _generateInsights,
                    child: const Text('Regenerate', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary)),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}