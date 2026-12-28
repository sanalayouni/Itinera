class Ticket {
  final String airline, duration, departure, arrival, price;
  final int stops;

  Ticket.fromJson(Map<String, dynamic> json)
      : airline = json['airline'] ?? '',
        duration = json['duration'] ?? '',
        departure = json['departure'] ?? '',
        arrival = json['arrival'] ?? '',
        price = json['price'] ?? '',
        stops = json['stops'] ?? 0;
}