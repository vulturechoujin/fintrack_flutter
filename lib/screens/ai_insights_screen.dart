import 'dart:convert';

import 'package:fintrack_flutter/base_class.dart';
import 'package:fintrack_flutter/service/base_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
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
  List<Insight> _insights=[];
  Future<void> _generateInsights() async {
    setState(() => _isLoading = true);

    await Future.delayed(const Duration(seconds: 2));
    bool succeeded = false;
    try{
      var response = await BaseClient().get('/ai/insight');
      var insightInJson = jsonDecode(response) as Map<String,dynamic>;
      var insight = Insight.fromJson(insightInJson);
      _insights.add(insight);
      succeeded = true;
    }catch(err){
      print(err);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to generate insights. Please try again.')),
        );
      }
    }
    setState(() {
      _isLoading = false;
      if (succeeded) _lastRunAt = DateTime.now();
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
              BoxShadow(color: Colors.black.withValues(alpha:0.08), blurRadius: 3, offset: const Offset(0, 1)),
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
        if (_insights.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha:0.08), blurRadius: 3, offset: const Offset(0, 1)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final section in _insights!) ...[
                  Text(
                    section.category.toUpperCase(),
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textGrey, letterSpacing: 0.5),
                  ),
                  const SizedBox(height: 8),
                  Markdown(
                    data: section.insightContent,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    styleSheet: MarkdownStyleSheet(
                      p: const TextStyle(fontSize: 13, color: Color(0xFF374151), height: 1.6),
                    ),
                  ),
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