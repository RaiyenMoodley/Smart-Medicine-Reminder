class Medicine {
  final int id;
  final String name;
  final String? strength;
  final String form;
  final String? manufacturer;
  final String? imageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  Medicine({
    required this.id,
    required this.name,
    this.strength,
    required this.form,
    this.manufacturer,
    this.imageUrl,
    required this.createdAt,
    required this.updatedAt,
  });
  
  factory Medicine.fromJson(Map<String, dynamic> json) {
    return Medicine(
      id: json['id'],
      name: json['name'],
      strength: json['strength'],
      form: json['form'],
      manufacturer: json['manufacturer'],
      imageUrl: json['image_url'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'strength': strength,
      'form': form,
      'manufacturer': manufacturer,
      'image_url': imageUrl,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

