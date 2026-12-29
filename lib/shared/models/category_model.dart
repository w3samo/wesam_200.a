import 'package:equatable/equatable.dart';

class CategoryModel extends Equatable {
  final int id;
  final String name;
  final String? description;
  final String? icon;
  final int? tendersCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const CategoryModel({
    required this.id,
    required this.name,
    this.description,
    this.icon,
    this.tendersCount,
    this.createdAt,
    this.updatedAt,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] ?? 0,
      name: json['name_ar']?.toString() ??
          json['name']?.toString() ??
          json['name_en']?.toString() ??
          'غير معروف',
      description: json['description']?.toString(),
      icon: json['icon']?.toString(),
      tendersCount: json['tenders_count'] ?? json['tendersCount'] ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': icon,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  String get iconAsset {
    switch (icon?.toLowerCase()) {
      case 'construction':
        return 'assets/icons/construction.png';
      case 'it':
      case 'technology':
        return 'assets/icons/it.png';
      case 'supplies':
        return 'assets/icons/supplies.png';
      case 'services':
        return 'assets/icons/services.png';
      case 'consulting':
        return 'assets/icons/consulting.png';
      case 'hardware':
        return 'assets/icons/hardware.png';
      case 'software':
        return 'assets/icons/software.png';
      case 'electronics':
        return 'assets/icons/electronics.png';
      default:
        return 'assets/icons/category.png';
    }
  }

  @override
  List<Object?> get props => [
        id,
        name,
        icon,
      ];
}
