import 'package:flutter/material.dart';
import '../../controllers/katalog_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/controllers/app_controllers.dart';
import '../widgets/jenis_mobil_card.dart';
import '../widgets/user_page.dart';
import 'jenis_mobil_detail_view.dart';

class DashboardUserView extends StatefulWidget {
  const DashboardUserView({super.key});

  @override
  State<DashboardUserView> createState() => _DashboardUserViewState();
}

class _DashboardUserViewState extends State<DashboardUserView> {
  late final KatalogController _katalog;
  String _filter = 'Semua';
  bool _siap = false;

  List<String> get _filters => [
    'Semua',
    for (final k in _katalog.categories)
      if (k['nama'] != null) k['nama']!.toString(),
  ];

  String _namaKategori(Map<String, dynamic> row) {
    final data = row['category'];
    if (data is Map) return data['nama']?.toString() ?? '';
    return '';
  }

  List<Map<String, dynamic>> get _tampil {
    if (_filter == 'Semua') return _katalog.jenisMobil;
    return _katalog.jenisMobil
        .where((row) => _namaKategori(row) == _filter)
        .toList();
  }

  List<Map<String, dynamic>> _mobilJenis(int idJenis) =>
      _katalog.katalog.where((row) {
        final value = row['id_jenis'];
        final id = value is num ? value.toInt() : int.tryParse('$value');
        return id == idJenis;
      }).toList();

  @override
  void initState() {
    super.initState();
    _katalog = AppControllers.of(context).katalog;
    WidgetsBinding.instance.addPostFrameCallback((_) => _muat());
  }

  Future<void> _muat() async {
    await _katalog.loadCategories();
    final okJenis = await _katalog.loadJenisMobil();
    final errJenis = _katalog.errorMessage;
    final okKatalog = await _katalog.loadKatalog();
    final errKatalog = _katalog.errorMessage;
    if (!mounted) return;
    if (!okJenis) {
      _pesan(errJenis ?? 'Gagal memuat jenis mobil');
    } else if (!okKatalog) {
      _pesan(errKatalog ?? 'Gagal memuat katalog');
    }
    setState(() => _siap = true);
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  void _bukaJenis(Map<String, dynamic> row) {
    final id = (row['id_jenis'] as num?)?.toInt() ?? 0;
    final nama = row['nama_jenis']?.toString() ?? '-';
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => JenisMobilDetailView(idJenis: id, namaJenis: nama),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return UserPage(
      title: 'PILIH JENIS MOBIL',
      navIndex: 0,
      centerTitle: false,
      child: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final f in _filters)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: _FilterChip(
                      label: f,
                      selected: _filter == f,
                      onTap: () => setState(() => _filter = f),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListenableBuilder(
              listenable: _katalog,
              builder: (context, _) {
                if (!_siap) {
                  return const Center(child: CircularProgressIndicator());
                }
                final data = _tampil;
                if (data.isEmpty) {
                  return Center(
                    child: Text(
                      _filter == 'Semua'
                          ? 'Belum ada jenis mobil'
                          : 'Belum ada jenis mobil untuk kategori ini',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: _muat,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: data.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final row = data[index];
                      final id = (row['id_jenis'] as num?)?.toInt() ?? 0;
                      final kategori = _namaKategori(row);
                      return JenisMobilCard(
                        nama: row['nama_jenis']?.toString() ?? '-',
                        kategori: kategori.isEmpty ? '-' : kategori,
                        mobil: _mobilJenis(id),
                        onTap: () => _bukaJenis(row),
                      );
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
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 78,
        padding: const EdgeInsets.symmetric(vertical: 5),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.button : const Color(0x26FFFFFF),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.button : const Color(0x40FFFFFF),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? const Color(0xFF111827) : AppColors.textPrimary,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
