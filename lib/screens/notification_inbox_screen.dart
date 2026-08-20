import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/notification_inbox_provider.dart';
import '../models/notification_model.dart';

class NotificationInboxScreen extends StatefulWidget {
  const NotificationInboxScreen({super.key});

  @override
  State<NotificationInboxScreen> createState() =>
      _NotificationInboxScreenState();
}

class _NotificationInboxScreenState extends State<NotificationInboxScreen> {
  String _selectedFilter = 'Semua';
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    // Initialize inbox jika belum
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationInboxProvider>().initializeInbox();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Notifikasi',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          // Mark all as read button
          Consumer<NotificationInboxProvider>(
            builder: (context, provider, child) {
              if (provider.unreadCount > 0) {
                return IconButton(
                  icon: const Icon(Icons.done_all),
                  tooltip: 'Tandai semua sudah dibaca',
                  onPressed: () {
                    provider.markAllAsRead();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Semua notifikasi ditandai sudah dibaca'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
          // More options menu
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              final provider = context.read<NotificationInboxProvider>();
              switch (value) {
                case 'delete_read':
                  _showDeleteReadDialog(provider);
                  break;
                case 'delete_all':
                  _showDeleteAllDialog(provider);
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'delete_read',
                child: Row(
                  children: [
                    Icon(Icons.delete_sweep, color: Colors.grey),
                    SizedBox(width: 8),
                    Text('Hapus yang sudah dibaca'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete_all',
                child: Row(
                  children: [
                    Icon(Icons.delete_forever, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Hapus semua'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari notifikasi...',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          // Filter tabs
          Container(
            color: Colors.white,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _buildFilterChip('Semua'),
                  _buildFilterChip('Belum dibaca'),
                  _buildFilterChip('Breaking News'),
                  _buildFilterChip('Hari ini'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Notifications list
          Expanded(
            child: Consumer<NotificationInboxProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF2196F3)),
                  );
                }

                List<NotificationModel> notifications =
                    _getFilteredNotifications(provider);

                if (notifications.isEmpty) {
                  return _buildEmptyState();
                }

                return RefreshIndicator(
                  onRefresh: () => provider.refresh(),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      final notification = notifications[index];
                      return _buildNotificationCard(notification, provider);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _selectedFilter == label;

    return Padding(
      padding: const EdgeInsets.only(right: 8, bottom: 16),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedFilter = selected ? label : 'Semua';
          });
        },
        selectedColor: const Color(0xFF2196F3).withOpacity(0.2),
        checkmarkColor: const Color(0xFF2196F3),
        labelStyle: TextStyle(
          color: isSelected ? const Color(0xFF2196F3) : Colors.grey[600],
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }

  List<NotificationModel> _getFilteredNotifications(
    NotificationInboxProvider provider,
  ) {
    List<NotificationModel> notifications;

    // Apply filter
    switch (_selectedFilter) {
      case 'Belum dibaca':
        notifications = provider.unreadNotifications;
        break;
      case 'Breaking News':
        notifications = provider.breakingNews;
        break;
      case 'Hari ini':
        notifications = provider.todayNotifications;
        break;
      default:
        notifications = provider.notifications;
    }

    // Apply search
    if (_searchQuery.isNotEmpty) {
      notifications = provider.searchNotifications(_searchQuery);
    }

    return notifications;
  }

  Widget _buildNotificationCard(
    NotificationModel notification,
    NotificationInboxProvider provider,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: notification.isRead ? 0.5 : 2,
      color: notification.isRead ? Colors.grey[50] : Colors.white,
      child: Dismissible(
        key: Key(notification.id),
        background: Container(
          color: Colors.green,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.only(left: 20),
          child: const Icon(Icons.done, color: Colors.white),
        ),
        secondaryBackground: Container(
          color: Colors.red,
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          child: const Icon(Icons.delete, color: Colors.white),
        ),
        onDismissed: (direction) {
          if (direction == DismissDirection.startToEnd) {
            // Mark as read
            provider.markAsRead(notification.id);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Notifikasi ditandai sudah dibaca'),
                duration: Duration(seconds: 2),
              ),
            );
          } else {
            // Delete
            provider.deleteNotification(notification.id);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Notifikasi dihapus'),
                duration: const Duration(seconds: 3),
                action: SnackBarAction(
                  label: 'Urungkan',
                  onPressed: () {
                    provider.addNotification(notification);
                  },
                ),
              ),
            );
          }
        },
        child: ListTile(
          contentPadding: const EdgeInsets.all(16),
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: notification.isRead
                  ? Colors.grey[200]
                  : const Color(0xFF2196F3).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                notification.categoryIcon,
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),
          title: Text(
            notification.title,
            style: TextStyle(
              fontWeight: notification.isRead
                  ? FontWeight.normal
                  : FontWeight.bold,
              color: notification.isRead ? Colors.grey[600] : Colors.black87,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                notification.body,
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    notification.formattedTime,
                    style: TextStyle(color: Colors.grey[500], fontSize: 12),
                  ),
                  const Spacer(),
                  if (!notification.isRead)
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF2196F3),
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ],
          ),
          onTap: () {
            // Mark as read when tapped
            if (!notification.isRead) {
              provider.markAsRead(notification.id);
            }

            // Navigate to article if articleId exists
            if (notification.articleId != null) {
              // TODO: Navigate to article detail
              print('Navigate to article: ${notification.articleId}');
            }
          },
          onLongPress: () {
            _showNotificationOptions(notification, provider);
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_none, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            _selectedFilter == 'Semua'
                ? 'Belum ada notifikasi'
                : 'Tidak ada notifikasi ${_selectedFilter.toLowerCase()}',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Notifikasi akan muncul di sini',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  void _showNotificationOptions(
    NotificationModel notification,
    NotificationInboxProvider provider,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(
                  notification.isRead ? Icons.mark_as_unread : Icons.done,
                  color: const Color(0xFF2196F3),
                ),
                title: Text(
                  notification.isRead
                      ? 'Tandai belum dibaca'
                      : 'Tandai sudah dibaca',
                ),
                onTap: () {
                  Navigator.pop(context);
                  if (notification.isRead) {
                    provider.markAsUnread(notification.id);
                  } else {
                    provider.markAsRead(notification.id);
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Hapus notifikasi'),
                onTap: () {
                  Navigator.pop(context);
                  provider.deleteNotification(notification.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Notifikasi dihapus'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showDeleteReadDialog(NotificationInboxProvider provider) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Notifikasi'),
          content: const Text('Hapus semua notifikasi yang sudah dibaca?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                provider.deleteReadNotifications();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Notifikasi yang sudah dibaca dihapus'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteAllDialog(NotificationInboxProvider provider) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Semua Notifikasi'),
          content: const Text(
            'Hapus semua notifikasi? Tindakan ini tidak dapat dibatalkan.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                provider.deleteAllNotifications();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Semua notifikasi dihapus'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Hapus Semua'),
            ),
          ],
        );
      },
    );
  }
}
