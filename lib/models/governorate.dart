class Place {
  final String name;
  final String description;
  final String imageUrl;
  final double rating;
  final String location;
  final String history;
  final String ticketPrice;
  final String contactInfo;
  final bool isRecommended;

  const Place({
    required this.name,
    required this.description,
    required this.imageUrl,
    this.rating = 4.5,
    this.location = '',
    this.history = '',
    this.ticketPrice = '',
    this.contactInfo = '',
    this.isRecommended = false,
  });
}

class Governorate {
  final String name;
  final String description;
  final String imageUrl;
  final List<Place> places;

  const Governorate({
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.places,
  });
}
