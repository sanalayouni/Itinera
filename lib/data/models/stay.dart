class Stay {
  final String name, price, rating, image;

  Stay.fromJson(Map<String, dynamic> json)
      : name = json['name'] ?? '',
        price = json['price'] ?? '',
        rating = json['rating'] ?? '',
        image = json['image'] ?? '';
}