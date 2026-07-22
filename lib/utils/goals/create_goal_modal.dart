import 'dart:ui';
import 'package:fintrack_flutter/base_class.dart';
import 'package:flutter/material.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';
// Fixed swatch palette — keep in sync with any color picker used elsewhere for goals.
const List<String> goalColorPalette = [
  '#155DFC', // primary blue
  '#D4537E', // pink
  '#639922', // green
  '#BA7517', // amber
  '#7F77DD', // purple
  '#D85A30', // orange
];

/// Create/edit goal modal.
/// Pass an existing [goal] to pre-fill fields in edit mode (button label
/// switches to "Save changes" and a delete link appears).
/// [usedColors] lets the caller auto-assign the next unused palette color
/// for a brand-new goal.
class CreateGoalModal extends StatefulWidget {
  final Goal? goal;
  final List<String> usedColors;
  final void Function(Goal goal) onSave;
  final Future<void> Function(String goalId)? onDelete;

  const CreateGoalModal({
    super.key,
    this.goal,
    this.usedColors = const [],
    required this.onSave,
    this.onDelete,
  });

  @override
  State<CreateGoalModal> createState() => _CreateGoalModalState();
}

class _CreateGoalModalState extends State<CreateGoalModal> {
  late final TextEditingController _nameController;
  late final TextEditingController _targetAmountController;
  late final TextEditingController _startingAmountController;
  late String _selectedColor;
  DateTime? _targetDate;

  bool get _isEditing => widget.goal != null;

  @override
  void initState() {
    super.initState();
    final goal = widget.goal;
    _nameController = TextEditingController(text: goal?.goalName ?? '');
    _targetAmountController = TextEditingController(
      text: goal != null ? goal.targetAmount.toStringAsFixed(0) : '',
    );
    _startingAmountController = TextEditingController(
      text: goal != null ? goal.currentAmount.toStringAsFixed(0) : '',
    );
    _targetDate = goal?.targetDate;
    _selectedColor = goal?.colorHex ?? _nextAutoColor();
  }
  // @override
  // void dispose(){
  //   super.dispose();
  //   _nameController.dispose();
  //   _startingAmountController.dispose();
  //   _targetAmountController.dispose();    

  // }
  String _nextAutoColor() {
    for (final color in goalColorPalette) {
      if (!widget.usedColors.contains(color)) return color;
    }
    return goalColorPalette.first;
  }

  Color _parseColor(String hex) {
    final cleaned = hex.replaceFirst('#', '');
    return Color(int.parse('FF$cleaned', radix: 16));
  }

  double? get _suggestedMonthly {
    final target = double.tryParse(_targetAmountController.text);
    final starting = double.tryParse(_startingAmountController.text) ?? 0;
    if (target == null || _targetDate == null) return null;

    final now = DateTime.now();
    final monthsLeft =
        (_targetDate!.year - now.year) * 12 + (_targetDate!.month - now.month);
    if (monthsLeft <= 0) return null;

    final remaining = (target - starting).clamp(0, double.infinity);
    return remaining / monthsLeft;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate ?? DateTime.now().add(const Duration(days: 90)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
    );
    if (picked != null) {
      setState(() => _targetDate = picked);
    }
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  void _handleSave() {
    final name = _nameController.text.trim();
    final target = double.tryParse(_targetAmountController.text);
    final starting = double.tryParse(_startingAmountController.text) ?? 0;

    if (name.isEmpty || target == null || target <= 0 || _targetDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in name, target amount, and target date')),
      );
      return;
    }

    final goal = Goal(
      goalId: widget.goal?.goalId ?? '', // screen assigns a real id for new goals
      appAccountId: widget.goal?.appAccountId ?? '', // screen assigns the current user id
      goalName: name,
      colorHex: _selectedColor,
      targetAmount: target,
      currentAmount: _isEditing ? widget.goal!.currentAmount : starting,
      targetDate: _targetDate!,
      goalCreatedAt: widget.goal?.goalCreatedAt ?? DateTime.now(),
    );

    // Persisting this goal (create or update) is handled by the caller via onSave.
    widget.onSave(goal);
    Navigator.of(context).pop();
  }

  void _handleDelete() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Delete "${widget.goal!.goalName}"?'),
        content: Text(
          'You\'ve saved \$${widget.goal!.currentAmount.toStringAsFixed(0)} toward this goal. '
          'Deleting it removes the goal and its progress history. This can\'t be undone.\n\n'
          'This money stays in your total balance — only the goal tracker is removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: ()async{
              // Actual deletion (backend + local state) is handled by the caller via onDelete.
              widget.onDelete?.call(widget.goal!.goalId!);
              Navigator.of(context).pop();// close the edit modal first
            },
            child: const Text('Delete goal', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final suggested = _suggestedMonthly;

    return Stack(
      children: [
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
          child: Container(color: Colors.black.withOpacity(0.3)),
        ),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxWidth: 340),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _isEditing ? 'Edit goal' : 'New goal',
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.of(context).pop(),
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close, size: 16, color: AppColors.textGrey),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      const Text('Goal name', style: TextStyle(fontSize: 12, color: AppColors.textGrey)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _nameController,
                        decoration: _inputDecoration(),
                      ),

                      const SizedBox(height: 16),
                      const Text('Color', style: TextStyle(fontSize: 12, color: AppColors.textGrey)),
                      const SizedBox(height: 8),
                      Row(
                        children: goalColorPalette.map((hex) {
                          final selected = hex == _selectedColor;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedColor = hex),
                              child: Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: _parseColor(hex),
                                  shape: BoxShape.circle,
                                  border: selected
                                      ? Border.all(color: Colors.black87, width: 2)
                                      : null,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Target amount', style: TextStyle(fontSize: 12, color: AppColors.textGrey)),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: _targetAmountController,
                                  keyboardType: TextInputType.number,
                                  onChanged: (_) => setState(() {}),
                                  decoration: _inputDecoration(prefixText: '\$ '),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Target date', style: TextStyle(fontSize: 12, color: AppColors.textGrey)),
                                const SizedBox(height: 6),
                                GestureDetector(
                                  onTap: _pickDate,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: AppColors.inputBorder),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      _targetDate == null ? 'Select date' : _formatDate(_targetDate!),
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      if (!_isEditing) ...[
                        const SizedBox(height: 16),
                        const Text('Starting amount · optional', style: TextStyle(fontSize: 12, color: AppColors.textGrey)),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _startingAmountController,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          decoration: _inputDecoration(prefixText: '\$ '),
                        ),
                      ],

                      const SizedBox(height: 16),
                      if (suggested != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  'To hit this by ${_formatDate(_targetDate!)}, save',
                                  style: const TextStyle(fontSize: 12, color: AppColors.primary),
                                ),
                              ),
                              Text(
                                '\$${suggested.toStringAsFixed(0)}/mo',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _handleSave,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text(
                            _isEditing ? 'Save changes' : 'Create goal',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),

                      if (_isEditing) ...[
                        const SizedBox(height: 10),
                        Center(
                          child: TextButton(
                            onPressed: _handleDelete,
                            child: const Text('Delete goal', style: TextStyle(color: Colors.red, fontSize: 13)),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({String? prefixText}) {
    return InputDecoration(
      prefixText: prefixText,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.inputBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.inputBorder),
      ),
    );
  }
}