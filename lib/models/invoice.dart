import 'dart:convert';

import 'part.dart';

class Invoice {
  const Invoice({
    this.id,
    required this.carType,
    required this.carModel,
    required this.carYear,
    required this.clientName,
    required this.invoiceDateTime,
    required this.clientEmail,
    required this.customerPhone,
    required this.plateNumber,
    required this.taxPercent,
    required this.parts,
    required this.laborPrice,
    required this.createdAt,
  });

  final int? id;
  final String carType;
  final String carModel;
  final int carYear;
  final String clientName;
  final DateTime invoiceDateTime;
  final String clientEmail;
  final String customerPhone;
  final String plateNumber;
  final double taxPercent;
  final List<Part> parts;
  final double laborPrice;
  final DateTime createdAt;

  double get partsTotal => parts.fold(0, (sum, part) => sum + part.price);
  double get subtotal => partsTotal + laborPrice;
  double get taxAmount => subtotal * taxPercent / 100;
  double get grandTotal => subtotal + taxAmount;

  Invoice withId(int value) => Invoice(
        id: value,
        carType: carType,
        carModel: carModel,
        carYear: carYear,
        clientName: clientName,
        invoiceDateTime: invoiceDateTime,
        clientEmail: clientEmail,
        customerPhone: customerPhone,
        plateNumber: plateNumber,
        taxPercent: taxPercent,
        parts: parts,
        laborPrice: laborPrice,
        createdAt: createdAt,
      );

  Map<String, Object?> toMap() => {
        'carType': carType,
        'carModel': carModel,
        'carYear': carYear,
        'clientName': clientName,
        'invoiceDateTime': invoiceDateTime.toIso8601String(),
        'clientEmail': clientEmail,
        'customerPhone': customerPhone,
        'plateNumber': plateNumber,
        'taxPercent': taxPercent,
        'parts': jsonEncode(parts.map((part) => part.toJson()).toList()),
        'laborPrice': laborPrice,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Invoice.fromMap(Map<String, Object?> map) => Invoice(
        id: map['id'] as int?,
        carType: map['carType'] as String,
        carModel: map['carModel'] as String,
        carYear: map['carYear'] as int,
        clientName: map['clientName'] as String,
        invoiceDateTime: DateTime.parse(map['invoiceDateTime'] as String),
        clientEmail: map['clientEmail'] as String,
        customerPhone: map['customerPhone'] as String,
        plateNumber: map['plateNumber'] as String,
        taxPercent: (map['taxPercent'] as num).toDouble(),
        parts: (jsonDecode(map['parts'] as String) as List<dynamic>)
            .map((item) => Part.fromJson(item as Map<String, dynamic>))
            .toList(),
        laborPrice: (map['laborPrice'] as num).toDouble(),
        createdAt: DateTime.parse(map['createdAt'] as String),
      );
}
