import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ArticleSkeleton extends StatelessWidget {
  final bool isHeadline;
  final bool isTrending;

  const ArticleSkeleton({
    super.key,
    this.isHeadline = false,
    this.isTrending = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: isHeadline ? 0 : 16),
      elevation: isHeadline ? 6 : (isTrending ? 4 : 2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isHeadline ? 20 : 12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Featured Image Skeleton
          _buildShimmer(
            SizedBox(
              height: isHeadline
                  ? 140
                  : isTrending
                  ? 90
                  : 120,
              width: double.infinity,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(isHeadline ? 20 : 12),
                  ),
                ),
              ),
            ),
          ),

          // Content Skeleton
          Padding(
            padding: EdgeInsets.all(isHeadline ? 20 : 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category Badge Skeleton
                _buildShimmer(
                  Container(
                    height: 20,
                    width: 80,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),

                SizedBox(height: isHeadline ? 10 : 6),

                // Title Skeleton (2 lines)
                _buildShimmer(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 16,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      SizedBox(height: isHeadline ? 6 : 4),
                      Container(
                        height: 16,
                        width: isHeadline ? double.infinity : 250,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: isHeadline ? 10 : 6),

                // Excerpt Skeleton
                if (!isTrending)
                  _buildShimmer(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 14,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        SizedBox(height: 4),
                        Container(
                          height: 14,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ),

                SizedBox(height: isHeadline ? 12 : 8),

                // Meta Information Skeleton
                Row(
                  children: [
                    Container(
                      height: 12,
                      width: 100,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    SizedBox(width: 16),
                    Container(
                      height: 12,
                      width: 80,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmer(Widget child) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: child,
    );
  }
}

class ArticleSkeletonList extends StatelessWidget {
  final int itemCount;

  const ArticleSkeletonList({
    super.key,
    this.itemCount = 3,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        return ArticleSkeleton(
          isHeadline: index == 0,
        );
      },
    );
  }
}
