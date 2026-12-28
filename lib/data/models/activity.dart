class Activity {
  final String title, location, duration, price, image;

  Activity.fromJson(Map<String, dynamic> json)
      : title = json['title'] ?? '',
        location = json['location'] ?? '',
        duration = json['duration'] ?? '',
        price = json['price'] ?? '',
        image = json['image'] ?? '';
}