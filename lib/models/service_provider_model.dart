// lib/models/service_provider_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class ServiceProviderModel {
  final String id; // Firestore doc id (e.g., "87")
  final String providerId; // The "ID" field in document (e.g., "I0088")
  final String name;
  final String contactNumber;
  final String email;
  final num yearsOfExperience;
  final num rating; // Feedback Stars
  final String category;
  final String district;
  final String town;
  final String services;
  final String latitude;
  final String longitude;

  ServiceProviderModel({
    required this.id,
    required this.providerId,
    required this.name,
    required this.contactNumber,
    required this.email,
    required this.yearsOfExperience,
    required this.rating,
    required this.category,
    required this.district,
    required this.town,
    required this.services,
    required this.latitude,
    required this.longitude,
  });

  Map<String, dynamic> toMap() {
    return {
      'ID': providerId,
      'Name': name,
      'Phone Number': contactNumber,
      'Email': email,
      'Experience Years': yearsOfExperience,
      'Feedback Stars': rating,
      'Category': category,
      'District': district,
      'Town': town,
      'Services': services,
      'Latitude': latitude,
      'longitude': longitude,
    };
  }

  factory ServiceProviderModel.fromMap(String id, Map<String, dynamic> data) {
    return ServiceProviderModel(
      id: id,
      providerId: data['ID'] ?? '',
      name: data['Name'] ?? '',
      contactNumber: (data['Phone Number'] ?? '').toString(),
      email: data['Email'] ?? '',
      yearsOfExperience: data['Experience Years'] ?? 0,
      rating: data['Feedback Stars'] ?? 0,
      category: data['Category'] ?? '',
      district: data['District'] ?? '',
      town: data['Town'] ?? '',
      services: data['Services'] ?? '',
      latitude: data['Latitude'] ?? '',
      longitude: data['longitude'] ?? '',
    );
  }
}
