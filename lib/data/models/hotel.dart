class Hotel {
  final String name;
  final String? description;
  final String? imageUrl;
  final double? rating;
  final int? reviewsCount;
  final String? priceLabel;     
  final double? pricePerNight;  
  final String? link;
  final String? propertyToken;

  const Hotel({
    required this.name,
    this.description,
    this.imageUrl,
    this.rating,
    this.reviewsCount,
    this.priceLabel,
    this.pricePerNight,
    this.link,
    this.propertyToken,
  });

  String get id => propertyToken ?? name;


  factory Hotel.fromJson(Map<String, dynamic> json) {
    final images = json['images'] as List<dynamic>?;
    final rate = json['rate_per_night'] as Map<String, dynamic>?;

    return Hotel(
      name: json['name'] as String? ?? 'Unknown hotel',
      description: json['description'] as String?,
      imageUrl: (images != null && images.isNotEmpty)
          ? (images.first as Map<String, dynamic>)['thumbnail'] as String?
          : null,
      rating: (json['overall_rating'] as num?)?.toDouble(),
      reviewsCount: (json['reviews'] as num?)?.toInt(),
      priceLabel: rate?['lowest'] as String?,
      pricePerNight: (rate?['extracted_lowest'] as num?)?.toDouble(),
      link: json['link'] as String?,
      propertyToken: json['property_token'] as String?,
    );
  }
}