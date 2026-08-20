import 'package:flutter/material.dart';
import '../models/category.dart' as models;

class CategoryTabs extends StatefulWidget {
  final List<models.Category> categories;
  final Function(String?) onCategorySelected;
  final String? selectedCategory;
  final bool isHomePage; // Parameter untuk membedakan homepage vs menu kategori
  final String? headerTitle; // Parameter untuk header dinamis

  const CategoryTabs({
    super.key,
    required this.categories,
    required this.onCategorySelected,
    this.selectedCategory,
    this.isHomePage = false, // Default false (menu kategori)
    this.headerTitle, // Header dinamis
  });

  @override
  State<CategoryTabs> createState() => _CategoryTabsState();
}

class _CategoryTabsState extends State<CategoryTabs> {
  @override
  Widget build(BuildContext context) {
    if (widget.categories.isEmpty) {
      return const SizedBox.shrink();
    }

    // Filter categories berdasarkan konteks
    final List<models.Category> relevantCategories;

    if (widget.isHomePage) {
      // Homepage: hanya kategori utama dengan post count tinggi
      relevantCategories = widget.categories.where((cat) {
        final name = cat.name.toLowerCase();
        return !name.contains('uncategorized') &&
            cat.count > 5 && // Hanya kategori dengan minimal 5 post
            _isMainCategory(name); // Hanya kategori utama
      }).toList();
    } else {
      // Menu Kategori: semua kategori termasuk sub kategori
      relevantCategories = widget.categories.where((cat) {
        final name = cat.name.toLowerCase();
        return !name.contains('uncategorized') && cat.count > 0;
      }).toList();
    }

    // Urutkan berdasarkan count tertinggi (dari besar ke kecil)
    relevantCategories.sort((a, b) => b.count.compareTo(a.count));

    // Pilih layout berdasarkan konteks
    return LayoutBuilder(
      builder: (context, constraints) {
        if (widget.isHomePage) {
          // Homepage: gunakan scroll horizontal
          return _buildScrollLayout(relevantCategories);
        } else {
          // Menu Kategori: gunakan grid 2 per baris
          return _buildWrapLayout(relevantCategories);
        }
      },
    );
  }

  Widget _buildWrapLayout(List<models.Category> categories) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header yang tetap di atas - akan diubah dari categories_screen
        Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Text(
            widget.headerTitle ??
                'Pilih Kategori', // Header dinamis atau default
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.black87,
              fontSize: 16,
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Grid layout untuk kategori (2 per baris) - bisa scroll
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: _buildCategoryGrid(categories),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryGrid(List<models.Category> categories) {
    final rows = <Widget>[];

    for (int i = 0; i < categories.length; i += 2) {
      final leftCategory = categories[i];
      final rightCategory = i + 1 < categories.length
          ? categories[i + 1]
          : null;

      rows.add(
        Row(
          children: [
            Expanded(
              child: _buildWrapChip(
                label: leftCategory.name,
                count: leftCategory.count,
                icon: _getCategoryIcon(leftCategory.name),
                isSelected:
                    widget.selectedCategory == leftCategory.id.toString(),
                onTap: () =>
                    widget.onCategorySelected(leftCategory.id.toString()),
                isFullWidth: false, // Grid item tidak full width
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: rightCategory != null
                  ? _buildWrapChip(
                      label: rightCategory.name,
                      count: rightCategory.count,
                      icon: _getCategoryIcon(rightCategory.name),
                      isSelected:
                          widget.selectedCategory ==
                          rightCategory.id.toString(),
                      onTap: () => widget.onCategorySelected(
                        rightCategory.id.toString(),
                      ),
                      isFullWidth: false, // Grid item tidak full width
                    )
                  : const SizedBox(), // Empty space jika kategori ganjil
            ),
          ],
        ),
      );

      if (i + 2 < categories.length) {
        rows.add(const SizedBox(height: 8));
      }
    }

    return Column(children: rows);
  }

  // Fungsi untuk menentukan apakah kategori adalah kategori utama (untuk homepage)
  bool _isMainCategory(String categoryName) {
    final name = categoryName.toLowerCase();

    // Kategori utama yang akan ditampilkan di homepage
    return name.contains('breaking') ||
        name.contains('terkini') ||
        name.contains('utama') ||
        name.contains('nasional') ||
        name.contains('internasional') ||
        name.contains('politik') ||
        name.contains('ekonomi') ||
        name.contains('olahraga') ||
        name.contains('teknologi') ||
        name.contains('hiburan') ||
        name.contains('kesehatan') ||
        name.contains('regional') ||
        name.contains('daerah');
  }

  Widget _buildScrollLayout(List<models.Category> categories) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'Kategori Berita',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.black87,
              fontSize: 16,
            ),
          ),
        ),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: categories.length + 1,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              if (index == 0) {
                return _buildScrollChip(
                  label: 'Semua',
                  icon: Icons.dashboard,
                  isSelected: widget.selectedCategory == null,
                  onTap: () => widget.onCategorySelected(null),
                );
              }

              final category = categories[index - 1];
              return _buildScrollChip(
                label: category.name,
                count: category.count,
                icon: _getCategoryIcon(category.name),
                isSelected: widget.selectedCategory == category.id.toString(),
                onTap: () => widget.onCategorySelected(category.id.toString()),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildScrollChip({
    required String label,
    int? count,
    IconData? icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF2196F3)
              : Colors.grey[100], // Biru modern
          borderRadius: BorderRadius.circular(18),
          border: isSelected
              ? null
              : Border.all(color: Colors.grey[300]!, width: 0.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: isSelected ? Colors.white : Colors.grey[600],
              ),
              const SizedBox(width: 4),
            ],
            Text(
              count != null && count > 0 ? '$label ($count)' : label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey[700],
                fontSize: 12, // Diperkecil dari 13 ke 12
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWrapChip({
    required String label,
    int? count,
    IconData? icon,
    required bool isSelected,
    required VoidCallback onTap,
    bool isFullWidth = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: isFullWidth ? double.infinity : null,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF2196F3)
              : Colors.grey[100], // Biru modern
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.transparent : Colors.grey[300]!,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start, // Selalu rata kiri
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 18,
                color: isSelected ? Colors.white : Colors.grey[600],
              ),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                count != null && count > 0 ? '$label ($count)' : label,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black87,
                  fontSize: 12, // Diperkecil dari 14 ke 12
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.left, // Rata kiri
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String categoryName) {
    final name = categoryName.toLowerCase();

    // === KATEGORI UTAMA ===

    // Berita Utama/Breaking News
    if (name.contains('breaking') ||
        name.contains('urgent') ||
        name.contains('terkini') ||
        name.contains('utama') ||
        name.contains('headline')) {
      return Icons.campaign;
    }
    // Regional/Daerah
    else if (name.contains('regional') ||
        name.contains('daerah') ||
        name.contains('lokal') ||
        name.contains('kota') ||
        name.contains('kabupaten') ||
        name.contains('provinsi')) {
      return Icons.location_on;
    }
    // Nasional
    else if (name.contains('nasional') ||
        name.contains('nusantara') ||
        name.contains('indonesia') ||
        name.contains('pemerintahan pusat')) {
      return Icons.flag;
    }
    // Internasional/Dunia
    else if (name.contains('internasional') ||
        name.contains('dunia') ||
        name.contains('global') ||
        name.contains('luar negeri') ||
        name.contains('foreign') ||
        name.contains('world')) {
      return Icons.public;
    }
    // === POLITIK & PEMERINTAHAN ===
    else if (name.contains('politik') ||
        name.contains('pemerintah') ||
        name.contains('pemilu') ||
        name.contains('pilkada') ||
        name.contains('dpr') ||
        name.contains('dprd') ||
        name.contains('presiden') ||
        name.contains('menteri') ||
        name.contains('gubernur') ||
        name.contains('bupati') ||
        name.contains('walikota') ||
        name.contains('partai')) {
      return Icons.how_to_vote;
    }
    // === EKONOMI & BISNIS ===
    else if (name.contains('ekonomi') ||
        name.contains('bisnis') ||
        name.contains('finansial') ||
        name.contains('keuangan') ||
        name.contains('investasi') ||
        name.contains('saham') ||
        name.contains('rupiah') ||
        name.contains('bank') ||
        name.contains('perdagangan') ||
        name.contains('industri') ||
        name.contains('perusahaan') ||
        name.contains('startup') ||
        name.contains('umkm') ||
        name.contains('market') ||
        name.contains('ekonomi digital')) {
      return Icons.trending_up;
    }
    // === OLAHRAGA ===
    else if (name.contains('olahraga') ||
        name.contains('sport') ||
        name.contains('sepak bola') ||
        name.contains('bola') ||
        name.contains('sepak') ||
        name.contains('basket') ||
        name.contains('voli') ||
        name.contains('badminton') ||
        name.contains('tennis') ||
        name.contains('atletik') ||
        name.contains('renang') ||
        name.contains('tinju') ||
        name.contains('moto gp') ||
        name.contains('formula') ||
        name.contains('olimpiade')) {
      return Icons.sports_soccer;
    }
    // === TEKNOLOGI & DIGITAL ===
    else if (name.contains('teknologi') ||
        name.contains('tech') ||
        name.contains('digital') ||
        name.contains('internet') ||
        name.contains('komputer') ||
        name.contains('gadget') ||
        name.contains('smartphone') ||
        name.contains('aplikasi') ||
        name.contains('software') ||
        name.contains('artificial intelligence') ||
        name.contains('ai') ||
        name.contains('blockchain') ||
        name.contains('crypto') ||
        name.contains('e-commerce') ||
        name.contains('fintech')) {
      return Icons.computer;
    }
    // === PENDIDIKAN ===
    else if (name.contains('pendidikan') ||
        name.contains('edukasi') ||
        name.contains('sekolah') ||
        name.contains('universitas') ||
        name.contains('kampus') ||
        name.contains('mahasiswa') ||
        name.contains('siswa') ||
        name.contains('guru') ||
        name.contains('dosen') ||
        name.contains('ujian') ||
        name.contains('kurikulum') ||
        name.contains('beasiswa')) {
      return Icons.school;
    }
    // === KESEHATAN ===
    else if (name.contains('kesehatan') ||
        name.contains('medis') ||
        name.contains('covid') ||
        name.contains('virus') ||
        name.contains('vaksin') ||
        name.contains('rumah sakit') ||
        name.contains('dokter') ||
        name.contains('obat') ||
        name.contains('pandemi') ||
        name.contains('penyakit') ||
        name.contains('mental health') ||
        name.contains('gizi')) {
      return Icons.health_and_safety;
    }
    // === HIBURAN & SELEBRITI ===
    else if (name.contains('hiburan') ||
        name.contains('entertainment') ||
        name.contains('selebritis') ||
        name.contains('artis') ||
        name.contains('musik') ||
        name.contains('film') ||
        name.contains('sinetron') ||
        name.contains('drama') ||
        name.contains('konser') ||
        name.contains('hollywood') ||
        name.contains('k-pop') ||
        name.contains('streaming')) {
      return Icons.movie;
    }
    // === HUKUM & KRIMINAL ===
    else if (name.contains('hukum') ||
        name.contains('kriminal') ||
        name.contains('polisi') ||
        name.contains('pengadilan') ||
        name.contains('jaksa') ||
        name.contains('kejaksaan') ||
        name.contains('ma') ||
        name.contains('mk') ||
        name.contains('korupsi') ||
        name.contains('pencurian') ||
        name.contains('pembunuhan') ||
        name.contains('narkoba')) {
      return Icons.gavel;
    }
    // === SOSIAL & BUDAYA ===
    else if (name.contains('sosial') ||
        name.contains('budaya') ||
        name.contains('masyarakat') ||
        name.contains('tradisi') ||
        name.contains('adat') ||
        name.contains('seni') ||
        name.contains('tari') ||
        name.contains('wayang') ||
        name.contains('batik') ||
        name.contains('festival') ||
        name.contains('upacara') ||
        name.contains('kebudayaan')) {
      return Icons.people;
    }
    // === LINGKUNGAN & ALAM ===
    else if (name.contains('lingkungan') ||
        name.contains('alam') ||
        name.contains('climate') ||
        name.contains('bencana') ||
        name.contains('gempa') ||
        name.contains('tsunami') ||
        name.contains('banjir') ||
        name.contains('kebakaran') ||
        name.contains('gunung berapi') ||
        name.contains('cuaca') ||
        name.contains('iklim') ||
        name.contains('polusi') ||
        name.contains('sampah') ||
        name.contains('hutan') ||
        name.contains('wildlife')) {
      return Icons.eco;
    }
    // === TRANSPORTASI & OTOMOTIF ===
    else if (name.contains('transportasi') ||
        name.contains('traffic') ||
        name.contains('jalan') ||
        name.contains('kereta') ||
        name.contains('otomotif') ||
        name.contains('mobil') ||
        name.contains('motor') ||
        name.contains('automotive') ||
        name.contains('pesawat') ||
        name.contains('kapal') ||
        name.contains('bus') ||
        name.contains('grab') ||
        name.contains('gojek') ||
        name.contains('ojol') ||
        name.contains('macet')) {
      return Icons.directions_car;
    }
    // === AGAMA & SPIRITUAL ===
    else if (name.contains('agama') ||
        name.contains('religi') ||
        name.contains('islam') ||
        name.contains('kristen') ||
        name.contains('hindu') ||
        name.contains('budha') ||
        name.contains('katholik') ||
        name.contains('rohani') ||
        name.contains('spiritual') ||
        name.contains('masjid') ||
        name.contains('gereja') ||
        name.contains('pura') ||
        name.contains('vihara') ||
        name.contains('haji') ||
        name.contains('umroh')) {
      return Icons.temple_buddhist;
    }
    // === LIFESTYLE & GAYA HIDUP ===
    else if (name.contains('lifestyle') ||
        name.contains('gaya hidup') ||
        name.contains('fashion') ||
        name.contains('kuliner') ||
        name.contains('makanan') ||
        name.contains('minuman') ||
        name.contains('resep') ||
        name.contains('restoran') ||
        name.contains('cafe') ||
        name.contains('wisata') ||
        name.contains('travel') ||
        name.contains('hotel') ||
        name.contains('liburan') ||
        name.contains('beauty') ||
        name.contains('skincare')) {
      return Icons.style;
    }
    // === OPINI & EDITORIAL ===
    else if (name.contains('opini') ||
        name.contains('editorial') ||
        name.contains('kolom') ||
        name.contains('analisis') ||
        name.contains('komentar') ||
        name.contains('pendapat') ||
        name.contains('tajuk') ||
        name.contains('perspektif') ||
        name.contains('review')) {
      return Icons.edit;
    }
    // === PROPERTY & REAL ESTATE ===
    else if (name.contains('properti') ||
        name.contains('property') ||
        name.contains('real estate') ||
        name.contains('rumah') ||
        name.contains('apartemen') ||
        name.contains('tanah') ||
        name.contains('ruko') ||
        name.contains('gedung') ||
        name.contains('perumahan')) {
      return Icons.home;
    }
    // === MILITER & PERTAHANAN ===
    else if (name.contains('militer') ||
        name.contains('tni') ||
        name.contains('pertahanan') ||
        name.contains('tentara') ||
        name.contains('angkatan') ||
        name.contains('polri') ||
        name.contains('keamanan') ||
        name.contains('intel') ||
        name.contains('senjata')) {
      return Icons.security;
    }
    // === SCIENCE & RESEARCH ===
    else if (name.contains('sains') ||
        name.contains('science') ||
        name.contains('penelitian') ||
        name.contains('riset') ||
        name.contains('ilmiah') ||
        name.contains('eksperimen') ||
        name.contains('discovery') ||
        name.contains('innovation') ||
        name.contains('patent')) {
      return Icons.science;
    }
    // === SUB KATEGORI TAMBAHAN ===
    // Pertanian & Perikanan
    else if (name.contains('pertanian') ||
        name.contains('petani') ||
        name.contains('perikanan') ||
        name.contains('nelayan') ||
        name.contains('sawah') ||
        name.contains('panen') ||
        name.contains('tanaman') ||
        name.contains('pupuk')) {
      return Icons.agriculture;
    }
    // Pariwisata & Travel
    else if (name.contains('pariwisata') ||
        name.contains('wisata') ||
        name.contains('travel') ||
        name.contains('liburan') ||
        name.contains('destinasi') ||
        name.contains('hotel') ||
        name.contains('resort') ||
        name.contains('guide')) {
      return Icons.flight_takeoff;
    }
    // Kepolisian & Hukum
    else if (name.contains('kepolisian') ||
        name.contains('polda') ||
        name.contains('polres') ||
        name.contains('polsek') ||
        name.contains('kapolri') ||
        name.contains('kompolnas')) {
      return Icons.local_police;
    }
    // Perdagangan & UMKM
    else if (name.contains('perdagangan') ||
        name.contains('dagang') ||
        name.contains('pasar') ||
        name.contains('ekspor') ||
        name.contains('impor') ||
        name.contains('koperasi')) {
      return Icons.store;
    }
    // Infrastruktur & Pembangunan
    else if (name.contains('infrastruktur') ||
        name.contains('pembangunan') ||
        name.contains('konstruksi') ||
        name.contains('jembatan') ||
        name.contains('jalan tol') ||
        name.contains('bandara') ||
        name.contains('pelabuhan')) {
      return Icons.construction;
    }
    // Energi & Tambang
    else if (name.contains('energi') ||
        name.contains('listrik') ||
        name.contains('pln') ||
        name.contains('tambang') ||
        name.contains('migas') ||
        name.contains('pertamina') ||
        name.contains('gas') ||
        name.contains('solar')) {
      return Icons.bolt;
    }
    // Komunikasi & Telekomunikasi
    else if (name.contains('komunikasi') ||
        name.contains('telekomunikasi') ||
        name.contains('telkom') ||
        name.contains('provider') ||
        name.contains('sinyal') ||
        name.contains('broadcast')) {
      return Icons.cell_tower;
    }
    // Perbankan & Keuangan
    else if (name.contains('perbankan') ||
        name.contains('kredit') ||
        name.contains('pinjaman') ||
        name.contains('bunga') ||
        name.contains('tabungan') ||
        name.contains('deposito') ||
        name.contains('bi') ||
        name.contains('ojk')) {
      return Icons.account_balance;
    }
    // Asuransi & Jaminan
    else if (name.contains('asuransi') ||
        name.contains('bpjs') ||
        name.contains('jamsostek') ||
        name.contains('jaminan') ||
        name.contains('klaim') ||
        name.contains('premi')) {
      return Icons.shield;
    }
    // Pajak & Bea Cukai
    else if (name.contains('pajak') ||
        name.contains('bea cukai') ||
        name.contains('ditjen') ||
        name.contains('tarif') ||
        name.contains('spt') ||
        name.contains('npwp')) {
      return Icons.receipt_long;
    }
    // Ketenagakerjaan & Buruh
    else if (name.contains('tenaga kerja') ||
        name.contains('buruh') ||
        name.contains('pekerja') ||
        name.contains('upah') ||
        name.contains('serikat') ||
        name.contains('phk') ||
        name.contains('outsourcing')) {
      return Icons.work;
    }
    // Kependudukan & Data
    else if (name.contains('kependudukan') ||
        name.contains('sensus') ||
        name.contains('penduduk') ||
        name.contains('ktp') ||
        name.contains('kk') ||
        name.contains('dukcapil') ||
        name.contains('nik')) {
      return Icons.badge;
    }
    // Keluarga & Anak
    else if (name.contains('keluarga') ||
        name.contains('anak') ||
        name.contains('remaja') ||
        name.contains('orangtua') ||
        name.contains('parenting') ||
        name.contains('balita') ||
        name.contains('paud')) {
      return Icons.family_restroom;
    }
    // Kesetaraan Gender & Perempuan
    else if (name.contains('perempuan') ||
        name.contains('gender') ||
        name.contains('kesetaraan') ||
        name.contains('feminisme') ||
        name.contains('ibu') ||
        name.contains('wanita')) {
      return Icons.woman;
    }
    // Pemuda & Mahasiswa
    else if (name.contains('pemuda') ||
        name.contains('youth') ||
        name.contains('organisasi') ||
        name.contains('komunitas') ||
        name.contains('volunteer') ||
        name.contains('aktivis')) {
      return Icons.groups;
    }
    // Veteran & Pahlawan
    else if (name.contains('veteran') ||
        name.contains('pahlawan') ||
        name.contains('kemerdekaan') ||
        name.contains('pejuang') ||
        name.contains('tugu') ||
        name.contains('monumen')) {
      return Icons.military_tech;
    }
    // Penyandang Disabilitas
    else if (name.contains('disabilitas') ||
        name.contains('difabel') ||
        name.contains('inklusi') ||
        name.contains('aksesibilitas') ||
        name.contains('tunanetra') ||
        name.contains('tunarungu')) {
      return Icons.accessible;
    }
    // Cuaca & Iklim
    else if (name.contains('cuaca') ||
        name.contains('bmkg') ||
        name.contains('hujan') ||
        name.contains('badai') ||
        name.contains('angin') ||
        name.contains('suhu') ||
        name.contains('musim')) {
      return Icons.wb_sunny;
    }
    // Kuliner & Gastronomi
    else if (name.contains('kuliner') ||
        name.contains('gastronomi') ||
        name.contains('chef') ||
        name.contains('masakan') ||
        name.contains('recipe') ||
        name.contains('food truck') ||
        name.contains('street food')) {
      return Icons.restaurant;
    }
    // Fashion & Desain
    else if (name.contains('fashion') ||
        name.contains('desain') ||
        name.contains('mode') ||
        name.contains('butik') ||
        name.contains('designer') ||
        name.contains('textile') ||
        name.contains('garment')) {
      return Icons.checkroom;
    }
    // Fotografi & Videografi
    else if (name.contains('fotografi') ||
        name.contains('videografi') ||
        name.contains('photographer') ||
        name.contains('kamera') ||
        name.contains('video') ||
        name.contains('dokumenter')) {
      return Icons.camera_alt;
    }
    // Literasi & Buku
    else if (name.contains('literasi') ||
        name.contains('buku') ||
        name.contains('perpustakaan') ||
        name.contains('penulis') ||
        name.contains('penerbit') ||
        name.contains('novel') ||
        name.contains('komik')) {
      return Icons.menu_book;
    }
    // Gaming & Esports
    else if (name.contains('gaming') ||
        name.contains('esports') ||
        name.contains('game') ||
        name.contains('gamer') ||
        name.contains('tournament') ||
        name.contains('mobile legend') ||
        name.contains('pubg')) {
      return Icons.games;
    }
    // === DEFAULT ===
    else {
      return Icons.article;
    }
  }
}
