import 'package:cloud_firestore/cloud_firestore.dart';

class CoffeeRecordsModel {
  final String? documentId;
  final int id;
  final String title;
  final String des;
  final double? amount;
  final DateTime date;

  const CoffeeRecordsModel({
    this.documentId,
    required this.id,
    required this.title,
    required this.des,
    this.amount,
    required this.date,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'des': des,
      'amount': amount ?? 0.0,
      'date': Timestamp.fromDate(date),
    };
  }

  factory CoffeeRecordsModel.fromJson(
    Map<String, dynamic> json,
    String documentId,
  ) {
    final dynamic dateValue = json['date'];

    DateTime parsedDate;

    if (dateValue is Timestamp) {
      parsedDate = dateValue.toDate();
    } else if (dateValue is String) {
      parsedDate = DateTime.tryParse(dateValue) ?? DateTime.now();
    } else {
      parsedDate = DateTime.now();
    }

    return CoffeeRecordsModel(
      documentId: documentId,
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? '',
      des: json['des']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble(),
      date: parsedDate,
    );
  }

  CoffeeRecordsModel copyWith({
    String? documentId,
    int? id,
    String? title,
    String? des,
    double? amount,
    DateTime? date,
  }) {
    return CoffeeRecordsModel(
      documentId: documentId ?? this.documentId,
      id: id ?? this.id,
      title: title ?? this.title,
      des: des ?? this.des,
      amount: amount ?? this.amount,
      date: date ?? this.date,
    );
  }
}
