import 'package:flutter/material.dart';
import '../../controllers/order_controller.dart';
import '../../controllers/supply_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/controllers/app_controllers.dart';
import '../mitra/detail_order_supply_mitra_view.dart';
import '../widgets/add_options_dialog.dart';
import '../widgets/admin_bottom_bar.dart';
import '../widgets/rentra_scaffold.dart';

const _bulan = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

class SupplyStatusView extends StatefulWidget {
  const SupplyStatusView({super.key});

  @override
  State<SupplyStatusView> createState() => _SupplyStatusViewState();
}

class _SupplyStatusViewState extends State<SupplyStatusView> {
  late final SupplyController _supply;
  late final OrderController _order;
  bool _siap = false;

  @override
  void initState() {
    super.initState();
    final controllers = AppControllers.of(context);
    _supply = controllers.supply;
    _order = controllers.order;
    WidgetsBinding.instance.addPostFrameCallback((_) => _muat());
  }

  Future<void> _muat() async {
    final hasil = await Future.wait<dynamic>([
      _supply.loadMitraList(),
      _supply.loadSupplies(idMitra: null),
      _order.loadAllOrders(),
    ]);
    if (!mounted) return;
    if (hasil.any((e) => e == false)) {
      _pesan(_supply.errorMessage ?? 'Data supply gagal dimuat');
    }
    setState(() => _siap = true);
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  Map<String, dynamic>? _mitraDari(Map<String, dynamic> s) {
    final id = s['id_mitra']?.toString();
    for (final m in _supply.mitraList) {
      if (m['id_mitra']?.toString() == id) return m;
    }
    final bersarang = s['mitra'];
    if (bersarang is Map) return Map<String, dynamic>.from(bersarang);
    return null;
  }

  String _tanggal(dynamic nilai) {
    if (nilai == null) return '-';
    final d = DateTime.tryParse(nilai.toString());
    if (d == null) {
      final teks = nilai.toString().trim();
      return teks.isEmpty ? '-' : teks;
    }
    return '${d.day.toString().padLeft(2, '0')} ${_bulan[d.month - 1]} ${d.year}';
  }

  String _labelStatus(dynamic mentah) {
    switch (mentah?.toString()) {
      case 'pending':
        return 'Menunggu';
      case 'approved':
        return 'Diterima';
      case 'rejected':
        return 'Ditolak';
      case 'returned':
        return 'Selesai';
      default:
        return mentah?.toString() ?? '-';
    }
  }

  Color _warnaStatus(String label) {
    switch (label) {
      case 'Selesai':
        return const Color(0xFF60A5FA);
      case 'Ditolak':
        return const Color(0xFFEF4444);
      case 'Diterima':
        return const Color(0xFF4ADE80);
      case 'Menunggu':
        return const Color(0xFFFB923C);
      default:
        return const Color(0xFF9CA3AF);
    }
  }

  int get _jumlahAktif => _supply.supplies.where((s) {
        final label = _labelStatus(s['status']);
        return label == 'Diterima' || label == 'Menunggu';
      }).length;

  void _bukaDetail(Map<String, dynamic> row) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DetailOrderSupplyMitraView(
          idOrder: (row['id_order'] as num?)?.toInt(),
          supply: row,
        ),
      ),
    );
  }

  Widget _daftar() {
    if (!_siap) {
      return const Center(child: CircularProgressIndicator());
    }
    final data = _supply.supplies;
    if (data.isEmpty) {
      return Center(
        child: GestureDetector(
          onTap: () {
            setState(() => _siap = false);
            _muat();
          },
          child: const Text(
            'Belum ada supply. Ketuk untuk muat ulang',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _muat,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 16),
        itemCount: data.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final s = data[index];
          final mitra = _mitraDari(s);
          final label = _labelStatus(s['status']);
          return _SupplyCard(
            judul: (mitra?['nama_rental']?.toString() ?? '-').toUpperCase(),
            nama: mitra?['nama_pemilik']?.toString() ?? '-',
            telepon: mitra?['no_telepon']?.toString() ?? '-',
            tanggalSewa: _tanggal(s['tanggal_supply']),
            tanggalKembali: _tanggal(s['tanggal_kembali']),
            status: label,
            warna: _warnaStatus(label),
            onBukti: () => _bukaDetail(s),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final side = width * 0.06;

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: AdminBottomBar(
        currentIndex: 4,
        onAddTap: () => showAddOptionsDialog(context),
      ),
      body: RentraBackground(
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(side, 16, side, 12),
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
                const Text(
                  'AKTIVITAS SUPPLY',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 12),
                ListenableBuilder(
                  listenable: _supply,
                  builder: (context, _) => GlassCard(
                    radius: 10,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0x33FFFFFF),
                          ),
                          child: const Icon(
                            Icons.local_shipping_outlined,
                            size: 14,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Supply Aktif',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 11,
                              ),
                            ),
                            Text(
                              _siap ? '$_jumlahAktif' : '-',
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: ListenableBuilder(
                    listenable: _supply,
                    builder: (context, _) => _daftar(),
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

class _SupplyCard extends StatelessWidget {
  const _SupplyCard({
    required this.judul,
    required this.nama,
    required this.telepon,
    required this.tanggalSewa,
    required this.tanggalKembali,
    required this.status,
    required this.warna,
    required this.onBukti,
  });

  final String judul;
  final String nama;
  final String telepon;
  final String tanggalSewa;
  final String tanggalKembali;
  final String status;
  final Color warna;
  final VoidCallback onBukti;

  Widget _baris(String label, String nilai) => Text(
        '$label : $nilai',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 9,
          height: 1.5,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final imageWidth = MediaQuery.of(context).size.width * 0.26;
    const hijau = Color(0xFF4ADE80);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0x26FFFFFF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x40FFFFFF)),
      ),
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
                    child: Image.asset(
                      'assets/images/car1.png',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Container(color: const Color(0xFF1F2937)),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: warna.withAlpha(40),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: warna),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: warna,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: onBukti,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: hijau.withAlpha(40),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: hijau),
                    ),
                    child: const Text(
                      'Bukti',
                      style: TextStyle(
                        color: hijau,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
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
                  judul,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                _baris('Nama', nama),
                _baris('No telepon', telepon),
                _baris('Tanggal sewa', tanggalSewa),
                _baris('Tanggal kembali', tanggalKembali),
                const SizedBox(height: 4),
                const Text(
                  '-',
                  style: TextStyle(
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