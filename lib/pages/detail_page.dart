import 'package:flutter/material.dart';
import '../models/restaurant_model.dart';
import '../services/api_service.dart';

class DetailPage extends StatefulWidget {
  final String restaurantId;

  const DetailPage({super.key, required this.restaurantId});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final RestaurantApiService _apiService = RestaurantApiService();
  Future<Restaurant>? _restaurantDetailFuture;
  
  // State untuk melacak status favorit
  bool _isFavorite = false; 

  @override
  void initState() {
    super.initState();
    _fetchDetail();
    // 1. Cek status favorit saat halaman dimuat
    // _checkFavoriteStatus(); 
  }

  void _fetchDetail() {
    setState(() {
      _restaurantDetailFuture = _apiService.fetchRestaurantDetail(widget.restaurantId);
    });
  }
  // Metode placeholder untuk toggle status favorit
  Future<void> _toggleFavorite(Restaurant restaurant) async {      
      final String message = _isFavorite ? 'Dihapus dari Favorit.' : 'Ditambahkan ke Favorit.';
      final Color color = _isFavorite ? Colors.red : Colors.green;

      // Placeholder: Kita toggle manual dan tampilkan Snackbar 
      setState(() {
         _isFavorite = !_isFavorite;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
        ),
      );
    // }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Restaurant>(
        future: _restaurantDetailFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.orange));
          } else if (snapshot.hasError) {
            return Center(child: Text('Error loading detail: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            final restaurant = snapshot.data!;
            
            // Cek properti penting agar tidak null
            final name = restaurant.name ?? 'Nama Restoran';
            final city = restaurant.city ?? 'N/A';
            final address = restaurant.address ?? 'N/A';
            final rating = restaurant.rating?.toStringAsFixed(1) ?? 'N/A';
            final pictureId = restaurant.pictureId ?? '';
            final imageUrl = pictureId.isNotEmpty 
                ? RestaurantApiService.pictureBaseUrl + pictureId 
                : 'https://via.placeholder.com/600x400';

            return CustomScrollView(
              slivers: <Widget>[
                // 1. AppBar dengan Gambar (SliverAppBar)
                SliverAppBar(
                  expandedHeight: 250.0,
                  floating: false,
                  pinned: true,
                  backgroundColor: Colors.orange,
                  flexibleSpace: FlexibleSpaceBar(
                    title: Text(
                      name,
                      style: const TextStyle(fontSize: 16),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    background: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => 
                          const Center(child: Icon(Icons.restaurant, size: 100, color: Colors.grey)),
                    ),
                  ),
                  actions: <Widget>[
                    // Tombol Favorit
                    IconButton(
                      icon: Icon(
                        _isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: _isFavorite ? Colors.red : Colors.white,
                      ),
                      onPressed: () => _toggleFavorite(restaurant),
                    ),
                  ],
                ),

                SliverList(
                  delegate: SliverChildListDelegate(
                    [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Nama dan Rating
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    name,
                                    style: const TextStyle(
                                      fontSize: 24.0,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Row(
                                  children: [
                                    const Icon(Icons.star, color: Colors.amber),
                                    Text(
                                      rating,
                                      style: const TextStyle(fontSize: 18.0),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 8.0),
                            
                            // Kota dan Alamat
                            _buildInfoRow(Icons.location_on, '$city, $address'),
                            const SizedBox(height: 16.0),

                            // Kategori
                            const Text(
                              'Kategori:',
                              style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8.0),
                            _buildCategoryChips(restaurant.categories),
                            const Divider(),

                            // Deskripsi
                            const Text(
                              'Deskripsi:',
                              style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              restaurant.description ?? 'Deskripsi tidak tersedia.',
                              textAlign: TextAlign.justify,
                            ),
                            const Divider(),
                            
                            // Menu Makanan
                            _buildMenuSection('Menu Makanan', restaurant.menus?.foods),
                            const Divider(),
                            
                            // Menu Minuman
                            _buildMenuSection('Menu Minuman', restaurant.menus?.drinks),
                            const Divider(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }
          return const Center(child: Text('Detail restoran tidak ditemukan.'));
        },
      ),
    );
  }
  
  // Widget pembantu untuk baris info (Kota/Alamat)
  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16.0, color: Colors.grey),
        const SizedBox(width: 4.0),
        Expanded(child: Text(text, style: const TextStyle(color: Colors.grey))),
      ],
    );
  }

  // Widget pembantu untuk menampilkan kategori dalam bentuk chips
  Widget _buildCategoryChips(List<Category>? categories) {
    if (categories == null || categories.isEmpty) {
      return const Text('Tidak ada kategori.');
    }
    return Wrap(
      spacing: 8.0,
      runSpacing: 4.0,
      children: categories
          .map((c) => Chip(
                label: Text(c.name ?? 'N/A'),
                backgroundColor: Colors.orange.shade100,
              ))
          .toList(),
    );
  }

  // Widget pembantu untuk menampilkan menu
  Widget _buildMenuSection(String title, List<MenuItem>? items) {
    if (items == null || items.isEmpty) {
      return Container(); // Jangan tampilkan jika kosong
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8.0),
        Wrap(
          spacing: 8.0,
          runSpacing: 4.0,
          children: items
              .map((i) => Chip(
                    label: Text(i.name ?? 'N/A'),
                    backgroundColor: Colors.grey.shade200,
                  ))
              .toList(),
        ),
      ],
    );
  }
}