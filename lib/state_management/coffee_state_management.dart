import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/coffee_records_model.dart';

class CoffeeStateManagement extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final String collectionName = 'coffee_records';

  // CREATE
  Future<void> addCoffeeRecord(CoffeeRecordsModel coffeeRecord) async {
    await _firestore.collection(collectionName).add(coffeeRecord.toJson());
  }

  // READ - REAL TIME
  Stream<List<CoffeeRecordsModel>> coffeeRecordsStream() {
    return _firestore
        .collection(collectionName)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((document) {
            return CoffeeRecordsModel.fromJson(document.data(), document.id);
          }).toList();
        });
  }

  // UPDATE
  Future<void> updateCoffeeRecord(CoffeeRecordsModel coffeeRecord) async {
    if (coffeeRecord.documentId == null) {
      throw Exception('Document ID is required to update a record.');
    }

    await _firestore
        .collection(collectionName)
        .doc(coffeeRecord.documentId)
        .update(coffeeRecord.toJson());
  }

  // DELETE
  Future<void> deleteCoffeeRecord(String documentId) async {
    await _firestore.collection(collectionName).doc(documentId).delete();
  }
}
