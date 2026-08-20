import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../models/article.dart';
import '../providers/base_auth_provider.dart';

class ArticleCard extends StatelessWidget {
  final Article article;
  final VoidCallback? onTap;
  final bool showBookmark;
  final bool isHeadline;
  final bool isTrending;
  final double? imageHeight;
  final double? titleFontSize;

  const ArticleCard({
    super.key,
    required this.article,
    this.onTap,
    this.showBookmark = true,
    this.isHeadline = false,
    this.isTrending = false,
    this.imageHeight,
    this.titleFontSize,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: isHeadline ? 0 : 16),
      elevation: isHeadline ? 6 : (isTrending ? 4 : 2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isHeadline ? 20 : 12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(isHeadline ? 20 : 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Featured Image dengan Bookmark Button
            if (article.featuredImage.isNotEmpty)
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(isHeadline ? 20 : 12),
                    ),
                    child: SizedBox(
                      height:
                          imageHeight ??
                          (isHeadline
                              ? 140
                              : isTrending
                              ? 90
                              : 120),
                      width: double.infinity,
                      child: CachedNetworkImage(
                        imageUrl: article.featuredImage,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: Colors.grey[200],
                          child: const Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.red,
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: Colors.grey[200],
                          child: const Icon(
                            Icons.image_not_supported,
                            color: Colors.grey,
                            size: 48,
                          ),
                        ),
                      ),
                    ),
                  ),
                  showBookmark
                      ? Positioned(
                          top: 8,
                          right: 8,
                          child: Consumer<BaseAuthProvider>(
                            builder: (context, authProvider, child) {
                              if (!authProvider.isLoggedIn) {
                                return const SizedBox.shrink();
                              }
                              final isBookmarked = authProvider.isBookmarked(
                                article.id.toString(),
                              );
                              return Container(
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.7),
                                  shape: BoxShape.circle,
                                ),
                                child: IconButton(
                                  onPressed: () async {
                                    if (isBookmarked) {
                                      await authProvider.removeBookmark(
                                        article.id.toString(),
                                      );
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Artikel dihapus dari bookmark',
                                            ),
                                            duration: Duration(seconds: 2),
                                          ),
                                        );
                                      }
                                    } else {
                                      await authProvider.addBookmark(
                                        article.id.toString(),
                                      );
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Artikel ditambahkan ke bookmark',
                                            ),
                                            duration: Duration(seconds: 2),
                                          ),
                                        );
                                      }
                                    }
                                  },
                                  icon: Icon(
                                    isBookmarked
                                        ? Icons.bookmark
                                        : Icons.bookmark_border,
                                    color: isBookmarked
                                        ? Colors.red
                                        : Colors.white,
                                    size: 20,
                                  ),
                                  padding: const EdgeInsets.all(8),
                                  constraints: const BoxConstraints(
                                    minWidth: 36,
                                    minHeight: 36,
                                  ),
                                ),
                              );
                            },
                          ),
                        )
                      : const SizedBox.shrink(),
                ],
              ),

            // Content
            Padding(
              padding: EdgeInsets.all(isHeadline ? 20 : 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category Badge
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isHeadline
                          ? Colors.red.withOpacity(0.2)
                          : Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      article.category.toUpperCase(),
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: isHeadline ? 12 : 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  SizedBox(height: isHeadline ? 10 : 6),

                  // Title
                  Text(
                    article.title,
                    style: TextStyle(
                      fontSize:
                          titleFontSize ??
                          (isHeadline
                              ? 20
                              : isTrending
                              ? 14
                              : 16),
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                    ),
                    maxLines: isHeadline ? 3 : 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  SizedBox(height: isHeadline ? 10 : 6),

                  // Excerpt
                  if (article.excerpt.isNotEmpty)
                    Text(
                      article.excerpt,
                      style: TextStyle(
                        fontSize: isHeadline
                            ? 16
                            : isTrending
                            ? 12
                            : 14,
                        color: Colors.grey[600],
                        height: 1.4,
                      ),
                      maxLines: isHeadline ? 3 : 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                  SizedBox(height: isHeadline ? 12 : 8),

                  // Meta Information
                  Row(
                    children: [
                      Icon(
                        Icons.person_outline,
                        size: 14,
                        color: Colors.grey[600],
                      ),
                      SizedBox(width: 4),
                      Text(
                        article.author,
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                      SizedBox(width: 16),
                      Icon(
                        Icons.access_time,
                        size: 14,
                        color: Colors.grey[600],
                      ),
                      SizedBox(width: 4),
                      Text(
                        article.timeAgo,
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
