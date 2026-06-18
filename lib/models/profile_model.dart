import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String organization;
  final String location;
  final String licenseNumber;
  final String specialization;
  final String? photoUrl;

  const ProfileModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.organization,
    required this.location,
    required this.licenseNumber,
    required this.specialization,
    this.photoUrl,
  });

  factory ProfileModel.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return ProfileModel(
      uid: doc.id,
      name: d['name'] ?? '',
      email: d['email'] ?? '',
      phone: d['phone'] ?? '',
      organization: d['organization'] ?? '',
      location: d['location'] ?? '',
      licenseNumber: d['licenseNumber'] ?? '',
      specialization: d['specialization'] ?? '',
      photoUrl: d['photoUrl'],
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'phone': phone,
        'organization': organization,
        'location': location,
        'licenseNumber': licenseNumber,
        'specialization': specialization,
        if (photoUrl != null) 'photoUrl': photoUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      };

  ProfileModel copyWith({
    String? name,
    String? email,
    String? phone,
    String? organization,
    String? location,
    String? licenseNumber,
    String? specialization,
    String? photoUrl,
  }) =>
      ProfileModel(
        uid: uid,
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        organization: organization ?? this.organization,
        location: location ?? this.location,
        licenseNumber: licenseNumber ?? this.licenseNumber,
        specialization: specialization ?? this.specialization,
        photoUrl: photoUrl ?? this.photoUrl,
      );
}
