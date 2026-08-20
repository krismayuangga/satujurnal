import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';

class WebviewPage extends StatefulWidget {
  final String title;
  final String url;
  const WebviewPage({super.key, required this.title, required this.url});

  @override
  State<WebviewPage> createState() => _WebviewPageState();
}

class _WebviewPageState extends State<WebviewPage> {
  final _feedbackController = TextEditingController();
  final _nameController = TextEditingController();
  String htmlContent = '';
  bool loading = true;
  String get effectiveUrl {
    // Default otomatis berdasarkan judul
    if (widget.url.isEmpty || !widget.url.contains('/wp-json/wp/v2/')) {
      if (widget.title.toLowerCase().contains('pedoman')) {
        return 'https://satujurnal.com/wp-json/wp/v2/pages/21834';
      } else if (widget.title.toLowerCase().contains('privasi')) {
        return 'https://satujurnal.com/wp-json/wp/v2/pages/3';
      } else {
        return 'https://satujurnal.com/wp-json/wp/v2/pages/2'; // Tentang Kami
      }
    }
    return widget.url;
  }

  @override
  void initState() {
    super.initState();
    fetchHtml();
  }

  Future<void> fetchHtml() async {
    try {
      final response = await http.get(Uri.parse(effectiveUrl));
      if (response.statusCode == 200) {
        try {
          final jsonData = json.decode(response.body);
          final content = jsonData['content']?['rendered'];
          if (content != null && content.isNotEmpty) {
            setState(() {
              htmlContent = content;
              loading = false;
            });
          } else {
            setState(() {
              htmlContent = 'Konten utama tidak ditemukan.';
              loading = false;
            });
          }
        } catch (e) {
          setState(() {
            htmlContent = 'Format respons API tidak valid.';
            loading = false;
          });
        }
      } else {
        setState(() {
          htmlContent = 'Gagal memuat konten.';
          loading = false;
        });
      }
    } catch (e) {
      setState(() {
        htmlContent = 'Terjadi kesalahan: ${e.toString()}';
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Html(data: htmlContent),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.feedback_outlined),
                      label: const Text('Kirim Feedback'),
                      onPressed: () {
                        // Hanya membuka form feedback, tidak ada link lain
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          builder: (ctx) => Padding(
                            padding: EdgeInsets.only(
                              bottom: MediaQuery.of(ctx).viewInsets.bottom,
                              left: 16,
                              right: 16,
                              top: 24,
                            ),
                            child: Wrap(
                              children: [
                                Text(
                                  'Feedback untuk admin',
                                  style: Theme.of(ctx).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: _nameController,
                                  decoration: const InputDecoration(
                                    labelText: 'Nama (opsional)',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: _feedbackController,
                                  decoration: const InputDecoration(
                                    labelText: 'Pesan / Masukan',
                                    border: OutlineInputBorder(),
                                  ),
                                  maxLines: 4,
                                ),
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    child: const Text('Kirim ke Email Admin'),
                                    onPressed: () async {
                                      final name = _nameController.text.trim();
                                      final feedback = _feedbackController.text
                                          .trim();
                                      if (feedback.isEmpty) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Pesan feedback wajib diisi!',
                                            ),
                                          ),
                                        );
                                        return;
                                      }
                                      final subject = Uri.encodeComponent(
                                        'Feedback Satujurnal App',
                                      );
                                      final body = Uri.encodeComponent(
                                        'Nama: ${name.isEmpty ? '-' : name}\nPesan: $feedback',
                                      );
                                      final mailUrl =
                                          'mailto:admin@satujurnal.com?subject=$subject&body=$body';
                                      if (await canLaunchUrl(
                                        Uri.parse(mailUrl),
                                      )) {
                                        await launchUrl(Uri.parse(mailUrl));
                                      } else {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Gagal membuka aplikasi email!',
                                            ),
                                          ),
                                        );
                                      }
                                      Navigator.of(context).pop();
                                      _feedbackController.clear();
                                      _nameController.clear();
                                    },
                                  ),
                                ),
                                const SizedBox(height: 16),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }
}
