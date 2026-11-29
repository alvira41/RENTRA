import 'package:flutter/material.dart';
import '../../controllers/katalog_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/controllers/app_controllers.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/formatter.dart';
import '../widgets/add_options_dialog.dart';
import '../widgets/admin_bottom_bar.dart';
import '../widgets/rentra_scaffold.dart';
import 'profile_view.dart';

class _CarItem {
  const _CarItem({
    required this.id,
    required this.name,
    required this.kategori,
    required this.stok,
    required this.price,
    required this.image,
  });

  final int id;
  final String name;
  final String kategori;
  final int stok;
  final String price;
  final String image;

  bool get available => stok > 0;
}

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  late final KatalogController _katalog;
  String _filter = 'Semua';

  List<_CarItem> get _cars => _katalog.katalog.map(_dariBaris).toList();

  List<String> get _filters => [
    'Semua',
    for (final k in _katalog.categories)
      if (k['nama'] != null) k['nama']!.toString(),
  ];

  List<_CarItem> get _tampil => _filter == 'Semua'
      ? _cars
      : _cars.where((c) => c.kategori == _filter).toList();

  _CarItem _dariBaris(Map<String, dynamic> row) {
    final kategori = row['category'] as Map?;
    return _CarItem(
      id: (row['id_mobil'] as num?)?.toInt() ?? 0,
      name: row['nama_mobil']?.toString() ?? '-',
      kategori: kategori?['nama']?.toString() ?? '-',
      stok: (row['total_stock'] as num?)?.toInt() ?? 0,
      price: Formatter.rupiah(row['price'] as num?),
      image: row['image']?.toString() ?? '',
    );
  }

  @override
  void initState() {
    super.initState();
    _katalog = AppControllers.of(context).katalog;
    _muat();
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

  Future<void> _confirmDelete(_CarItem item) async {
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
          'Data ${item.name} akan dihapus dari katalog.',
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

    final ok = await _katalog.deleteKatalog(item.id);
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
                            final item = _tampil[index];
                            return _CarCard(
                              item: item,
                              onEdit: () => Navigator.of(context).pushNamed(
                                AppRoutes.adminEditCar,
                                arguments: item.id,
                              ),
                              onDelete: () => _confirmDelete(item),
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

class _CarCard extends StatelessWidget {
  const _CarCard({
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  final _CarItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final imageWidth = MediaQuery.of(context).size.width * 0.26;

    return GlassCard(
      padding: const EdgeInsets.all(10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: imageWidth,
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: AspectRatio(
                    aspectRatio: 1.5,
                    child: item.image.isEmpty
                        ? Image.asset(
                            'assets/images/car1.png',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(color: const Color(0xFF1F2937)),
                          )
                        : Image.network(
                            item.image,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(color: const Color(0xFF1F2937)),
                          ),
                  ),
                ),
                const SizedBox(height: 6),
                _StatusChip(available: item.available),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _MiniIconButton(icon: Icons.edit_outlined, onTap: onEdit),
                    const SizedBox(width: 8),
                    _MiniIconButton(
                      icon: Icons.delete_outline,
                      onTap: onDelete,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                _DetailLine(label: 'Kategori', value: item.kategori),
                _DetailLine(label: 'Stok', value: '${item.stok}'),
                const SizedBox(height: 4),
                const Text(
                  'Harga tidak termasuk BBM',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 8),
                ),
                const SizedBox(height: 2),
                Text(
                  item.price,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$label : $value',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 9,
        height: 1.4,
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.available});

  final bool available;

  @override
  Widget build(BuildContext context) {
    final color = available ? const Color(0xFF4ADE80) : const Color(0xFF60A5FA);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withAlpha(40),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color),
      ),
      child: Text(
        available ? 'Tersedia' : 'Disewa',
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _MiniIconButton extends StatelessWidget {
  const _MiniIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0x80FFFFFF)),
        ),
        child: Icon(icon, size: 13, color: AppColors.textPrimary),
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
