class OptionalModuleDto {
  final String id;
  final String nameEn;
  final String nameAr;
  final String descriptionEn;
  final String descriptionAr;
  final String icon;
  final bool isEnabled;

  const OptionalModuleDto({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.descriptionEn,
    required this.descriptionAr,
    required this.icon,
    required this.isEnabled,
  });

  factory OptionalModuleDto.fromJson(Map<String, dynamic> json) {
    return OptionalModuleDto(
      id: json['id'] as String? ?? '',
      nameEn: json['nameEn'] as String? ?? '',
      nameAr: json['nameAr'] as String? ?? '',
      descriptionEn: json['descriptionEn'] as String? ?? '',
      descriptionAr: json['descriptionAr'] as String? ?? '',
      icon: json['icon'] as String? ?? 'extension',
      isEnabled: json['isEnabled'] as bool? ?? false,
    );
  }

  String displayName(bool isArabic) =>
      isArabic && nameAr.trim().isNotEmpty ? nameAr : nameEn;

  String displayDescription(bool isArabic) =>
      isArabic && descriptionAr.trim().isNotEmpty
          ? descriptionAr
          : descriptionEn;
}

class StockItemDto {
  final int id;
  final String name;
  final String? nameAr;
  final String? description;
  final String? descriptionAr;
  final int amount;
  final String? imageFileName;
  final String? imageUrl;
  final DateTime? createdAtUtc;
  final DateTime? updatedAtUtc;

  const StockItemDto({
    required this.id,
    required this.name,
    this.nameAr,
    this.description,
    this.descriptionAr,
    required this.amount,
    this.imageFileName,
    this.imageUrl,
    this.createdAtUtc,
    this.updatedAtUtc,
  });

  /// Prefer the API URL. Fall back to the storage key (`stock/{guid}.ext`) so a
  /// row that only has a file name still resolves under `/uploads`.
  String? get displayImageUrl {
    final raw = imageUrl?.trim();
    if (raw != null && raw.isNotEmpty) return raw;
    final file = imageFileName?.trim();
    if (file == null || file.isEmpty) return null;
    return file;
  }

  factory StockItemDto.fromJson(Map<String, dynamic> json) {
    return StockItemDto(
      id: json['id'] as int? ?? json['Id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      nameAr: json['nameAr'] as String?,
      description: json['description'] as String?,
      descriptionAr: json['descriptionAr'] as String?,
      amount: json['amount'] as int? ?? 0,
      imageFileName: _string(json, 'imageFileName', 'ImageFileName'),
      imageUrl: _string(json, 'imageUrl', 'ImageUrl'),
      createdAtUtc: DateTime.tryParse(json['createdAtUtc'] as String? ?? ''),
      updatedAtUtc: DateTime.tryParse(json['updatedAtUtc'] as String? ?? ''),
    );
  }

  static String? _string(Map<String, dynamic> json, String camel, String pascal) {
    final value = json[camel] ?? json[pascal];
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  StockItemDto copyWith({int? amount, String? imageFileName, String? imageUrl}) {
    return StockItemDto(
      id: id,
      name: name,
      nameAr: nameAr,
      description: description,
      descriptionAr: descriptionAr,
      amount: amount ?? this.amount,
      imageFileName: imageFileName ?? this.imageFileName,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAtUtc: createdAtUtc,
      updatedAtUtc: updatedAtUtc,
    );
  }

  String displayName(bool isArabic) {
    if (isArabic && (nameAr?.trim().isNotEmpty ?? false)) return nameAr!;
    return name;
  }

  String? displayDescription(bool isArabic) {
    // Primary description field; fall back to legacy AR column for older rows.
    if (description?.trim().isNotEmpty ?? false) return description;
    if (isArabic && (descriptionAr?.trim().isNotEmpty ?? false)) {
      return descriptionAr;
    }
    return descriptionAr;
  }
}

class StockAmountChangeResult {
  final int id;
  final int amount;

  const StockAmountChangeResult({required this.id, required this.amount});

  factory StockAmountChangeResult.fromJson(Map<String, dynamic> json) {
    return StockAmountChangeResult(
      id: json['id'] as int? ?? 0,
      amount: json['amount'] as int? ?? 0,
    );
  }
}

/// Stable module ids matching backend [PredefinedModules].
class OptionalModuleIds {
  static const stock = 'stock';
}
