import 'package:latihan_responsi/models/restaurant_model.dart';

class FavoriteRestaurant {
  String? id; 
  String? name;
  String? city;
  String? pictureId;
  double? rating;

  FavoriteRestaurant({
    this.id,
    this.name,
    this.city,
    this.pictureId,
    this.rating,
  });

  // Konversi dari objek Restaurant ke FavoriteRestaurant
  factory FavoriteRestaurant.fromRestaurant(Restaurant restaurant) {
    return FavoriteRestaurant(
      id: restaurant.id,
      name: restaurant.name,
      city: restaurant.city,
      pictureId: restaurant.pictureId,
      rating: restaurant.rating,
    );
  }

  // Konversi dari Map (Database Row) ke objek FavoriteRestaurant
  factory FavoriteRestaurant.fromMap(Map<String, dynamic> map) {
    return FavoriteRestaurant(
      id: map['id'] as String?,
      name: map['name'] as String?,
      city: map['city'] as String?,
      pictureId: map['pictureId'] as String?,
      rating: (map['rating'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'city': city,
      'pictureId': pictureId,
      'rating': rating,
    };
  }
}