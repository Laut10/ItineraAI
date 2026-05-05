import 'package:flutter/material.dart';

class Activity {
  final String id;
  final String tripId;
  final String title;
  final String? description;
  final String? location;
  final double? latitude;
  final double? longitude;
  final DateTime? startTime;
  final DateTime? endTime;
  final String category;
  final String? placeId;
  final int order;

  const Activity({
    required this.id,
    required this.tripId,
    required this.title,
    this.description,
    this.location,
    this.latitude,
    this.longitude,
    this.startTime,
    this.endTime,
    required this.category,
    this.placeId,
    required this.order,
  });

  factory Activity.fromJson(Map<String, dynamic> json) => Activity(
        id: json['id'] as String,
        tripId: json['tripId'] as String,
        title: json['title'] as String,
        description: json['description'] as String?,
        location: json['location'] as String?,
        latitude: (json['latitude'] as num?)?.toDouble(),
        longitude: (json['longitude'] as num?)?.toDouble(),
        startTime: json['startTime'] != null
            ? DateTime.parse(json['startTime'] as String)
            : null,
        endTime: json['endTime'] != null
            ? DateTime.parse(json['endTime'] as String)
            : null,
        category: json['category'] as String? ?? 'OTHER',
        placeId: json['placeId'] as String?,
        order: json['order'] as int? ?? 0,
      );

  static IconData categoryIcon(String category) {
    switch (category) {
      case 'FOOD':
        return Icons.restaurant_outlined;
      case 'ATTRACTION':
        return Icons.museum_outlined;
      case 'TRANSPORT':
        return Icons.directions_car_outlined;
      case 'ACCOMMODATION':
        return Icons.hotel_outlined;
      case 'ENTERTAINMENT':
        return Icons.local_activity_outlined;
      default:
        return Icons.place_outlined;
    }
  }
}
