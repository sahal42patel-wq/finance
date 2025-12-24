import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'expense_model.dart';
import 'expense_controller.dart';
import '../../core/constants/colors.dart';
import '../../core/services/secure_storage_service.dart';
import '../../features/notifications/notification_controller.dart';

class AddExpenseScreen extends ConsumerStatefulWidget {
  final String? initialTitle;
  final double? initialAmount;
  final String? initialImagePath;
  final String? initialCategory;

  const AddExpenseScreen({
    super.key,
    this.initialTitle,
    this.initialAmount,
    this.initialImagePath,
    this.initialCategory,
  });

  @override
  ConsumerState<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends ConsumerState<AddExpenseScreen> {
  late TextEditingController _titleController;
  late TextEditingController _amountController;
  String? _receiptPath;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle ?? '');
    _amountController = TextEditingController(
      text: widget.initialAmount?.toString() ?? '',
    );
    _receiptPath = widget.initialImagePath;
    if (widget.initialCategory != null &&
        _categories.contains(widget.initialCategory)) {
      _selectedCategory = widget.initialCategory!;
    }
  }

  DateTime _selectedDate = DateTime.now();
  String _selectedCategory = 'Food';

  final List<String> _categories = [
    'Food',
    'Transport',
    'Entertainment',
    'Shopping',
    'Health',
    'Other',
  ];

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _saveExpense() async {
    final title = _titleController.text;
    final amount = double.tryParse(_amountController.text);

    if (title.isEmpty || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid title and amount')),
      );
      return;
    }

    // Check Budget
    final storage = SecureStorageService();
    final budget = await storage.getMonthlyBudget();

    if (budget != null) {
      final expenses = ref.read(expenseListProvider);
      final now = DateTime.now();
      final currentMonthExpenses = expenses.where((e) {
        return e.date.year == now.year && e.date.month == now.month;
      });
      final currentTotal = currentMonthExpenses.fold(
        0.0,
        (sum, e) => sum + e.amount,
      );

      if (currentTotal + amount > budget) {
        // Trigger Notification
        ref
            .read(notificationProvider.notifier)
            .addNotification(
              "Budget Exceeded",
              "You have exceeded your monthly budget of ₹${budget.toStringAsFixed(0)}.",
            );

        // Show Popup
        if (mounted) {
          await showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text("⚠️ Budget Exceeded"),
              content: Text(
                "This expense puts you over your monthly limit of ₹${budget.toStringAsFixed(0)}.\n\nCurrent Total: ₹${currentTotal.toStringAsFixed(0)}\nNew Total: ₹${(currentTotal + amount).toStringAsFixed(0)}",
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text("Okay"),
                ),
              ],
            ),
          );
        }
      }
    }

    final expense = Expense(
      title: title,
      amount: amount,
      date: _selectedDate,
      category: _selectedCategory,
      receiptPath: _receiptPath,
    );

    ref.read(expenseListProvider.notifier).addExpense(expense);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Expense')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              if (_receiptPath != null)
                Container(
                  height: 200,
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    image: DecorationImage(
                      image: FileImage(File(_receiptPath!)),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _amountController,
                decoration: const InputDecoration(labelText: 'Amount'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Date: ${DateFormat('yyyy-MM-dd').format(_selectedDate)}',
                    ),
                  ),
                  TextButton(
                    onPressed: _pickDate,
                    child: const Text('Select Date'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                items: _categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (val) => setState(() => _selectedCategory = val!),
                decoration: const InputDecoration(labelText: 'Category'),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saveExpense,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryLight,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Save Expense'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
