import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/coffee_records_model.dart';
import '../state_management/coffee_state_management.dart';
import '../widgets/app_backgroud_design_widget.dart';
import 'edit_coffee_record_screen.dart';

class CoffeRecordsScreen extends StatelessWidget {
  const CoffeRecordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final CoffeeStateManagement csm = context.read<CoffeeStateManagement>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Coffee Records',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
      ),
      body: AppBackgroudDesignWidget(
        child: StreamBuilder<List<CoffeeRecordsModel>>(
          stream: csm.coffeeRecordsStream(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'Error loading coffee records:\n'
                    '${snapshot.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.brown),
              );
            }

            final List<CoffeeRecordsModel> records = snapshot.data ?? [];

            if (records.isEmpty) {
              return const Center(
                child: Text(
                  'No coffee records found.',
                  style: TextStyle(
                    color: Colors.brown,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              itemCount: records.length,
              itemBuilder: (context, index) {
                final CoffeeRecordsModel record = records[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.brown,
                      foregroundColor: Colors.white,
                      child: Icon(Icons.coffee),
                    ),
                    title: Text(
                      record.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${record.des}\n'
                      'Amount: ${record.amount?.toStringAsFixed(2) ?? '0.00'}',
                    ),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Edit',
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder:
                                    (context) => EditCoffeeRecordScreen(
                                      coffeeRecord: record,
                                    ),
                              ),
                            );
                          },
                        ),
                        IconButton(
                          tooltip: 'Delete',
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed:
                              record.documentId == null
                                  ? null
                                  : () async {
                                    await csm.deleteCoffeeRecord(
                                      record.documentId!,
                                    );
                                  },
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
