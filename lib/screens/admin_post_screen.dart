import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../services/wordpress_admin_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';


/// Halaman login admin WordPress dan posting berita
class AdminPostScreen extends StatefulWidget {
  const AdminPostScreen({super.key});

  @override
  State<AdminPostScreen> createState() => _AdminPostScreenState();
}

class _AdminPostScreenState extends State<AdminPostScreen> {
  @override
  void initState() {
    super.initState();
    _wpService = WordPressAdminService(
      baseUrl: 'https://satujurnal.com/wp-json',
    );
    _fetchCategories();
    _restoreSession();
  }

  Future<void> _loginAdmin() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();
    try {
      final success = await _wpService.loginAdmin(
        username: username,
        password: password,
      );
      if (success) {
        // Simpan token JWT ke shared_preferences agar persist
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('jwt_token', _wpService.jwtToken ?? '');
      }
      setState(() {
        _isLoggedIn = success;
        _isLoading = false;
        _errorMessage = success
            ? null
            : 'Login gagal. Username/password salah atau server error.';
      });
      if (!success) {
        print('Login gagal: username/password salah atau server error');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Terjadi error: ${e.toString()}';
      });
      print('Login error: $e');
    }
  }

  final ImagePicker _picker = ImagePicker();
  Future<void> _fetchCategories() async {
    final url = Uri.parse(
      'https://satujurnal.com/wp-json/wp/v2/categories?per_page=100',
    );
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      setState(() {
        _categories = data
            .map<Map<String, dynamic>>(
              (e) => {'id': e['id'], 'name': e['name']},
            )
            .toList();
      });
    }
  }

  void _restoreSession() {
    // Simpan token JWT di memory (bisa pakai shared_preferences untuk persist)
    SharedPreferences.getInstance().then((prefs) {
      final token = prefs.getString('jwt_token');
      if (token != null) {
        _wpService.jwtToken = token;
        setState(() {
          _isLoggedIn = true;
        });
      }
    });
  }

  // Method dan initState hanya dideklarasikan satu kali di bawah
  // State tambahan untuk form komplit
  // Kategori dari WordPress
  List<Map<String, dynamic>> _categories = [];
  int? _selectedCategoryId;
  String _status = 'publish';
  bool _isUploadingImage = false;
  List<String> _insertedImages = [];
  // bool _isUploadingImage = false; // dihapus karena tidak digunakan
  // String _contentHtml = ''; // Sudah dihapus karena tidak digunakan
  // State untuk login admin
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoggedIn = false;
  bool _isLoading = false;
  String? _errorMessage;
  // State untuk form posting
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  late WordPressAdminService _wpService;
  String? _selectedFeaturedImagePath;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _insertFormatting(String before, String after) {
    final text = _contentController.text;
    final selection = _contentController.selection;
    final selectedText =
        text.substring(selection.start, selection.end);
    final newText = text.replaceRange(
      selection.start,
      selection.end,
      '$before$selectedText$after',
    );
    _contentController.text = newText;
    _contentController.selection = TextSelection.fromPosition(
      TextPosition(offset: selection.start + before.length + selectedText.length),
    );
  }

  Future<void> _insertImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    setState(() => _isUploadingImage = true);

    try {
      final imageUrl = await _wpService.uploadImage(picked.path);
      if (imageUrl != null && mounted) {
        final imgTag =
            '\n<img src="$imageUrl" style="max-width:100%; height:auto;" />\n';
        final currentText = _contentController.text;
        _contentController.text = '$currentText$imgTag';

        setState(() {
          _insertedImages.add(imageUrl);
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✓ Gambar berhasil disisipkan!'),
              duration: Duration(seconds: 2),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✗ Gagal upload gambar'),
            duration: Duration(seconds: 2),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✗ Error: $e'),
            duration: const Duration(seconds: 2),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUploadingImage = false);
      }
    }
  }

  void _removeImage(String imageUrl) {
    setState(() {
      _insertedImages.remove(imageUrl);
      final currentText = _contentController.text;
      final imgTag =
          '<img src="$imageUrl" style="max-width:100%; height:auto;" />';
      _contentController.text = currentText.replaceAll(imgTag, '').trim();
    });
  }

  Widget _formatButton(IconData icon, String label, VoidCallback onPressed,
      {bool isLoading = false}) {
    return Tooltip(
      message: label,
      child: IconButton(
        icon: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                ),
              )
            : Icon(icon, size: 20),
        onPressed: isLoading ? null : onPressed,
        constraints: const BoxConstraints(
          minWidth: 32,
          minHeight: 32,
        ),
        padding: EdgeInsets.zero,
        iconSize: 20,
      ),
    );
  }

  Future<void> _submitPostKomplit() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    HapticFeedback.mediumImpact();

    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    final categories = _selectedCategoryId != null ? [_selectedCategoryId!] : null;

    if (title.isEmpty || content.isEmpty) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Judul dan isi berita wajib diisi.';
      });
      return;
    }

    String? featuredImageUrl;
    if (_selectedFeaturedImagePath != null) {
      featuredImageUrl = await _wpService.uploadImage(_selectedFeaturedImagePath!);
      if (featuredImageUrl == null) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Gagal upload gambar. Coba lagi.';
        });
        return;
      }
    }

    final success = await _wpService.postBerita(
      title: title,
      content: content,
      status: _status,
      categories: categories,
      featuredImagePath: featuredImageUrl,
    );

    setState(() {
      _isLoading = false;
      _errorMessage = success ? null : 'Gagal posting berita.';
    });

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Posting berhasil dikirim!')),
      );
      _titleController.clear();
      _contentController.clear();
      setState(() {
        _selectedFeaturedImagePath = null;
        _status = 'publish';
        _selectedCategoryId = null;
        _insertedImages.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Posting')),
      body: _isLoggedIn ? _buildPostForm() : _buildLoginForm(),
    );
  }

  Widget _buildLoginForm() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Login Admin WordPress',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _usernameController,
            decoration: const InputDecoration(labelText: 'Username'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _passwordController,
            decoration: const InputDecoration(labelText: 'Password'),
            obscureText: true,
          ),
          const SizedBox(height: 24),
          if (_errorMessage != null)
            Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading
                  ? null
                  : () async {
                      FocusScope.of(context).unfocus();
                      await _loginAdmin();
                    },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontWeight: FontWeight.bold),
              ),
              child: _isLoading
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 12),
                        const Text('Memproses...'),
                      ],
                    )
                  : const Text('Login'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const Text(
            'Buat Posting Berita',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),

          // Section 1: Title
          _buildSection(
            title: 'Judul Berita',
            child: TextField(
              controller: _titleController,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              maxLines: 1,
              decoration: InputDecoration(
                hintText: 'Masukkan judul berita...',
                hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                prefixIcon: const Icon(Icons.title, size: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                isDense: true,
              ),
            ),
          ),

          // Section 2: Featured Image
          _buildSection(
            title: 'Featured Image',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_selectedFeaturedImagePath != null)
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: _selectedFeaturedImagePath!.startsWith('http')
                            ? CachedNetworkImage(
                                imageUrl: _selectedFeaturedImagePath!,
                                fit: BoxFit.cover,
                                height: 180,
                                width: double.infinity,
                                placeholder: (context, url) => Container(
                                  height: 180,
                                  color: Colors.grey[200],
                                  child: const Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                ),
                                errorWidget: (context, url, error) => Container(
                                  height: 180,
                                  color: Colors.grey[200],
                                  child: const Icon(
                                    Icons.image_not_supported,
                                    color: Colors.grey,
                                  ),
                                ),
                              )
                            : Image.file(
                                File(_selectedFeaturedImagePath!),
                                fit: BoxFit.cover,
                                height: 180,
                                width: double.infinity,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                  height: 180,
                                  color: Colors.grey[200],
                                  child: const Icon(
                                    Icons.image_not_supported,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon:
                                const Icon(Icons.close, color: Colors.white),
                            onPressed: () {
                              setState(
                                  () => _selectedFeaturedImagePath = null);
                            },
                            constraints:
                                const BoxConstraints(minWidth: 40, minHeight: 40),
                            padding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  Container(
                    height: 180,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.grey[50],
                    ),
                    child: const Center(
                      child: Icon(Icons.image_outlined,
                          size: 48, color: Colors.grey),
                    ),
                  ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  icon: const Icon(Icons.upload_file),
                  label: const Text('Pilih Featured Image'),
                  onPressed: () async {
                    final picked =
                        await _picker.pickImage(source: ImageSource.gallery);
                    if (picked != null) {
                      setState(() => _selectedFeaturedImagePath = picked.path);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          // Section 3: Rich Text Content
          _buildSection(
            title: 'Isi Berita',
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Colors.grey[300]!),
                      ),
                      color: Colors.grey[50],
                    ),
                    child: Column(
                      children: [
                        // Row 1: Text Formatting
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            _formatButton(Icons.format_bold, 'Bold', () {
                              _insertFormatting('<b>', '</b>');
                            }),
                            _formatButton(Icons.format_italic, 'Italic', () {
                              _insertFormatting('<i>', '</i>');
                            }),
                            _formatButton(
                              Icons.format_underlined,
                              'Underline',
                              () {
                                _insertFormatting('<u>', '</u>');
                              },
                            ),
                            Container(width: 8),
                            _formatButton(Icons.title, 'Heading', () {
                              _insertFormatting('<h3>', '</h3>');
                            }),
                            _formatButton(
                              Icons.format_list_bulleted,
                              'List',
                              () {
                                _insertFormatting('<ul><li>', '</li></ul>');
                              },
                            ),
                            _formatButton(
                              Icons.format_quote,
                              'Quote',
                              () {
                                _insertFormatting(
                                    '<blockquote>', '</blockquote>');
                              },
                            ),
                          ],
                        ),
                        // Row 2: Link & Image
                        Row(
                          children: [
                            _formatButton(Icons.link, 'Link', () {
                              _insertFormatting(
                                  '<a href="https://contoh.com">', '</a>');
                            }),
                            _formatButton(
                              Icons.image,
                              'Gambar',
                              () {
                                _insertImage();
                              },
                              isLoading: _isUploadingImage,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  TextField(
                    controller: _contentController,
                    maxLines: 12,
                    decoration: InputDecoration(
                      hintText: 'Tulis isi berita di sini...',
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.all(12),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Section 4: Category
          _buildSection(
            title: 'Kategori',
            child: DropdownButtonFormField<int>(
              value: _selectedCategoryId,
              decoration: InputDecoration(
                labelText: 'Kategori',
                labelStyle: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[600],
                ),
                prefixIcon: const Icon(Icons.category, size: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                isDense: true,
              ),
              items: _categories
                  .map(
                    (cat) => DropdownMenuItem<int>(
                      value: cat['id'],
                      child: Text(
                        cat['name'],
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (val) => setState(() => _selectedCategoryId = val),
            ),
          ),

          // Section 5: Image Gallery Preview
          if (_insertedImages.isNotEmpty)
            _buildSection(
              title: 'Gambar yang Disisipkan',
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 1,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: _insertedImages.length,
                itemBuilder: (context, index) {
                  final imageUrl = _insertedImages[index];
                  return Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            color: Colors.grey[200],
                            child: const Center(
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: Colors.grey[200],
                            child: const Icon(Icons.error, color: Colors.red),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.close,
                                color: Colors.white, size: 16),
                            onPressed: () => _removeImage(imageUrl),
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 32,
                            ),
                            padding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

          // Error Message
          if (_errorMessage != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                border: Border.all(color: Colors.red[200]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.error, color: Colors.red[700]),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: TextStyle(color: Colors.red[700]),
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 20),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Simpan Draf'),
                  onPressed: _isLoading
                      ? null
                      : () {
                          HapticFeedback.mediumImpact();
                          setState(() => _status = 'draft');
                          _submitPostKomplit();
                        },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  icon: _isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send),
                  label: _isLoading
                      ? const Text('Memproses...')
                      : const Text('Publikasikan'),
                  onPressed: _isLoading
                      ? null
                      : () {
                          HapticFeedback.mediumImpact();
                          setState(() => _status = 'publish');
                          _submitPostKomplit();
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        child,
        const SizedBox(height: 20),
      ],
    );
  }
}
