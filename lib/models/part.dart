class Part {
  const Part({required this.name, required this.price});

  final String name;
  final double price;

  Map<String, Object?> toJson() => {'name': name, 'price': price};

  factory Part.fromJson(Map<String, dynamic> json) => Part(
        name: json['name'] as String? ?? '',
        price: (json['price'] as num?)?.toDouble() ?? 0,
      );
}
