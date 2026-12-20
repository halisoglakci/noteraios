import 'package:flutter/material.dart';
import 'package:notera_mobile/screens/song_list_screen.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';
import 'admin_screen.dart';
import 'favorites_screen.dart';
import 'login_screen.dart';
import 'recognition_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _authService = AuthService();

  late Future<AppUser?> _userFuture;

  bool _isLoggingOut = false;

  @override
  void initState() {
    super.initState();

    _userFuture = _authService.getCurrentUser();
  }

  // Kullanıcı çıkış işlemi
  Future<void> _logout() async {
    if (_isLoggingOut) return;

    // Çıkış onayı
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Çıkış Yap'),
          content: const Text(
            'Hesabınızdan çıkış yapmak istediğinize emin misiniz?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Vazgeç'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Çıkış Yap'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    setState(() {
      _isLoggingOut = true;
    });

    try {
      // Saklanan JWT token'ını sil
      await _authService.logout();

      if (!mounted) return;

      // Giriş ekranına yönlendir
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Çıkış işlemi başarısız.'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoggingOut = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notera'),
        actions: [
          IconButton(
            onPressed: _isLoggingOut ? null : _logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Çıkış Yap',
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Kullanıcı bilgileri
              FutureBuilder<AppUser?>(
                future: _userFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CircularProgressIndicator();
                  }

                  if (snapshot.hasError || snapshot.data == null) {
                    return const Text('Kullanıcı bilgileri alınamadı.');
                  }

                  final user = snapshot.data!;

                  // Kullanıcının rolüne göre görünüm belirleme
                  final roleText = user.isAdmin
                      ? 'Admin'
                      : user.isUser
                      ? 'User'
                      : 'Rol tanımlanmamış';

                  final roleColor = user.isAdmin
                      ? Colors.deepPurple
                      : user.isUser
                      ? Colors.blue
                      : Colors.grey;

                  final roleIcon = user.isAdmin
                      ? Icons.admin_panel_settings
                      : user.isUser
                      ? Icons.person
                      : Icons.help_outline;

                  return Column(
                    children: [
                      const Icon(Icons.account_circle, size: 72),
                      const SizedBox(height: 12),
                      Text(
                        'Hoş geldin, ${user.userName}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        user.email,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Kullanıcı rolünün gösterilmesi
                      Chip(
                        avatar: Icon(roleIcon, color: roleColor, size: 20),
                        label: Text(
                          roleText,
                          style: TextStyle(
                            color: roleColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        backgroundColor: roleColor.withValues(alpha: 0.1),
                        side: BorderSide(color: roleColor),
                      ),
                      // Sadece Admin kullanıcılarına Yönetici Paneli butonu
                      if (user.isAdmin) ...[
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: _isLoggingOut
                              ? null
                              : () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const AdminScreen(),
                                    ),
                                  );
                                },
                          icon: const Icon(Icons.admin_panel_settings),
                          label: const Text('Yönetici Paneli'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),

              const SizedBox(height: 40),

              // Şarkı Listesine geçiş
              ElevatedButton(
                onPressed: _isLoggingOut
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SongListScreen(),
                          ),
                        );
                      },
                child: const Text('Şarkıları Gör'),
              ),

              const SizedBox(height: 16),

              // Favoriler ekranına geçiş
              ElevatedButton.icon(
                onPressed: _isLoggingOut
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const FavoritesScreen(),
                          ),
                        );
                      },
                icon: const Icon(Icons.favorite, color: Colors.red),
                label: const Text('Favorilerim'),
              ),

              const SizedBox(height: 16),

              // Müzik tanıma ekranına geçiş
              ElevatedButton.icon(
                onPressed: _isLoggingOut
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const RecognitionScreen(),
                          ),
                        );
                      },
                icon: const Icon(Icons.mic),
                label: const Text('Müzik Tanıma'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
