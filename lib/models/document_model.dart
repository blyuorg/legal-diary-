import 'package:cloud_firestore/cloud_firestore.dart';

class DocumentModel {
  final String id;
  final String caseId;
  final String clientId;
  final String lawyerId;
  final String fileName;
  final String fileUrl;
  final String storagePath;
  final String status;
  final String notes;
  final int fileSize;
  final DateTime uploadedAt;

  DocumentModel({
    required this.id,
    required this.caseId,
    required this.clientId,
    required this.lawyerId,
    required this.fileName,
    required this.fileUrl,
    required this.storagePath,
    required this.status,
    required this.notes,
    required this.fileSize,
    required this.uploadedAt,
  });

  factory DocumentModel.fromMap(Map<String, dynamic> map, String id) {
    return DocumentModel(
      id: id,
      caseId: map['caseId'] ?? '',
      clientId: map['clientId'] ?? '',
      lawyerId: map['lawyerId'] ?? '',
      fileName: map['fileName'] ?? '',
      fileUrl: map['fileUrl'] ?? '',
      storagePath: map['storagePath'] ?? '',
      status: map['status'] ?? 'Pending',
      notes: map['notes'] ?? '',
      fileSize: map['fileSize'] ?? 0,
      uploadedAt: (map['uploadedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  factory DocumentModel.fromDoc(DocumentSnapshot doc) {
    return DocumentModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
  }

  Map<String, dynamic> toMap() => {
        'caseId': caseId,
        'clientId': clientId,
        'lawyerId': lawyerId,
        'fileName': fileName,
        'fileUrl': fileUrl,
        'storagePath': storagePath,
        'status': status,
        'notes': notes,
        'fileSize': fileSize,
        'uploadedAt': Timestamp.fromDate(uploadedAt),
      };

  DocumentModel copyWith({
    String? id,
    String? caseId,
    String? clientId,
    String? lawyerId,
    String? fileName,
    String? fileUrl,
    String? storagePath,
    String? status,
    String? notes,
    int? fileSize,
    DateTime? uploadedAt,
  }) {
    return DocumentModel(
      id: id ?? this.id,
      caseId: caseId ?? this.caseId,
      clientId: clientId ?? this.clientId,
      lawyerId: lawyerId ?? this.lawyerId,
      fileName: fileName ?? this.fileName,
      fileUrl: fileUrl ?? this.fileUrl,
      storagePath: storagePath ?? this.storagePath,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      fileSize: fileSize ?? this.fileSize,
      uploadedAt: uploadedAt ?? this.uploadedAt,
    );
  }
}
