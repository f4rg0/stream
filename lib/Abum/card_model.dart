class CardItem {
  final String name;
  final String imagePath;

  CardItem({
    required this.name,
    required this.imagePath,
  });

  // Método para convertir a Map (útil para persistencia)
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'imagePath': imagePath,
    };
  }

  // Método para crear desde Map
  factory CardItem.fromMap(Map<String, dynamic> map) {
    return CardItem(
      name: map['name'] ?? '',
      imagePath: map['imagePath'] ?? '',
    );
  }

  // Método para copiar con modificaciones
  CardItem copyWith({
    String? name,
    String? imagePath,
  }) {
    return CardItem(
      name: name ?? this.name,
      imagePath: imagePath ?? this.imagePath,
    );
  }

  @override
  String toString() {
    return 'CardItem(name: $name, imagePath: $imagePath)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    
    return other is CardItem &&
        other.name == name &&
        other.imagePath == imagePath;
  }

  @override
  int get hashCode {
    return name.hashCode ^ imagePath.hashCode;
  }
}