import 'package:flutter/material.dart';
import '../../controllers/order_controller.dart';
import '../../controllers/supply_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/controllers/app_controllers.dart';
import '../../core/utils/formatter.dart';
import '../widgets/rentra_scaffold.dart';

class SupplyOrderView extends StatefulWidget {
  const SupplyOrderView({super.key, required this.idMitra});

  final String idMitra;

  @override
  State<SupplyOrderView> createState() => _SupplyOrderViewState();
}

class _SupplyOrderViewState extends State<SupplyOrderView> {
  late final OrderController _order;
  late final SupplyController _supply;
  bool _loading = true;
  int? _mengirim;

  List<_OrderPilihan> get _orders => _order.orders
      .where((row) => row['status']?.toString() == 'pending')
      .map(_dariBaris)
      .toList();

  @override
  void initState() {
    super.initState();
    final controllers = AppControllers.of(context);
    _order = controllers.order;
    _supply = controllers.supply;
    WidgetsBinding.instance.addPostFrameCallback((_) => _muat());
  }

  Future<void> _muat() async {
    final ok = await _order.loadAllOrders();
    if (!mounted) return;
    setState(() => _loading = false);
    if (!ok) _pesan(_order.errorMessage ?? 'Gagal memuat order pelanggan');
  }

  _OrderPilihan _dariBaris(Map<String, dynamic> row) {
    final details = Formatter.rows(row['order_details']);
    final detail = details.isEmpty ? <String, dynamic>{} : details.first;
    final katalog = Formatter.map(detail['katalog']);
    final user = Formatter.map(row['user']);
    final mulai = DateTime.tryParse(detail['tanggal_pinjam']?.toString() ?? '');
    final kembali = DateTime.tryParse(detail['tanggal_kembali']?.toString() ?? '');
    final status = row['status']?.toString() ?? '';

    return _OrderPilihan(
      id: (row['id_order'] as num?)?.toInt() ?? 0,
      kode: row['transaction_code']?.toString() ?? '-',
      pelanggan: user?['nama_user']?.toString() ?? '-',
      mobil: katalog?['nama_mobil']?.toString() ?? '-',
      status: Formatter.statusOrder(status),
      tanggal: Formatter.tanggal(mulai),
      tanggalKembali: kembali,
    );
  }

  Future<void> _ajukan(_OrderPilihan item) async {
    if (_mengirim != null) return;
    if (widget.idMitra.isEmpty) {
      _pesan('Mitra tidak valid');
      return;
    }
    if (item.id <= 0) {
      _pesan('Order tidak valid');
      return;
    }
    setState(() => _mengirim = item.id);
    final ok = await _supply.createSupply(
      idMitra: widget.idMitra,
      idOrder: item.id,
      tanggalSupply: DateTime.now(),
      tanggalKembali: item.tanggalKembali,
    );
    if (!mounted) return;
    setState(() => _mengirim = null);
    if (ok) {
      Navigator.of(context).pop(true);
      return;
    }
    _pesan(_supply.errorMessage ?? 'Supply gagal diajukan');
  }

  void _pesan(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return RentraScaffold(
      title: 'Pilih Order untuk Supply',
      child: ListenableBuilder(
        listenable: _order,
        builder: (context, _) {
          if (_loading) {
            return const Center(child: CircularProgressIndicator());
          }
          final orders = _orders;
          if (orders.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada order yang belum terkonfirmasi',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            );
          }
          return ListView.separated(
            itemCount: orders.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = orders[index];
              final aktif = _mengirim == item.id;
              return GlassCard(
                padding: const EdgeInsets.all(12),
                child: InkWell(
                  onTap: aktif ? null : () => _ajukan(item),
                  borderRadius: BorderRadius.circular(14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.kode,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.mobil,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${item.pelanggan} • ${item.tanggal} • ${item.status}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      aktif
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(
                              Icons.local_shipping_outlined,
                              color: Color(0xFF60A5FA),
                              size: 18,
                            ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _OrderPilihan {
  const _OrderPilihan({
    required this.id,
    required this.kode,
    required this.pelanggan,
    required this.mobil,
    required this.status,
    required this.tanggal,
    required this.tanggalKembali,
  });

  final int id;
  final String kode;
  final String pelanggan;
  final String mobil;
  final String status;
  final String tanggal;
  final DateTime? tanggalKembali;
}
