import 'package:flutter/material.dart';
import 'package:latihan_responsi/pages/detail_page.dart';
import 'package:latihan_responsi/pages/login_page.dart'; 
import 'package:shared_preferences/shared_preferences.dart'; 
import '../models/restaurant_model.dart'; 
import '../services/api_service.dart'; 
class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final RestaurantApiService _apiService = RestaurantApiService(); 
  
  Future<List<Restaurant>>? _restaurantsFuture;
  
  String _currentQuery = ''; 
  
  String _username = 'User'; 

  // Daftar kategori untuk filter
  final List<String> _categories = ['Semua', 'Italia', 'Modern', 'Sunda', 'Jawa', 'Bali'];
  String _selectedCategory = 'Semua';

  @override
  void initState() {
    super.initState();
    _loadSessionAndRestaurants();
  }

  // Fungsi untuk memuat data awal (Username dan List Restoran)
  void _loadSessionAndRestaurants() {
    _loadUsername();
    // Kemudian memuat restoran
    _fetchRestaurants();
  }

  // Fungsi untuk mengambil username dari Shared Preferences
  Future<void> _loadUsername() async {
    final prefs = await SharedPreferences.getInstance();
    // PERBAIKAN: Gunakan KEY yang konsisten saat menyimpan/mengambil username (Misal: 'session_username')
    // Asumsi: Saat login, Anda menyimpan dengan key 'session_username'
    final storedUsername = prefs.getString('session_username') ?? 'User'; 
    setState(() {
      _username = storedUsername;
    });
  }
  
  // Fungsi untuk melakukan Logout
  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    // Hapus data login yang disimpan
    await prefs.remove('isLoggedIn');
    await prefs.remove('session_username');
    
    // Navigasi ke Halaman Login dan hapus semua stack navigasi sebelumnya
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (Route<dynamic> route) => false,
    );
  }

  // Fungsi untuk mengambil list restoran, menggunakan query jika ada
  void _fetchRestaurants({String? query}) {
    setState(() {
      _currentQuery = (query != null && query.toLowerCase() != 'semua') ? query : '';
      _restaurantsFuture = _apiService.fetchRestaurants(query: _currentQuery);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Halo, $_username'), 
        backgroundColor: Colors.orange, 
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const HomeTab(), 
                ),
              );
            },
          ),
          // Tombol logout
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white), 
            onPressed: _logout, // Panggil fungsi logout yang telah dibuat
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: _buildCategoryFilter(), 
          ),
          Expanded(
            child: FutureBuilder<List<Restaurant>>(
              future: _restaurantsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Colors.orange));
                } else if (snapshot.hasError) {
                  // Jika terjadi error parsing data dari API Service, error akan muncul di sini
                  return Center(child: Text('Error loading data: ${snapshot.error}'));
                } else if (snapshot.hasData) {
                  final restaurants = snapshot.data!;
                  
                  return ListView.builder(
                    padding: const EdgeInsets.all(8.0),
                    itemCount: restaurants.length,
                    itemBuilder: (context, index) {
                      final restaurant = restaurants[index];
                      return _buildRestaurantListItem(context, restaurant);
                    },
                  );
                }
                return const Center(child: Text('Tidak ada restoran ditemukan.'));
              },
            ),
          ),
        ],
      ),
    );
  }

  // Widget untuk menampilkan filter kategori (ActionChip)
  Widget _buildCategoryFilter() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: _categories.map((category) {
          final isSelected = _selectedCategory == category;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: ActionChip(
              label: Text(category),
              backgroundColor: isSelected ? Colors.orange : Colors.grey.shade200,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              onPressed: () {
                setState(() {
                  _selectedCategory = category;
                  _fetchRestaurants(query: category.toLowerCase() == 'semua' ? '' : category);
                });
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  // Widget untuk menampilkan setiap item restoran (Card)
  Widget _buildRestaurantListItem(BuildContext context, Restaurant restaurant) {
    final name = restaurant.name ?? 'Nama Tidak Diketahui';
    final city = restaurant.city ?? 'Kota Tidak Diketahui';
    final rating = restaurant.rating?.toStringAsFixed(1) ?? 'N/A';
    final pictureId = restaurant.pictureId ?? '';
    
    // Pastikan RestaurantApiService memiliki properti statis pictureBaseUrl
    final imageUrl = pictureId.isNotEmpty 
        ? RestaurantApiService.pictureBaseUrl + pictureId 
        : 'https://via.placeholder.com/150';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6.0),
      child: InkWell(
        onTap: () {
          if (restaurant.id != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailPage(restaurantId: restaurant.id!), 
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('ID restoran tidak ditemukan.')),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: <Widget>[
              // Gambar Restoran
              ClipRRect(
                borderRadius: BorderRadius.circular(8.0),
                child: Image.network(
                  imageUrl,
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => 
                      const Icon(Icons.restaurant_menu, size: 50),
                ),
              ),
              const SizedBox(width: 12.0),
              // Detail Teks Restoran
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4.0),
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 14.0, color: Colors.grey),
                        Text(city, style: const TextStyle(color: Colors.grey)),
                      ],
                    ),
                    const SizedBox(height: 4.0),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 14.0, color: Colors.amber),
                        Text(rating),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}