import 'package:cloud_firestore/cloud_firestore.dart';

class ClientModel {
  final String id;
  final String lawyerId;
  final String name;
  final String phone;
  final String email;
  final String caseType;
  final String notes;
  final DateTime createdAt;

  ClientModel({
    required this.id,
    required this.lawyerId,
    required this.name,
    required this.phone,
    required this.email,
    required this.caseType,
    required this.notes,
    required this.createdAt,
  });

  factory ClientModel.fromMap(Map<String, dynamic> map, String id) {
    return ClientModel(
      id: id,
      lawyerId: map['lawyerId'] ?? '',
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      caseType: map['caseType'] ?? '',
      notes: map['notes'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  factory ClientModel.fromDoc(DocumentSnapshot doc) {
    return ClientModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
  }

  Map<String, dynamic> toMap() => {
        'lawyerId': lawyerId,
        'name': name,
        'phone': phone,
        'email': email,
        'caseType': caseType,
        'notes': notes,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  ClientModel copyWith({
    String? id,
    String? lawyerId,
    String? name,
    String? phone,
    String? email,
    String? caseType,
    String? notes,
    DateTime? createdAt,
  }) {
    return ClientModel(
      id: id ?? this.id,
      lawyerId: lawyerId ?? this.lawyerId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      caseType: caseType ?? this.caseType,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
