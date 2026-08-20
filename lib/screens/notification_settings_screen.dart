import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/notification_provider.dart';

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Pengaturan Notifikasi',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
        ),
        backgroundColor: isDarkMode ? Colors.grey[850] : Colors.white,
        foregroundColor: isDarkMode ? Colors.white : Colors.black87,
        elevation: 0,
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: isDarkMode ? Colors.grey[700] : Colors.grey[200],
          ),
        ),
      ),
      body: Consumer<NotificationProvider>(
        builder: (context, notificationProvider, child) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Header Info
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.grey[800] : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.notifications_active,
                        color: Colors.blue,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Notifikasi Push',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: isDarkMode ? Colors.white : Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            notificationProvider.getNotificationSummary(),
                            style: TextStyle(
                              fontSize: 14,
                              color: isDarkMode
                                  ? Colors.grey[300]
                                  : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Main Toggle
              _buildSettingCard(
                context,
                title: 'Aktifkan Notifikasi',
                subtitle: 'Terima notifikasi berita dari Satujurnal',
                icon: Icons.notifications,
                value: notificationProvider.isNotificationsEnabled,
                onChanged: (value) =>
                    notificationProvider.toggleNotifications(value),
                isMainToggle: true,
              ),

              const SizedBox(height: 16),

              // Breaking News Toggle
              _buildSettingCard(
                context,
                title: 'Breaking News',
                subtitle: 'Berita terbaru dan urgent',
                icon: Icons.flash_on,
                iconColor: Colors.red,
                value: notificationProvider.breakingNewsEnabled,
                onChanged: notificationProvider.isNotificationsEnabled
                    ? (value) => notificationProvider.toggleBreakingNews(value)
                    : null,
              ),

              const SizedBox(height: 12),

              // General News Toggle
              _buildSettingCard(
                context,
                title: 'Berita Umum',
                subtitle: 'Artikel dan berita reguler',
                icon: Icons.article,
                iconColor: Colors.blue,
                value: notificationProvider.generalNewsEnabled,
                onChanged: notificationProvider.isNotificationsEnabled
                    ? (value) => notificationProvider.toggleGeneralNews(value)
                    : null,
              ),

              const SizedBox(height: 24),

              // Categories Section
              Text(
                'Kategori Berita',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Pilih kategori berita yang ingin Anda terima notifikasinya',
                style: TextStyle(
                  fontSize: 14,
                  color: isDarkMode ? Colors.grey[300] : Colors.grey[600],
                ),
              ),
              const SizedBox(height: 16),

              // Category Toggles
              ...notificationProvider.availableCategories.map((category) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildCategoryCard(
                    context,
                    category: category,
                    value: notificationProvider.isCategoryEnabled(category),
                    onChanged: notificationProvider.isNotificationsEnabled
                        ? (value) => notificationProvider
                              .toggleCategoryNotification(category, value)
                        : null,
                  ),
                );
              }),

              const SizedBox(height: 24),

              // FCM Token Info (Debug)
              if (notificationProvider.fcmToken != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDarkMode ? Colors.grey[800] : Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Device Token (Debug)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDarkMode
                              ? Colors.grey[300]
                              : Colors.grey[700],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        notificationProvider.fcmToken!,
                        style: TextStyle(
                          fontSize: 12,
                          fontFamily: 'monospace',
                          color: isDarkMode
                              ? Colors.grey[400]
                              : Colors.grey[600],
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 100), // Bottom padding
            ],
          );
        },
      ),
    );
  }

  Widget _buildSettingCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    Color? iconColor,
    required bool value,
    required void Function(bool)? onChanged,
    bool isMainToggle = false,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: isMainToggle
            ? Border.all(
                color: value
                    ? Colors.blue.withOpacity(0.3)
                    : Colors.transparent,
                width: 2,
              )
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: (iconColor ?? Colors.blue).withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor ?? Colors.blue, size: 20),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 14,
            color: isDarkMode ? Colors.grey[300] : Colors.grey[600],
          ),
        ),
        trailing: Switch.adaptive(
          value: value,
          onChanged: onChanged,
          activeColor: Colors.blue,
        ),
      ),
    );
  }

  Widget _buildCategoryCard(
    BuildContext context, {
    required String category,
    required bool value,
    required void Function(bool)? onChanged,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // Category icons and colors
    final categoryConfig = _getCategoryConfig(category);

    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: categoryConfig['color'].withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            categoryConfig['icon'],
            color: categoryConfig['color'],
            size: 18,
          ),
        ),
        title: Text(
          categoryConfig['name'],
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
        trailing: Switch.adaptive(
          value: value,
          onChanged: onChanged,
          activeColor: Colors.blue,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }

  Map<String, dynamic> _getCategoryConfig(String category) {
    switch (category) {
      case 'politik':
        return {
          'name': 'Politik',
          'icon': Icons.account_balance,
          'color': Colors.red,
        };
      case 'ekonomi':
        return {
          'name': 'Ekonomi',
          'icon': Icons.trending_up,
          'color': Colors.green,
        };
      case 'olahraga':
        return {
          'name': 'Olahraga',
          'icon': Icons.sports_soccer,
          'color': Colors.orange,
        };
      case 'teknologi':
        return {
          'name': 'Teknologi',
          'icon': Icons.computer,
          'color': Colors.blue,
        };
      case 'hiburan':
        return {'name': 'Hiburan', 'icon': Icons.movie, 'color': Colors.purple};
      case 'kesehatan':
        return {
          'name': 'Kesehatan',
          'icon': Icons.medical_services,
          'color': Colors.teal,
        };
      case 'pendidikan':
        return {
          'name': 'Pendidikan',
          'icon': Icons.school,
          'color': Colors.indigo,
        };
      case 'internasional':
        return {
          'name': 'Internasional',
          'icon': Icons.public,
          'color': Colors.cyan,
        };
      default:
        return {
          'name': category.toUpperCase(),
          'icon': Icons.article,
          'color': Colors.grey,
        };
    }
  }
}
