import 'package:flutter/material.dart';
import '../../controllers/order_controller.dart';
import '../../controllers/supply_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/controllers/app_controllers.dart';
import '../../core/utils/formatter.dart';
import '../mitra/detail_order_supply_mitra_view.dart';
import '../widgets/rentra_scaffold.dart';

class AdminSupplyStatusView extends StatefulWidget {
  const AdminSupplyStatusView({super.key});

  @override
  State<AdminSupplyStatusView> createState() => _AdminSupplyStatusViewState();
}

class _AdminSupplyStatusViewState extends State<AdminSupplyStatusView> {
  late final SupplyController _supply;
  late final OrderController _order;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final controllers = AppControllers.of(context);
    _supply = controllers.supply;
    _order = controllers.order;
    _muat();
  }

  Future<void> _muat() async {
    await Future.wait([
      _supply.loadSupplies(),
      _order.loadAllOrders(),
    ]);
    if (!mounted) return;
    setState(() => _loading = false);
  }

  String _label(String? status) {
    switch (status) {
      case 'pending':
        return 'Menunggu';
      case 'approved':
        return 'Diterima';
      case 'rejected':
        return 'Ditolak';
      case 'returned':
        return 'Selesai';
      default:
        return status ?? '-';
    }
  }

  Map<String, dynamic>? _orderDari(dynamic id) {
    if (id == null) return null;
    final idInt = (id as num?)?.toInt();
    if (idInt == null) return null;
    return _order.orders
        .where((o) => (o['id_order'] as num?)?.toInt() == idInt)
        .firstOrNull;
  }

  String _namaMitra(Map<String, dynamic> row) {
    final mitra = Formatter.map(row['mitra']);
    final nama = mitra?['nama_rental']?.toString() ??
        mitra?['nama_pemilik']?.toString();
    if (nama != null && nama.isNotEmpty && nama != '-') return nama;
    final idMitra = row['id_mitra']?.toString();
    return _supply.mitraList
        .where((m) => m['id_mitra']?.toString() == idMitra)
        .firstOrNull?['nama_rental']
        ?.toString() ?? '-';
  }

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

  Widget _baris(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Text(
          '$label : $value',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 9),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return RentraScaffold(
      title: 'STATUS SUPPLY',
      child: ListenableBuilder(
        listenable: _supply,
        builder: (context, _) {
          if (_loading) return const Center(child: CircularProgressIndicator());
          final data = _supply.supplies;
          if (data.isEmpty) {
            return const Center(
              child: Text('Belum ada supply',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
            );
          }
          return ListView.separated(
            itemCount: data.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final row = data[i];
              final id = (row['id_supply'] as num?)?.toInt() ?? 0;
              final order = _orderDari(row['id_order']);
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _bukaDetail(row),
                child: GlassCard(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Supply #$id',
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              )),
                          Text(_label(row['status']?.toString()),
                              style: const TextStyle(
                                color: Color(0xFF60A5FA),
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                              )),
                        ],
                      ),
                      const SizedBox(height: 6),
                      _baris('Mitra', _namaMitra(row)),
                      _baris(
                        'Kode Order',
                        order?['transaction_code']?.toString() ?? '-',
                      ),
                      _baris(
                        'Status Order',
                        Formatter.statusOrder(order?['status']?.toString()),
                      ),
                      _baris(
                        'Tanggal Supply',
                        row['tanggal_supply']?.toString() ?? '-',
                      ),
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Ketuk untuk detail order',
                          style: TextStyle(
                            color: AppColors.textSecondary.withAlpha(160),
                            fontSize: 8,
                          ),
                        ),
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
