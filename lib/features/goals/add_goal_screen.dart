import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'goal_model.dart';
import 'goal_controller.dart';
import '../../core/constants/colors.dart';

class AddGoalScreen extends ConsumerStatefulWidget {
  const AddGoalScreen({super.key});

  @override
  ConsumerState<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends ConsumerState<AddGoalScreen> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _savedController = TextEditingController(text: '0');
  DateTime _targetDate = DateTime.now().add(const Duration(days: 365));

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _targetDate = picked);
    }
  }

  void _saveGoal() {
    final title = _titleController.text;
    final target = double.tryParse(_amountController.text);
    final saved = double.tryParse(_savedController.text) ?? 0;

    if (title.isEmpty || target == null || target <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid details')),
      );
      return;
    }

    final months = _targetDate.difference(DateTime.now()).inDays / 30;
    final remaining = target - saved;
    final monthlyContribution = months > 0 ? remaining / months : remaining;

    final goal = Goal(
      title: title,
      targetAmount: target,
      savedAmount: saved,
      targetDate: _targetDate,
      monthlyContribution: monthlyContribution,
    );

    ref.read(goalListProvider.notifier).addGoal(goal);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Goal')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Goal Title (e.g. New Bike)',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amountController,
              decoration: const InputDecoration(labelText: 'Target Amount'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _savedController,
              decoration: const InputDecoration(
                labelText: 'Already Saved Amount',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Target Date: ${DateFormat('yyyy-MM-dd').format(_targetDate)}',
                  ),
                ),
                TextButton(
                  onPressed: _pickDate,
                  child: const Text('Select Date'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _saveGoal,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryLight,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Create Goal'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
