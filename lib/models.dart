import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

const materialIcons = <String, IconData>{
  'description_outlined': Icons.description_outlined,
  'water_drop_outlined': Icons.water_drop_outlined,
  'wine_bar_outlined': Icons.wine_bar_outlined,
  'inventory_2_outlined': Icons.inventory_2_outlined,
  'devices_outlined': Icons.devices_outlined,
  'battery_charging_full_outlined': Icons.battery_charging_full_outlined,
};

class MaterialGuide {
  const MaterialGuide({
    required this.id,
    required this.name,
    required this.examples,
    required this.guidance,
    required this.iconKey,
    required this.sortOrder,
  });

  final int id;
  final String name;
  final String examples;
  final String guidance;
  final String iconKey;
  final int sortOrder;

  IconData get icon =>
      materialIcons[iconKey] ?? Icons.help_outline;

  factory MaterialGuide.fromMap(Map<String, Object?> map) => MaterialGuide(
    id: map['id'] as int,
    name: map['name'] as String,
    examples: map['examples'] as String,
    guidance: map['guidance'] as String,
    iconKey: map['icon_key'] as String,
    sortOrder: map['sort_order'] as int,
  );
}

class CollectionPoint {
  const CollectionPoint({
    required this.id,
    required this.name,
    required this.materialsLabel,
    required this.addressHours,
    required this.note,
    required this.latitude,
    required this.longitude,
    required this.materialIds,
  });

  final int id;
  final String name;
  final String materialsLabel;
  final String addressHours;
  final String note;
  final double latitude;
  final double longitude;
  final Set<int> materialIds;

  LatLng get location => LatLng(latitude, longitude);

  bool acceptsMaterial(int? materialId) =>
      materialId == null || materialIds.contains(materialId);

  factory CollectionPoint.fromMap(
    Map<String, Object?> map, {
    Set<int> materialIds = const {},
  }) => CollectionPoint(
    id: map['id'] as int,
    name: map['name'] as String,
    materialsLabel: map['materials_label'] as String,
    addressHours: map['address_hours'] as String,
    note: map['note'] as String,
    latitude: map['latitude'] as double,
    longitude: map['longitude'] as double,
    materialIds: materialIds,
  );
}

class Campaign {
  const Campaign({
    required this.id,
    required this.title,
    required this.description,
    required this.scheduleLabel,
  });

  final int id;
  final String title;
  final String description;
  final String scheduleLabel;

  factory Campaign.fromMap(Map<String, Object?> map) => Campaign(
    id: map['id'] as int,
    title: map['title'] as String,
    description: map['description'] as String,
    scheduleLabel: map['schedule_label'] as String,
  );
}

class EcoRioCatalog {
  const EcoRioCatalog({
    required this.materials,
    required this.points,
    required this.campaigns,
  });

  final List<MaterialGuide> materials;
  final List<CollectionPoint> points;
  final List<Campaign> campaigns;
}
