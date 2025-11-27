import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:latihan_responsi/pages/home_tab.dart';
import 'models/user_model.dart';
import 'pages/login_page.dart';
import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  // Daftarkan Hive Adapter
  Hive.registerAdapter(UserAdapter()); 
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyToko App',
      theme: ThemeData(primarySwatch: Colors.orange),
      debugShowCheckedModeBanner: false,
      // Cek session untuk navigasi awal
      home: FutureBuilder<String?>(
        future: AuthService().getSessionUsername(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          // Jika username ada di session, navigasi ke Halaman Utama
          if (snapshot.data != null) {
            return const HomeTab();
          }
          // Jika tidak ada session, navigasi ke Halaman Login
          return const LoginPage();
        },
      ),
    );
  }
}