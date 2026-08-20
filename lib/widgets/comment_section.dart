import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/comment_provider.dart';

class CommentSection extends StatelessWidget {
  final int postId;
  const CommentSection({super.key, required this.postId});

  @override
  Widget build(BuildContext context) {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final commentController = TextEditingController();
    return ChangeNotifierProvider<CommentProvider>(
      create: (_) => CommentProvider()..fetchComments(postId),
      child: Consumer<CommentProvider>(
        builder: (context, provider, child) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (provider.loading)
                const Center(child: CircularProgressIndicator()),
              if (provider.error != null)
                Center(child: Text('Gagal memuat komentar: ${provider.error}')),
              if (!provider.loading && provider.comments.isEmpty)
                const Center(child: Text('Belum ada komentar.')),
              if (!provider.loading && provider.comments.isNotEmpty)
                ListView.separated(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: provider.comments.length,
                  separatorBuilder: (_, __) => Divider(),
                  itemBuilder: (context, i) {
                    final c = provider.comments[i];
                    return ListTile(
                      leading: CircleAvatar(
                        child: Text(
                          c.authorName.isNotEmpty
                              ? c.authorName[0].toUpperCase()
                              : '?',
                        ),
                      ),
                      title: Text(c.authorName),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.content),
                          Text(
                            c.date,
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              const SizedBox(height: 24),
              const Text(
                'Tulis Komentar',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nama'),
              ),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
              ),
              TextField(
                controller: commentController,
                decoration: const InputDecoration(labelText: 'Komentar'),
                minLines: 2,
                maxLines: 4,
              ),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                icon: const Icon(Icons.send),
                label: const Text('Kirim Komentar'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () async {
                  final name = nameController.text.trim();
                  final email = emailController.text.trim();
                  final comment = commentController.text.trim();
                  final emailRegex = RegExp(r"^[^@\s]+@[^@\s]+\.[^@\s]+");
                  if (name.isEmpty || email.isEmpty || comment.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Semua field wajib diisi')),
                    );
                    return;
                  }
                  if (!emailRegex.hasMatch(email)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Email tidak valid')),
                    );
                    return;
                  }
                  final success = await provider.sendComment(
                    postId: postId,
                    authorName: name,
                    authorEmail: email,
                    content: comment,
                  );
                  if (success) {
                    commentController.clear();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Komentar berhasil dikirim'),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Gagal mengirim komentar: ${provider.error ?? ''}',
                        ),
                      ),
                    );
                  }
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
