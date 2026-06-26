import 'package:flutter/material.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';
import 'package:fintrack_flutter/utils/categories/header_childs.dart';

// TODO: replace mock with GET /categories/top?limit=4
// Expected response: [{"categoryName": "Food & Dining", "totalSpent": 245.8}, ...]
const List<Map<String, dynamic>> _mockTopCategories = [
  {'categoryName': 'Food & Dining',        'totalSpent': 245.8},
  {'categoryName': 'Transportation',        'totalSpent': 89.5},
  {'categoryName': 'Shopping & Retail',     'totalSpent': 156.2},
  {'categoryName': 'Healthcare & Medical',  'totalSpent': 78.9},
];

class TopCategory extends StatelessWidget {
  const TopCategory({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Top Categories',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _CategoryCard(data: _mockTopCategories[0])),
              const SizedBox(width: 12),
              Expanded(child: _CategoryCard(data: _mockTopCategories[1])),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _CategoryCard(data: _mockTopCategories[2])),
              const SizedBox(width: 12),
              Expanded(child: _CategoryCard(data: _mockTopCategories[3])),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final Map<String, dynamic> data;

  const _CategoryCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final name = data['categoryName'] as String;
    final amount = (data['totalSpent'] as num).toDouble();
    final emoji = categoryEmojis[name] ?? '📦';
    final color = categoryColors[name] ?? AppColors.primary;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusCard),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(emoji, style: const TextStyle(fontSize: 22)),
                ),
              ),
              const Icon(Icons.trending_up, size: 16, color: AppColors.textGrey),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            name,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textGrey,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            '\$${amount.toStringAsFixed(1)}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}