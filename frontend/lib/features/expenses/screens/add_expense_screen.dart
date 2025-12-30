import 'package:flutter/material.dart';
import 'package:smart_trip_planner/features/auth/models/user.dart';

class AddExpenseScreen extends StatefulWidget {
  final int tripId;
  final List<User> collaborators;

  const AddExpenseScreen({
    super.key,
    required this.tripId,
    this.collaborators = const [],
  });

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();

  // Splitting state
  final Set<int> _selectedUserIds = {};
  int _splitCount = 1;

  @override
  void initState() {
    super.initState();
    // Default select all collaborators
    _selectedUserIds.addAll(widget.collaborators.map((u) => u.id));
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      if (widget.collaborators.isNotEmpty && _selectedUserIds.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Please select at least one person to split with')),
        );
        return;
      }

      final amount = double.parse(_amountController.text);
      List<Map<String, dynamic>> splits = [];

      if (widget.collaborators.isNotEmpty) {
        final splitAmount = amount / _selectedUserIds.length;
        splits = _selectedUserIds.map((userId) {
          return {
            'user': userId,
            'amount': splitAmount,
          };
        }).toList();
      }

      final expenseData = {
        'title': _descriptionController.text,
        'amount': _amountController.text,
        'date': DateTime.now().toIso8601String().substring(0, 10), // YYYY-MM-DD
        'splits': splits,
        'split_count':
            widget.collaborators.isEmpty ? _splitCount : splits.length,
      };

      Navigator.pop(context, expenseData);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Expense'),
        backgroundColor: const Color(0xFF6200EA),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'e.g., Dinner at restaurant',
                  prefixIcon: Icon(Icons.description),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a description';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  hintText: '0.00',
                  prefixIcon: Icon(Icons.attach_money),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an amount';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              const SizedBox(height: 32),
              const Text(
                'Split with:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (widget.collaborators.isEmpty) ...[
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: () {
                          if (_splitCount > 1) {
                            setState(() => _splitCount--);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      '$_splitCount ${_splitCount == 1 ? 'person' : 'people'}',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () {
                          setState(() => _splitCount++);
                        },
                      ),
                    ),
                  ],
                ),
                if (_amountController.text.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      '~${(double.tryParse(_amountController.text) ?? 0) / _splitCount} per person',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ),
              ] else
                ...widget.collaborators.map((user) {
                  return CheckboxListTile(
                    title: Text(user.username),
                    value: _selectedUserIds.contains(user.id),
                    onChanged: (bool? value) {
                      setState(() {
                        if (value == true) {
                          _selectedUserIds.add(user.id);
                        } else {
                          _selectedUserIds.remove(user.id);
                        }
                      });
                    },
                    secondary: const Icon(Icons.person),
                  );
                }),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6200EA),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child:
                    const Text('Add Expense', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
