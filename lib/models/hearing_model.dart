import 'package:cloud_firestore/cloud_firestore.dart';

class HearingModel {
  final String id;
  final String caseId;
  final String clientId;
  final String lawyerId;
  final String clientName;
  final String caseTitle;
  final DateTime hearingDate;
  final String purpose;
  final String courtRoom;
  final bool isCompleted;
  final String notes;

  HearingModel({
    required this.id,
    required this.caseId,
    required this.clientId,
    required this.lawyerId,
    required this.clientName,
    required this.caseTitle,
    required this.hearingDate,
    required this.purpose,
    required this.courtRoom,
    required this.isCompleted,
    required this.notes,
  });

  factory HearingModel.fromMap(Map<String, dynamic> map, String id) {
    return HearingModel(
      id: id,
      caseId: map['caseId'] ?? '',
      clientId: map['clientId'] ?? '',
      lawyerId: map['lawyerId'] ?? '',
      clientName: map['clientName'] ?? '',
      caseTitle: map['caseTitle'] ?? '',
      hearingDate: (map['hearingDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      purpose: map['purpose'] ?? '',
      courtRoom: map['courtRoom'] ?? '',
      isCompleted: map['isCompleted'] ?? false,
      notes: map['notes'] ?? '',
    );
  }

  factory HearingModel.fromDoc(DocumentSnapshot doc) {
    return HearingModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
  }

  Map<String, dynamic> toMap() => {
        'caseId': caseId,
        'clientId': clientId,
        'lawyerId': lawyerId,
        'clientName': clientName,
        'caseTitle': caseTitle,
        'hearingDate': Timestamp.fromDate(hearingDate),
        'purpose': purpose,
        'courtRoom': courtRoom,
        'isCompleted': isCompleted,
        'notes': notes,
      };

  HearingModel copyWith({
    String? id,
    String? caseId,
    String? clientId,
    String? lawyerId,
    String? clientName,
    String? caseTitle,
    DateTime? hearingDate,
    String? purpose,
    String? courtRoom,
    bool? isCompleted,
    String? notes,
  }) {
    return HearingModel(
      id: id ?? this.id,
      caseId: caseId ?? this.caseId,
      clientId: clientId ?? this.clientId,
      lawyerId: lawyerId ?? this.lawyerId,
      clientName: clientName ?? this.clientName,
      caseTitle: caseTitle ?? this.caseTitle,
      hearingDate: hearingDate ?? this.hearingDate,
      purpose: purpose ?? this.purpose,
      courtRoom: courtRoom ?? this.courtRoom,
      isCompleted: isCompleted ?? this.isCompleted,
      notes: notes ?? this.notes,
    );
  }
}
