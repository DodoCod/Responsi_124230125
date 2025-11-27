import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/restaurant_model.dart'; 

class RestaurantApiService {
  static const String _baseUrl = 'https://restaurant-api.dicoding.dev/';
  
  // URL dasar untuk mengambil gambar
  static const String pictureBaseUrl = '${_baseUrl}images/medium/'; 
  Future<List<Restaurant>> fetchRestaurants({String? query}) async {
    final url = query != null && query.isNotEmpty
        ? Uri.parse('${_baseUrl}search?q=$query')
        : Uri.parse('${_baseUrl}list');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseBody = json.decode(response.body);

        if (responseBody['error'] == false) {
          final List<dynamic>? listJson = responseBody['restaurants'];
          
          if (listJson == null) {
             return [];
          }

          return listJson
              .map((json) => Restaurant.fromJson(json as Map<String, dynamic>))
              .toList();
        } else {
          throw Exception('API Error: ${responseBody['message']}');
        }
      } else {
        throw Exception('Failed to load restaurants. Status code: ${response.statusCode}');
      }
    } catch (e) {
      // Tangani error koneksi (SocketException) atau error decoding JSON
      print('Error fetching restaurants from $url: $e');
      // Penting: Beri pesan yang jelas bahwa ini bukan masalah data, tapi koneksi/jaringan
      throw Exception('Failed to connect to the server or process API response.');
    }
  }
  
  // Endpoint untuk detail restaurant
  Future<Restaurant> fetchRestaurantDetail(String id) async {
    final url = Uri.parse('${_baseUrl}detail/$id');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseBody = json.decode(response.body);

        if (responseBody['error'] == false) {
          final Map<String, dynamic>? detailJson = responseBody['restaurant'];
          
          if (detailJson == null) {
             throw Exception('Restaurant detail not found.');
          }
          
          // Menggunakan fromDetailJson untuk menangani semua properti detail
          return Restaurant.fromDetailJson(detailJson);
        } else {
          // Tangani error API (misalnya ID tidak ditemukan)
          throw Exception('API Error: ${responseBody['message']}');
        }
      } else {
        throw Exception('Failed to load restaurant detail. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching restaurant detail from $url: $e');
      throw Exception('Failed to connect to the server or process API response.');
    }
  }
}