import 'package:flutter/material.dart';
import '../../controllers/katalog_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/controllers/app_controllers.dart';
import '../../core/routes/app_routes.dart';
import '../widgets/add_options_dialog.dart';
import '../widgets/admin_bottom_bar.dart';
import '../widgets/mitra_mobil_card.dart';
import '../widgets/rentra_scaffold.dart';
import 'profile_view.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  late final KatalogController _katalog;
  String _filter = 'Semua';

  List<String> get _filters => [
    'Semua',
    for (final k in _katalog.categories)
      if (k['nama'] != null) k['nama']!.toString(),
  ];

  List<Map<String, dynamic>> get _tampil {
    if (_filter == 'Semua') return _katalog.katalog;
    return _katalog.katalog
        .where((row) => MitraMobilData.fromKatalog(row).kategori == _filter)
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _katalog = AppControllers.of(context).katalog;
    WidgetsBinding.instance.addPostFrameCallback((_) => _muat());
  }

  Future<void> _muat() async {
    await _katalog.loadCategories();
    final ok = await _katalog.loadKatalog();
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_katalog.errorMessage ?? 'Gagal memuat katalog'),
        ),
      );
    }
  }

  void _openProfile() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const ProfileView()));
  }

  Future<void> _confirmDelete(Map<String, dynamic> row) async {
    final nama = row['nama_mobil']?.toString() ?? 'mobil ini';
    final id = (row['id_mobil'] as num?)?.toInt() ?? 0;
    final confirmed = await showDialog<bool>(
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

    if (confirmed != true || !mounted) return;

    final ok = await _katalog.deleteKatalog(id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Mobil dihapus'
              : _katalog.errorMessage ?? 'Gagal menghapus mobil',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final sidePadding = width * 0.06;

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: AdminBottomBar(
        currentIndex: 0,
        onAddTap: () => showAddOptionsDialog(context),
      ),
      body: RentraBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(sidePadding, 16, sidePadding, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Image.asset(
                      'assets/images/logo.png',
                      width: width * 0.3,
                      fit: BoxFit.contain,
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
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
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: _openProfile,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0x26FFFFFF),
                              border: Border.all(
                                color: const Color(0x80FFFFFF),
                              ),
                            ),
                            child: const Icon(
                              Icons.person_outline,
                              size: 16,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(sidePadding, 18, sidePadding, 8),
                child: const Text(
                  'DASHBOARD ADMIN',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(sidePadding, 0, sidePadding, 8),
                child: SingleChildScrollView(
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
              ),
              Expanded(
                child: ListenableBuilder(
                  listenable: _katalog,
                  builder: (context, _) => _tampil.isEmpty
                      ? Center(
                          child: Text(
                            _filter == 'Semua'
                                ? 'Belum ada mobil di katalog'
                                : 'Belum ada mobil untuk kategori ini',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: EdgeInsets.fromLTRB(
                            sidePadding,
                            8,
                            sidePadding,
                            16,
                          ),
                          itemCount: _tampil.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final row = _tampil[index];
                            final id = (row['id_mobil'] as num?)?.toInt() ?? 0;
                            return MitraMobilCard(
                              data: MitraMobilData.fromKatalog(row),
                              actions: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  SmallButton(
                                    label: 'Edit',
                                    icon: Icons.edit,
                                    onTap: () =>
                                        Navigator.of(context).pushNamed(
                                      AppRoutes.adminEditCar,
                                      arguments: id,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  SmallButton(
                                    label: 'Hapus',
                                    icon: Icons.delete_outline,
                                    color: const Color(0xFFEF4444),
                                    onTap: () => _confirmDelete(row),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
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
