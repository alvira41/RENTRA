import 'package:flutter/material.dart';
import '../../controllers/katalog_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/controllers/app_controllers.dart';
import '../widgets/add_options_dialog.dart';
import '../widgets/admin_bottom_bar.dart';
import '../widgets/jenis_mobil_card.dart';
import '../widgets/mitra_mobil_card.dart';
import '../widgets/rentra_scaffold.dart';

class JenisMobilView extends StatefulWidget {
  const JenisMobilView({super.key});

  @override
  State<JenisMobilView> createState() => _JenisMobilViewState();
}

class _JenisMobilViewState extends State<JenisMobilView> {
  late final KatalogController _katalog;

  @override
  void initState() {
    super.initState();
    _katalog = AppControllers.of(context).katalog;
    WidgetsBinding.instance.addPostFrameCallback((_) => _muat());
  }

  Future<void> _muat() async {
    final okKategori = await _katalog.loadCategories();
    final errKategori = _katalog.errorMessage;
    final okJenis = await _katalog.loadJenisMobil();
    final errJenis = _katalog.errorMessage;
    await _katalog.loadKatalog();
    if (!mounted) return;
    if (!okKategori) {
      _pesan(errKategori ?? 'Gagal memuat kategori');
    } else if (!okJenis) {
      _pesan(errJenis ?? 'Gagal memuat jenis mobil');
    }
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  List<Map<String, dynamic>> _mobilJenis(int idJenis) =>
      _katalog.katalog.where((row) {
        final value = row['id_jenis'];
        final id = value is num ? value.toInt() : int.tryParse('$value');
        return id == idJenis;
      }).toList();

  String _namaKategori(Map<String, dynamic> row) {
    final data = row['category'];
    if (data is Map) return data['nama']?.toString() ?? '-';
    return '-';
  }

  int? _idKategoriOf(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  Future<({String nama, int idCategory})?> _tanyaForm({
    String? namaAwal,
    int? kategoriAwal,
  }) {
    final controller = TextEditingController(text: namaAwal ?? '');
    final kategoriRows = _katalog.categories
        .where((k) => _idKategoriOf(k['id_category']) != null)
        .toList();
    var selected = kategoriAwal;

    return showDialog<({String nama, int idCategory})>(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF0F1621),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: Color(0x26FFFFFF)),
              ),
              title: Text(
                namaAwal == null ? 'Tambah Jenis Mobil' : 'Edit Jenis Mobil',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: controller,
                    autofocus: true,
                    textCapitalization: TextCapitalization.words,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Contoh: Toyota',
                      hintStyle: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (kategoriRows.isEmpty)
                    const Text(
                      'Tabel category kosong',
                      style: TextStyle(color: Color(0xFFEF4444), fontSize: 11),
                    )
                  else
                    DropdownButtonFormField<int>(
                      initialValue: selected,
                      dropdownColor: const Color(0xFF111B2E),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Kategori',
                        labelStyle: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                      hint: const Text(
                        'Pilih kategori',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      items: [
                        for (final k in kategoriRows)
                          DropdownMenuItem<int>(
                            value: _idKategoriOf(k['id_category']),
                            child: Text(k['nama']?.toString() ?? '-'),
                          ),
                      ],
                      onChanged: (v) => setDialogState(() => selected = v),
                    ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text(
                    'Batal',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    final nama = controller.text.trim();
                    if (nama.isEmpty || selected == null) return;
                    Navigator.of(
                      dialogContext,
                    ).pop((nama: nama, idCategory: selected!));
                  },
                  child: const Text(
                    'Simpan',
                    style: TextStyle(color: Color(0xFF60A5FA)),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _tambah() async {
    final hasil = await _tanyaForm();
    if (hasil == null) return;
    final ok = await _katalog.addJenisMobil(
      hasil.nama,
      idCategory: hasil.idCategory,
    );
    if (!mounted) return;
    _pesan(
      ok
          ? 'Jenis mobil ditambahkan'
          : _katalog.errorMessage ?? 'Gagal menambah jenis mobil',
    );
  }

  Future<void> _edit(Map<String, dynamic> row) async {
    final id = (row['id_jenis'] as num?)?.toInt() ?? 0;
    final nama = row['nama_jenis']?.toString() ?? '';
    final kategori = _idKategoriOf(row['id_category']);
    final hasil = await _tanyaForm(namaAwal: nama, kategoriAwal: kategori);
    if (hasil == null) return;
    if (hasil.nama == nama && hasil.idCategory == kategori) return;
    final ok = await _katalog.updateJenisMobil(
      id,
      hasil.nama,
      idCategory: hasil.idCategory,
    );
    if (!mounted) return;
    _pesan(
      ok
          ? 'Jenis mobil diperbarui'
          : _katalog.errorMessage ?? 'Gagal memperbarui jenis mobil',
    );
  }

  Future<void> _hapus(Map<String, dynamic> row) async {
    final id = (row['id_jenis'] as num?)?.toInt() ?? 0;
    final nama = row['nama_jenis']?.toString() ?? 'jenis ini';
    final konfirmasi = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF0F1621),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0x26FFFFFF)),
        ),
        title: const Text(
          'Hapus jenis mobil?',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          '$nama akan dihapus. Mobil dengan jenis ini tidak ikut terhapus.',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(
              'Batal',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: Color(0xFFEF4444)),
            ),
          ),
        ],
      ),
    );
    if (konfirmasi != true || !mounted) return;
    final ok = await _katalog.deleteJenisMobil(id);
    if (!mounted) return;
    _pesan(
      ok
          ? 'Jenis mobil dihapus'
          : _katalog.errorMessage ?? 'Gagal menghapus jenis mobil',
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final sidePadding = width * 0.06;

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: AdminBottomBar(
        currentIndex: -1,
        onAddTap: () => showAddOptionsDialog(context),
      ),
      body: RentraBackground(
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(sidePadding, 16, sidePadding, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Image.asset(
                      'assets/images/logo.png',
                      width: width * 0.3,
                      fit: BoxFit.contain,
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1D3157),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFF4F6FB8)),
                      ),
                      child: const Text(
                        'Admin',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.maybePop(context),
                      child: const Padding(
                        padding: EdgeInsets.only(right: 10),
                        child: Icon(
                          Icons.arrow_back_ios_new,
                          color: AppColors.textPrimary,
                          size: 16,
                        ),
                      ),
                    ),
                    const Text(
                      'KELOLA JENIS MOBIL',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListenableBuilder(
                    listenable: _katalog,
                    builder: (context, _) {
                      final data = _katalog.jenisMobil;
                      if (data.isEmpty) {
                        return Center(
                          child: Text(
                            _katalog.isLoading
                                ? 'Memuat jenis mobil...'
                                : 'Belum ada jenis mobil',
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
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final row = data[index];
                            final id = (row['id_jenis'] as num?)?.toInt() ?? 0;
                            return JenisMobilCard(
                              nama: row['nama_jenis']?.toString() ?? '-',
                              kategori: _namaKategori(row),
                              mobil: _mobilJenis(id),
                              actions: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  SmallButton(
                                    label: 'Edit',
                                    icon: Icons.edit,
                                    onTap: () => _edit(row),
                                  ),
                                  const SizedBox(width: 6),
                                  SmallButton(
                                    label: 'Hapus',
                                    icon: Icons.delete_outline,
                                    color: const Color(0xFFEF4444),
                                    onTap: () => _hapus(row),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: SmallButton(
                    label: 'Tambah Jenis Mobil',
                    icon: Icons.add,
                    onTap: _tambah,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
