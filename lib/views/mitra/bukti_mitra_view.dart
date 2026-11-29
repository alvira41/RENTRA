import 'package:flutter/material.dart';
import '../../controllers/order_controller.dart';
import '../../core/controllers/app_controllers.dart';
import '../widgets/mitra_mobil_card.dart';
import '../widgets/mitra_page.dart';
import '../widgets/rentra_scaffold.dart';

class BuktiMitraView extends StatefulWidget {
  const BuktiMitraView({super.key, this.idSupply, this.supply});

  final int? idSupply;
  final Map<String, dynamic>? supply;

  @override
  State<BuktiMitraView> createState() => _BuktiMitraViewState();
}

class _BuktiMitraViewState extends State<BuktiMitraView> {
  late final OrderController _order;
  late Future<String?> _buktiFuture;
  Map<String, dynamic>? _data;
  int? _idSupply;
  bool _siap = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_siap) return;
    _siap = true;
    final controllers = AppControllers.of(context);
    _order = controllers.order;
    final args = ModalRoute.of(context)?.settings.arguments;
    final argsMap = args is Map ? args.cast<String, dynamic>() : null;
    final argsId = args is int
        ? args
        : (argsMap?['id_supply'] as num?)?.toInt();
    _idSupply = widget.idSupply ?? argsId;
    _data = widget.supply ??
        argsMap ??
        controllers.supply.supplies.where((s) {
          final sid = (s['id_supply'] as num?)?.toInt();
          return _idSupply != null && sid == _idSupply;
        }).firstOrNull;
    _buktiFuture = _muatBukti();
  }

  Future<String?> _muatBukti() async {
    final idOrder = (_data?['id_order'] as num?)?.toInt();
    if (idOrder == null) return null;
    await _order.loadOrderDetail(idOrder);
    final order = _order.selectedOrder;
    if ((order?['id_order'] as num?)?.toInt() != idOrder) return null;
    final path = order?['bukti_payment']?.toString();
    return _order.buktiUrl(path == null || path.isEmpty ? null : path);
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

  @override
  Widget build(BuildContext context) {
    final status = _data?['status']?.toString();

    return MitraPage(
      title: 'BUKTI PEMBAYARAN',
      showBack: true,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Detail Supply',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        _row('ID Supply', _text('#${_idSupply ?? '-'}')),
                        _row('Status', StatusBadge(_label(status))),
                        _row(
                          'Tanggal Supply',
                          _text(_data?['tanggal_supply']?.toString() ?? '-'),
                        ),
                        _row(
                          'Tanggal Kembali',
                          _text(_data?['tanggal_kembali']?.toString() ?? '-'),
                        ),
                        _row(
                          'ID Order',
                          _text(_data?['id_order']?.toString() ?? '-'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Bukti Pembayaran Order',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        FutureBuilder<String?>(
                          future: _buktiFuture,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState !=
                                ConnectionState.done) {
                              return const SizedBox(
                                height: 220,
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }
                            final url = snapshot.data;
                            return Container(
                              height: 220,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE5E7EB),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: url == null || url.isEmpty
                                  ? const Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.receipt_long_outlined,
                                            size: 36, color: Color(0xFF6B7280)),
                                        SizedBox(height: 8),
                                        Text('Bukti belum diunggah',
                                            style: TextStyle(
                                                color: Color(0xFF6B7280),
                                                fontSize: 10)),
                                      ],
                                    )
                                  : ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.network(
                                        url,
                                        fit: BoxFit.contain,
                                        errorBuilder:
                                            (context, error, stackTrace) =>
                                                const Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(Icons.broken_image_outlined,
                                                size: 36,
                                                color: Color(0xFF6B7280)),
                                            SizedBox(height: 8),
                                            Text('Bukti tidak dapat ditampilkan',
                                                style: TextStyle(
                                                    color: Color(0xFF6B7280),
                                                    fontSize: 10)),
                                          ],
                                        ),
                                      ),
                                    ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, Widget value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SizedBox(
              width: 130,
              child: Text(label,
                  style: const TextStyle(color: Colors.white, fontSize: 10)),
            ),
            Expanded(child: value),
          ],
        ),
      );

  Widget _text(String t) =>
      Text(t, style: const TextStyle(color: Colors.white70, fontSize: 10));
}
