import 'dart:async';

import 'package:flutter/material.dart';
import '../../controllers/order_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/controllers/app_controllers.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/formatter.dart';
import '../widgets/add_options_dialog.dart';
import '../widgets/admin_bottom_bar.dart';
import '../widgets/rentra_scaffold.dart';

class _OrderItem {
  const _OrderItem({
    required this.idOrder,
    required this.transactionCode,
    required this.carName,
    required this.customer,
    required this.phone,
    required this.startDate,
    required this.endDate,
    required this.price,
    required this.image,
    required this.status,
    required this.detailCount,
    this.buktiPayment,
  });

  final int idOrder;
  final String transactionCode;
  final String carName;
  final String customer;
  final String phone;
  final String startDate;
  final String endDate;
  final String price;
  final String image;
  final String status;
  final int detailCount;
  final String? buktiPayment;
}

class OrderView extends StatefulWidget {
  const OrderView({super.key});

  @override
  State<OrderView> createState() => _OrderViewState();
}

class _OrderViewState extends State<OrderView> {
  late final OrderController _order;
  Timer? _refreshTimer;
  bool _sibuk = false;

  List<Map<String, dynamic>> _rows = [];

  List<_OrderItem> get _orders => _rows.map(_dariBaris).toList();

  @override
  void initState() {
    super.initState();
    _order = AppControllers.of(context).order;
    WidgetsBinding.instance.addPostFrameCallback((_) => _muat());
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 3),
      (_) => _muat(auto: true),
    );
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _muat({bool auto = false}) async {
    if (_sibuk) return;
    _sibuk = true;
    try {
      final semua = <Map<String, dynamic>>[];
      var ok = true;
      for (final status in ['pending', 'confirmed', 'ongoing']) {
        final berhasil = await _order.loadAllOrders(status: status);
        if (!berhasil) ok = false;
        semua.addAll(List<Map<String, dynamic>>.from(_order.orders));
      }
      if (!mounted) return;
      setState(() => _rows = semua);
      if (!ok && !auto) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_order.errorMessage ?? 'Gagal memuat pesanan')),
        );
      }
    } finally {
      _sibuk = false;
    }
  }

  _OrderItem _dariBaris(Map<String, dynamic> row) {
    final details = Formatter.rows(row['order_details']);
    final detail = details.isEmpty ? <String, dynamic>{} : details.first;
    final katalog = Formatter.map(detail['katalog']);
    final user = Formatter.map(row['user']);
    final mulai = DateTime.tryParse(detail['tanggal_pinjam']?.toString() ?? '');
    final kembali = DateTime.tryParse(
      detail['tanggal_kembali']?.toString() ?? '',
    );

    return _OrderItem(
      idOrder: (row['id_order'] as num?)?.toInt() ?? 0,
      transactionCode: row['transaction_code']?.toString() ?? '-',
      carName: katalog?['nama_mobil']?.toString() ?? '-',
      customer: user?['nama_user']?.toString() ?? '-',
      phone: user?['no_telepon_user']?.toString() ?? '-',
      startDate: Formatter.tanggal(mulai),
      endDate: Formatter.tanggal(kembali),
      price: Formatter.rupiah(row['total_price'] as num?),
      image: katalog?['image']?.toString() ?? '',
      status: row['status']?.toString() ?? '-',
      detailCount: details.length,
      buktiPayment: row['bukti_payment']?.toString(),
    );
  }

  Future<void> _onConfirm(_OrderItem item) async {
    final ok = await _order.confirmOrder(
      item.idOrder,
      refreshStatus: 'pending',
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Pesanan ${item.customer} dikonfirmasi'
              : _order.errorMessage ?? 'Pesanan gagal dikonfirmasi',
        ),
      ),
    );
    if (ok) await _muat();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final sidePadding = width * 0.06;

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: AdminBottomBar(
        currentIndex: 1,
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
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(sidePadding, 18, sidePadding, 8),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'KONFIRMASI PESANAN',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () =>
                          Navigator.of(context).pushNamed(AppRoutes.adminReturn),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4ADE80).withAlpha(40),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF4ADE80)),
                        ),
                        child: const Text(
                          'Pengembalian',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListenableBuilder(
                  listenable: _order,
                  builder: (context, _) {
                    final items = _orders;
                    if (_order.isLoading && items.isEmpty) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    return items.isEmpty
                        ? const Center(
                            child: Text(
                              'Belum ada pesanan masuk',
                              style: TextStyle(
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
                            itemCount: items.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final item = items[index];
                              return _OrderCard(
                                item: item,
                                onConfirm: () => _onConfirm(item),
                                onProof: () => Navigator.of(context).pushNamed(
                                  AppRoutes.adminPaymentProof,
                                  arguments: item.idOrder,
                                ),
                              );
                            },
                          );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.item,
    required this.onConfirm,
    required this.onProof,
  });

  final _OrderItem item;
  final VoidCallback onConfirm;
  final VoidCallback onProof;

  Color _statusColor() {
    switch (item.status) {
      case 'completed':
        return const Color(0xFF4ADE80);
      case 'rejected':
      case 'cancelled':
        return const Color(0xFFEF4444);
      case 'ongoing':
      case 'confirmed':
        return const Color(0xFF60A5FA);
      default:
        return const Color(0xFFFB923C);
    }
  }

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
                _StatusBadge(
                  label: Formatter.statusOrder(item.status),
                  color: _statusColor(),
                ),
                const SizedBox(height: 6),
                if (item.status == 'pending')
                  _ActionChip(
                    label: 'Confirm',
                    color: const Color(0xFF4F6FB8),
                    onTap: onConfirm,
                  ),
                const SizedBox(height: 4),
                _ActionChip(
                  label: item.buktiPayment == null || item.buktiPayment!.isEmpty
                      ? 'Bukti -'
                      : 'Bukti',
                  color: const Color(0xFF60A5FA),
                  onTap: onProof,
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
                  item.carName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                _DetailLine(label: 'Kode', value: item.transactionCode),
                _DetailLine(label: 'Nama', value: item.customer),
                _DetailLine(label: 'No telepon', value: item.phone),
                _DetailLine(label: 'Tanggal sewa', value: item.startDate),
                _DetailLine(label: 'Tanggal kembali', value: item.endDate),
                _DetailLine(
                  label: 'Jumlah mobil',
                  value: '${item.detailCount}',
                ),
                const SizedBox(height: 6),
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

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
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
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color.withAlpha(40),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
