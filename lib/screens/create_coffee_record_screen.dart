import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/coffee_records_model.dart';
import '../state_management/coffee_state_management.dart';
import '../utility/vlaidators.dart';
import '../widgets/app_backgroud_design_widget.dart';
import '../widgets/core_input_widget.dart';

class CreateCoffeeRecordScreen extends StatefulWidget {
  const CreateCoffeeRecordScreen({super.key});

  @override
  State<CreateCoffeeRecordScreen> createState() =>
      _CreateCoffeeRecordScreenState();
}

class _CreateCoffeeRecordScreenState extends State<CreateCoffeeRecordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _titleController = TextEditingController();

  final TextEditingController _amountController = TextEditingController();

  final TextEditingController _descriptionController = TextEditingController();

  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveCoffeeRecord() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isSaving = true;
    });

    final CoffeeRecordsModel newRecord = CoffeeRecordsModel(
      id: DateTime.now().microsecondsSinceEpoch,
      title: _titleController.text.trim(),
      des: _descriptionController.text.trim(),
      amount: double.tryParse(_amountController.text.trim()) ?? 0.0,
      date: DateTime.now(),
    );

    try {
      await context.read<CoffeeStateManagement>().addCoffeeRecord(newRecord);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Coffee record saved to Firebase!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.of(context).pop();
    } on FirebaseException catch (e) {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Firebase error: ${e.message ?? e.code}'),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save record: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,

      appBar: AppBar(
        title: const Text(
          'Create Coffee Record',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
      ),

      body: AppBackgroudDesignWidget(
        child: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,

            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              20 + MediaQuery.viewInsetsOf(context).bottom,
            ),

            child: Form(
              key: _formKey,

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,

                children: [
                  CoreInputWidget(
                    controller: _titleController,
                    labelText: 'Title',
                    validator: CustomValidators.validateTitle,
                  ),

                  const SizedBox(height: 20),

                  CoreInputWidget(
                    controller: _amountController,
                    labelText: 'Amount',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: CustomValidators.validateAmount,
                  ),

                  const SizedBox(height: 20),

                  CoreInputWidget(
                    controller: _descriptionController,
                    labelText: 'Description',
                    keyboardType: TextInputType.multiline,
                    maxLine: 5,
                    validator: CustomValidators.validateDescreption,
                  ),

                  const SizedBox(height: 30),

                  ElevatedButton.icon(
                    onPressed: _isSaving ? null : _saveCoffeeRecord,

                    icon:
                        _isSaving
                            ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                            : const Icon(Icons.save, size: 30),

                    label: Text(
                      _isSaving ? 'Saving...' : 'Save Coffee Record',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.brown,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.brown.shade300,
                      disabledForegroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 55),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 15,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
