import 'package:cloud_firestore/cloud_firestore.dart';

class CaseModel {
  final String id;
  final String clientId;
  final String lawyerId;
  final String caseNumber;
  final String title;
  final String currentStage;
  final String court;
  final String notes;
  final DateTime filedDate;
  final DateTime updatedAt;

  CaseModel({
    required this.id,
    required this.clientId,
    required this.lawyerId,
    required this.caseNumber,
    required this.title,
    required this.currentStage,
    required this.court,
    required this.notes,
    required this.filedDate,
    required this.updatedAt,
  });

  factory CaseModel.fromMap(Map<String, dynamic> map, String id) {
    return CaseModel(
      id: id,
      clientId: map['clientId'] ?? '',
      lawyerId: map['lawyerId'] ?? '',
      caseNumber: map['caseNumber'] ?? '',
      title: map['title'] ?? '',
      currentStage: map['currentStage'] ?? 'Case Filed',
      court: map['court'] ?? '',
      notes: map['notes'] ?? '',
      filedDate: (map['filedDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  factory CaseModel.fromDoc(DocumentSnapshot doc) {
    return CaseModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
  }

  Map<String, dynamic> toMap() => {
        'clientId': clientId,
        'lawyerId': lawyerId,
        'caseNumber': caseNumber,
        'title': title,
        'currentStage': currentStage,
        'court': court,
        'notes': notes,
        'filedDate': Timestamp.fromDate(filedDate),
        'updatedAt': Timestamp.fromDate(updatedAt),
      };

  CaseModel copyWith({
    String? id,
    String? clientId,
    String? lawyerId,
    String? caseNumber,
    String? title,
    String? currentStage,
    String? court,
    String? notes,
    DateTime? filedDate,
    DateTime? updatedAt,
  }) {
    return CaseModel(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      lawyerId: lawyerId ?? this.lawyerId,
      caseNumber: caseNumber ?? this.caseNumber,
      title: title ?? this.title,
      currentStage: currentStage ?? this.currentStage,
      court: court ?? this.court,
      notes: notes ?? this.notes,
      filedDate: filedDate ?? this.filedDate,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
