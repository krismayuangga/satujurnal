import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/base_auth_provider.dart';
import '../screens/home_screen.dart';
import 'webview_page.dart';
// ...existing code...
// ...existing code...
import '../screens/categories_screen.dart';
import '../screens/search_screen.dart';
import '../screens/bookmark_screen.dart';
import '../screens/notification_settings_screen.dart';
import '../screens/notification_inbox_screen.dart';
import '../screens/auth/login_screen.dart';
import 'admin_post_screen.dart';
import '../widgets/bottom_navigation.dart';

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  int _currentIndex = 0;
  late PageController _pageController;

  final List<Widget> _screens = [
    const HomeScreen(),
    const CategoriesScreen(),
    const SearchScreen(),
    const BookmarkScreen(),
    const ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigation(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
      ),
    );
  }
}

class BookmarkedScreen extends StatelessWidget {
  const BookmarkedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Berita Tersimpan',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF2196F3),
        elevation: 0,
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bookmark_border, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Belum ada berita tersimpan',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Simpan berita menarik untuk dibaca nanti',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// Profile Screen with modern design like Detik app
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.grey[900] : Colors.grey[50],
      body: Consumer<BaseAuthProvider>(
        builder: (context, authProvider, child) {
          return SingleChildScrollView(
            child: Column(
              children: [
                // Header Profile Section
                _buildProfileHeader(context, isDarkMode, authProvider),

                const SizedBox(height: 16),

                // Settings Section
                _buildSettingsSection(context, isDarkMode),

                const SizedBox(height: 16),

                // Support Section
                _buildSupportSection(context, isDarkMode),

                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileHeader(
    BuildContext context,
    bool isDarkMode,
    BaseAuthProvider authProvider,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 32, 16, 16), // lebih kecil
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF2196F3),
            const Color(0xFF2196F3).withValues(alpha: 0.8),
          ],
        ),
      ),
      child: Column(
        children: [
          // Avatar
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: authProvider.currentUser?.photoUrl != null
                ? ClipOval(
                    child: Image.network(
                      authProvider.currentUser!.photoUrl!,
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.person,
                          size: 28,
                          color: Colors.white,
                        );
                      },
                    ),
                  )
                : const Icon(Icons.person, size: 28, color: Colors.white),
          ),

          const SizedBox(height: 8),

          // Auth Section - Dynamic based on login status
          if (authProvider.isLoggedIn) ...[
            // User is logged in
            Text(
              authProvider.currentUser?.displayName ?? 'User',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              authProvider.currentUser?.email ?? '',
              style: const TextStyle(color: Colors.white70, fontSize: 11),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatItem(
                  'Tersimpan',
                  authProvider.currentUser?.bookmarkedArticles.length
                          .toString() ??
                      '0',
                ),
                _buildStatItem(
                  'Kategori',
                  authProvider.currentUser?.favoriteCategories.length
                          .toString() ??
                      '0',
                ),
              ],
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => _showLogoutConfirmation(context, authProvider),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text('Keluar', style: TextStyle(fontSize: 12)),
            ),
          ] else ...[
            // User is not logged in
            const Text(
              'Belum login',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Masuk untuk menyimpan berita favorit dan mendapatkan notifikasi',
              style: TextStyle(color: Colors.white70, fontSize: 11),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => _showLoginScreen(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF2196F3),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Masuk / Daftar',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }

  void _showLoginScreen(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const LoginScreen()));
  }

  void _showLogoutConfirmation(
    BuildContext context,
    BaseAuthProvider authProvider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Apakah Anda yakin ingin keluar dari akun Anda?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              authProvider.signOut();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Berhasil keluar dari akun')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection(BuildContext context, bool isDarkMode) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Text(
              'Pengaturan',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
          ),
          _buildMenuTile(
            context,
            icon: Icons.dark_mode_outlined,
            title: 'Mode Gelap',
            subtitle: 'Ubah tema aplikasi',
            trailing: _buildThemeToggle(context),
            onTap: null,
          ),
          _buildDivider(isDarkMode),
          _buildMenuTile(
            context,
            icon: Icons.person_outline,
            title: 'Informasi Pribadi',
            subtitle: 'Kelola profil dan data pribadi',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => WebviewPage(
                  title: 'Tentang Kami',
                  url: 'https://satujurnal.com/tentang-kami/',
                ),
              ),
            ),
          ),
          _buildDivider(isDarkMode),
          _buildMenuTile(
            context,
            icon: Icons.notifications_outlined,
            title: 'Daftar Notifikasi',
            subtitle: 'Lihat riwayat notifikasi',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NotificationInboxScreen(),
                ),
              );
            },
          ),
          _buildDivider(isDarkMode),
          _buildMenuTile(
            context,
            icon: Icons.notification_add_outlined,
            title: 'Push Notifikasi',
            subtitle: 'Pengaturan pemberitahuan',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NotificationSettingsScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSupportSection(BuildContext context, bool isDarkMode) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Text(
              'Support',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
          ),
          _buildMenuTile(
            context,
            icon: Icons.info_outline,
            title: 'Tentang Kami',
            subtitle: 'Informasi tentang SatuJurnal',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => WebviewPage(
                  title: 'Tentang Kami',
                  url: 'https://satujurnal.com/tentang-kami/',
                ),
              ),
            ),
          ),
          _buildDivider(isDarkMode),
          _buildMenuTile(
            context,
            icon: Icons.feedback_outlined,
            title: 'Feedback',
            subtitle: 'Berikan masukan untuk aplikasi',
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (ctx) => Center(
                  child: Stack(
                    children: [
                      Container(
                        constraints: const BoxConstraints(maxWidth: 320),
                        margin: const EdgeInsets.symmetric(
                          vertical: 24,
                          horizontal: 8,
                        ),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Theme.of(ctx).cardColor,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.06),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.feedback_outlined,
                                  color: Theme.of(ctx).primaryColor,
                                  size: 22,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Kirim Feedback',
                                  style: Theme.of(ctx).textTheme.titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              decoration: InputDecoration(
                                labelText: 'Nama (opsional)',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                filled: true,
                                fillColor:
                                    Theme.of(ctx).brightness == Brightness.dark
                                    ? Colors.grey[900]
                                    : Colors.grey[100],
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              decoration: InputDecoration(
                                labelText: 'Pesan / Masukan',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                filled: true,
                                fillColor:
                                    Theme.of(ctx).brightness == Brightness.dark
                                    ? Colors.grey[900]
                                    : Colors.grey[100],
                              ),
                              maxLines: 4,
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.send_rounded, size: 18),
                                label: const Text(
                                  'Kirim ke Email Admin',
                                  style: TextStyle(fontSize: 13),
                                ),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: () async {
                                  // Implementasi sama seperti di WebviewPage
                                  // ...kode kirim email...
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        top: 16,
                        right: 16,
                        child: IconButton(
                          icon: const Icon(Icons.close, size: 22),
                          onPressed: () => Navigator.of(ctx).pop(),
                          tooltip: 'Tutup',
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          _buildDivider(isDarkMode),
          _buildMenuTile(
            context,
            icon: Icons.privacy_tip_outlined,
            title: 'Kebijakan Privasi',
            subtitle: 'Ketentuan penggunaan data',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => WebviewPage(
                  title: 'Kebijakan Privasi',
                  url: 'https://satujurnal.com/kebijakan-privasi/',
                ),
              ),
            ),
          ),
          _buildDivider(isDarkMode),
          _buildMenuTile(
            context,
            icon: Icons.article_outlined,
            title: 'Pedoman Pemberitaan Media Siber',
            subtitle: 'Standar jurnalistik digital',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => WebviewPage(
                  title: 'Pedoman Pemberitaan Media Siber',
                  url:
                      'https://satujurnal.com/pedoman-pemberitaan-media-siber/',
                ),
              ),
            ),
          ),
          // Divider dan tombol admin di bawah sendiri
          _buildDivider(isDarkMode),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 22),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.admin_panel_settings),
                label: const Text('Admin'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDarkMode ? Colors.blueGrey : Colors.blue,
                  foregroundColor: Colors.white,
                  textStyle: const TextStyle(fontWeight: FontWeight.bold),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const AdminPostScreen(),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return ListTile(
      leading: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: const Color(0xFF2196F3).withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Icon(icon, color: const Color(0xFF2196F3), size: 15),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 13,
          color: isDarkMode ? Colors.white : Colors.black87,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 10,
          color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
        ),
      ),
      trailing:
          trailing ??
          Icon(
            Icons.chevron_right,
            size: 16,
            color: isDarkMode ? Colors.grey[400] : Colors.grey[400],
          ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
    );
  }

  Widget _buildThemeToggle(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return Switch(
          value: themeProvider.isDarkMode,
          onChanged: (value) {
            themeProvider.toggleTheme();
          },
          activeColor: const Color(0xFF2196F3),
        );
      },
    );
  }

  Widget _buildDivider(bool isDarkMode) {
    return Divider(
      height: 1,
      thickness: 1,
      color: isDarkMode ? Colors.grey[700] : Colors.grey[200],
      indent: 72,
      endIndent: 16,
    );
  }

  void _showComingSoonDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Segera Hadir'),
        content: const Text(
          'Fitur ini akan segera tersedia dalam update mendatang.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
