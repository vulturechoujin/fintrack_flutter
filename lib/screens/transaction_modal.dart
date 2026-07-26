import 'dart:ui';
import 'package:fintrack_flutter/base_class.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';

class TransactionModal extends StatefulWidget {
  final Function(Transaction)? onTransactionAdded;
  final Function(Transaction)? onTransactionUpdate;

  final Transaction? currentTransaction;
  const TransactionModal({
    super.key,
    this.onTransactionAdded,
    this.currentTransaction,
    this.onTransactionUpdate,
  });

  @override
  State<TransactionModal> createState() => _TransactionModalState();
}

class _TransactionModalState extends State<TransactionModal> {
  final List<Map<String, String>> categories = [
    {'name': 'Food & Dining', 'emoji': '🍜'},
    {'name': 'Transportation', 'emoji': '🚗'},
    {'name': 'Shopping & Retail', 'emoji': '🛍️'},
    {'name': 'Utilities & Services', 'emoji': '🎬'},
    {'name': 'Healthcare & Medical', 'emoji': '💊'},
    {'name': 'Entertainment & Recreation', 'emoji': '🛒'},
    {'name': 'Income', 'emoji': '💼'},
    {'name':'Charity & Donations','emoji':'🎁'},
    {'name':'Others','emoji':'📦'}
  ];

  bool _isExpense = true;
  final _merchantController = TextEditingController();
  final _amountController = TextEditingController();
  Map<String, String>? _selectedCategory;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  String? transactionId;
  String? bankAccountId;
  String? _errorMessage;
  @override
  void initState() {
    super.initState();
    if (widget.currentTransaction != null) {
      transactionId = widget.currentTransaction!.transactionId!;
      bankAccountId = widget.currentTransaction!.bankAccountId!;
      _merchantController.value = TextEditingValue(
        text: widget.currentTransaction!.merchantDescription,
      );
      _isExpense = widget.currentTransaction!.transferAmount < 0 ? true : false;
      _amountController.value = TextEditingValue(
        text: (widget.currentTransaction!.transferAmount).abs().toStringAsFixed(
          2,
        ),
      );
      _selectedDate = DateTime.parse(widget.currentTransaction!.transferDate);
      String currentCategory = widget.currentTransaction!.category;
      for (Map<String, String> category in categories) {
        if (currentCategory == category['name']) {
          _selectedCategory = category;
        }
      }
    }
  }

  @override
  void dispose() {
    _merchantController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  //Pick date and time for the transaction using showDatePicker and showTimePicker dialogs
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primaryDark),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primaryDark),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  //submit the transaction data to the backend or call the onTransactionAdded or onTransactionUpdate callback
  void _submit() {
    final merchant = _merchantController.text.trim();
    final amountText = _amountController.text.trim();
    if (merchant.isEmpty || amountText.isEmpty || _selectedCategory == null) {
      setState(() => _errorMessage = 'Please fill in all fields');
      return;
    }
    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      setState(() => _errorMessage = 'Please enter a valid amount');
      return;
    }
    setState(() => _errorMessage = null);

    final dateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );
    final transaction = Transaction(
      transactionId: transactionId,
      bankAccountId: bankAccountId,
      transferAmount: _isExpense == true ? -amount : amount,
      currency: 'SGD',
      transferDate: dateTime.toIso8601String(),
      merchantDescription: merchant,
      category: _selectedCategory!['name']!,
    );
    if (widget.onTransactionAdded != null) {
      widget.onTransactionAdded!(transaction);
    }
    if (widget.onTransactionUpdate != null){
      widget.onTransactionUpdate!(transaction);
    }
    Navigator.pop(context);
  }

  String get _formattedDate {
    final d = _selectedDate;
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  String get _formattedTime {
    final h = _selectedTime.hourOfPeriod == 0 ? 12 : _selectedTime.hourOfPeriod;
    final m = _selectedTime.minute.toString().padLeft(2, '0');
    final period = _selectedTime.period == DayPeriod.am ? 'AM' : 'PM';
    return '$h:$m $period';
  }

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // drag handle
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppColors.inputBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                //Differentiate between adding a new transaction and editing an existing one based on the presence of currentTransaction
                Text(
                  widget.currentTransaction == null
                      ? 'Add transaction'
                      : 'Edit Transaction',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 16),

                if (_errorMessage != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: TextStyle(color: Colors.red.shade700),
                    ),
                  ),

                // Expense / Income toggle
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.inputFill,
                    borderRadius: BorderRadius.circular(AppSizes.radiusButton),
                    border: Border.all(color: AppColors.inputBorder),
                  ),
                  child: Row(
                    children: [
                      _buildToggleOption('Expense', true),
                      _buildToggleOption('Income', false),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Merchant name
                _buildFieldLabel('Merchant name'),
                const SizedBox(height: 6),
                TextField(
                  controller: _merchantController,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textDark,
                  ),
                  decoration: _inputDecoration('e.g. UTown Starbucks'),
                ),
                const SizedBox(height: 12),

                // Amount
                _buildFieldLabel('Amount'),
                const SizedBox(height: 6),
                TextField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d+\.?\d{0,2}'),
                    ),
                  ],
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textDark,
                  ),
                  decoration: _inputDecoration('0.00'),
                ),
                const SizedBox(height: 12),

                // Category dropdown
                _buildFieldLabel('Category'),
                const SizedBox(height: 6),
                DropdownButtonFormField<Map<String, String>>(
                  initialValue: _selectedCategory,
                  hint: const Text(
                    'Select a category',
                    style: TextStyle(fontSize: 14, color: AppColors.textGrey),
                  ),
                  decoration: _inputDecoration(null).copyWith(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                  ),
                  items: categories.map((cat) {
                    return DropdownMenuItem(
                      value: cat,
                      child: Text(
                        '${cat['emoji']} ${cat['name']}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textDark,
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedCategory = value;
                    });
                  },
                ),
                const SizedBox(height: 12),

                // Date + Time row
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildFieldLabel('Date'),
                          const SizedBox(height: 6),
                          GestureDetector(
                            onTap: _pickDate,
                            child: _buildReadonlyField(
                              Icons.calendar_today_outlined,
                              _formattedDate,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildFieldLabel('Time'),
                          const SizedBox(height: 6),
                          GestureDetector(
                            onTap: _pickTime,
                            child: _buildReadonlyField(
                              Icons.access_time_outlined,
                              _formattedTime,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Save button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryDark,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppSizes.radiusButton,
                        ),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Save transaction',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  //Toggle option for selecting between Expense and Income transaction types
  Widget _buildToggleOption(String label, bool isExpense) {
    final selected = _isExpense == isExpense;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _isExpense = isExpense),
        child: Container(
          margin: const EdgeInsets.all(3),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.primaryDark : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.textGrey,
            ),
          ),
        ),
      ),
    );
  }

  //build text label for form fields
  Widget _buildFieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: AppColors.textGrey,
      ),
    );
  }

  //Decoration for input fields with consistent styling
  InputDecoration _inputDecoration(String? hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 14, color: AppColors.textGrey),
      filled: true,
      fillColor: AppColors.inputFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusButton),
        borderSide: const BorderSide(color: AppColors.inputBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusButton),
        borderSide: const BorderSide(color: AppColors.inputBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusButton),
        borderSide: const BorderSide(color: AppColors.primaryDark, width: 1.5),
      ),
    );
  }

  //build a readonly field with an icon and value (for date and time selection)
  Widget _buildReadonlyField(IconData icon, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(AppSizes.radiusButton),
        border: Border.all(color: AppColors.inputBorder),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppColors.textGrey),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, color: AppColors.textDark),
            ),
          ),
        ],
      ),
    );
  }
}