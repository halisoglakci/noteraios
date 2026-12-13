import 'package:flutter/material.dart';

import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'services/auth_service.dart';
import 'models/app_user.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const NoteraApp());
}

class NoteraApp extends StatelessWidget {
  const NoteraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notera',
      debugShowCheckedModeBanner: false,
      home: const AuthGate(),
    );
  }
}

// Oturum kontrolü
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _authService = AuthService();

  late Future<AppUser?> _sessionFuture;

  @override
  void initState() {
    super.initState();

    _sessionFuture = _authService.getCurrentUser();
  }

  // Bağlantı hatasında tekrar deneme
  void _retry() {
    setState(() {
      _sessionFuture = _authService.getCurrentUser();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppUser?>(
      future: _sessionFuture,
      builder: (context, snapshot) {

        // 1. Oturum kontrol ediliyor
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment:
                    MainAxisAlignment.center,
                children: [
                  Text(
                    'Notera',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 24),
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Oturum kontrol ediliyor...'),
                ],
              ),
            ),
          );
        }

        // 2. Bağlantı veya sunucu hatası
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment:
                      MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Oturum doğrulanamadı.',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Sunucu bağlantısını kontrol ediniz.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _retry,
                      child: const Text('Tekrar Dene'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        // 3. Geçerli oturum varsa ana ekran
        if (snapshot.data != null) {
          return const HomeScreen();
        }

        // 4. Geçerli oturum yoksa giriş ekranı
        return const LoginScreen();
      },
    );
  }
}