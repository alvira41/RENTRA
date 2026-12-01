import 'package:flutter/material.dart';
import '../../controllers/katalog_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/controllers/app_controllers.dart';
import '../../core/routes/app_routes.dart';
import '../widgets/add_options_dialog.dart';
import '../widgets/admin_bottom_bar.dart';
import '../widgets/mitra_mobil_card.dart';
import '../widgets/rentra_scaffold.dart';

class JenisMobilCarsView extends StatefulWidget {
  const JenisMobilCarsView({
    super.key,
    required this.idJenis,
    required this.namaJenis,
  });

  final int idJenis;
  final String namaJenis;

  @override
  State<JenisMobilCarsView> createState() => _JenisMobilCarsViewState();
}

class _JenisMobilCarsViewState extends State<JenisMobilCarsView> {
  late final KatalogController _katalog;
  bool _siap = false;

  @override
  void initState() {
    super.initState();
    _katalog = AppControllers.of(context).katalog;
    WidgetsBinding.instance.addPostFrameCallback((_) => _muat());
  }

  Future<void> _muat() async {
    final ok = await _katalog.loadKatalog();
    if (!mounted) return;
    if (!ok) {
      _pesan(_katalog.errorMessage ?? 'Gagal memuat katalog');
    }
    setState(() => _siap = true);
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  List<Map<String, dynamic>> get _mobil => _katalog.katalog.where((row) {
        final value = row['id_jenis'];
        final id = value is num ? value.toInt() : int.tryParse('$value');
        return id == widget.idJenis;
      }).toList();

  Future<void> _tambah() async {
    await Navigator.of(context).pushNamed(AppRoutes.adminAddCar);
    if (mounted) _muat();
  }

  Future<void> _edit(Map<String, dynamic> row) async {
    final id = (row['id_mobil'] as num?)?.toInt() ?? 0;
    await Navigator.of(context)
        .pushNamed(AppRoutes.adminEditCar, arguments: id);
    if (mounted) _muat();
  }

  Future<void> _hapus(Map<String, dynamic> row) async {
    final nama = row['nama_mobil']?.toString() ?? 'mobil ini';
    final id = (row['id_mobil'] as num?)?.toInt() ?? 0;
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
          'Hapus mobil?',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Data $nama akan dihapus dari katalog.',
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
    final ok = await _katalog.deleteKatalog(id);
    if (!mounted) return;
    _pesan(ok
        ? 'Mobil dihapus'
        : _katalog.errorMessage ?? 'Gagal menghapus mobil');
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
                    Expanded(
                      child: Text(
                        'MOBIL ${widget.namaJenis.toUpperCase()}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    SmallButton(
                      label: 'Tambah',
                      icon: Icons.add,
                      onTap: _tambah,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListenableBuilder(
                    listenable: _katalog,
                    builder: (context, _) {
                      if (!_siap) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final data = _mobil;
                      if (data.isEmpty) {
                        return const Center(
                          child: Text(
                            'Belum ada mobil untuk jenis ini',
                            style: TextStyle(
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
                            return MitraMobilCard(
                              data: MitraMobilData.fromKatalog(row),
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
