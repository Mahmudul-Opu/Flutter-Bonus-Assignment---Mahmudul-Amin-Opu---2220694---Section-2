import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/coffee_records_model.dart';
import '../state_management/coffee_state_management.dart';
import '../utility/vlaidators.dart';
import '../widgets/app_backgroud_design_widget.dart';
import '../widgets/core_input_widget.dart';

class EditCoffeeRecordScreen extends StatefulWidget {
  final CoffeeRecordsModel coffeeRecord;

  const EditCoffeeRecordScreen({super.key, required this.coffeeRecord});

  @override
  State<EditCoffeeRecordScreen> createState() => _EditCoffeeRecordScreenState();
}

class _EditCoffeeRecordScreenState extends State<EditCoffeeRecordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _descriptionController;

  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(text: widget.coffeeRecord.title);

    _amountController = TextEditingController(
      text: widget.coffeeRecord.amount?.toString() ?? '',
    );

    _descriptionController = TextEditingController(
      text: widget.coffeeRecord.des,
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();

    super.dispose();
  }

  Future<void> _updateRecord() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isUpdating = true;
    });

    final CoffeeRecordsModel updatedRecord = widget.coffeeRecord.copyWith(
      title: _titleController.text.trim(),
      des: _descriptionController.text.trim(),
      amount: double.tryParse(_amountController.text.trim()) ?? 0.0,
    );

    try {
      await context.read<CoffeeStateManagement>().updateCoffeeRecord(
        updatedRecord,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Coffee record updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.of(context).pop();
    } on FirebaseException catch (e) {
      if (!mounted) return;

      setState(() {
        _isUpdating = false;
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
        _isUpdating = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update record: $e'),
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
          'Edit Coffee Record',
          style: TextStyle(fontWeight: FontWeight.bold),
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
                    onPressed: _isUpdating ? null : _updateRecord,
                    icon:
                        _isUpdating
                            ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                            : const Icon(Icons.save),
                    label: Text(
                      _isUpdating ? 'Updating...' : 'Update Coffee Record',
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
}
