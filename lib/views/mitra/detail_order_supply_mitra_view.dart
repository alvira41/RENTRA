import 'package:flutter/material.dart';
import '../../controllers/order_controller.dart';
import '../../controllers/supply_controller.dart';
import '../../core/controllers/app_controllers.dart';
import '../../core/utils/formatter.dart';
import '../widgets/mitra_mobil_card.dart';
import '../widgets/rentra_scaffold.dart';
import 'bukti_mitra_view.dart';

class DetailOrderSupplyMitraView extends StatefulWidget {
  const DetailOrderSupplyMitraView({
    super.key,
    required this.idOrder,
    required this.supply,
  });

  final int? idOrder;
  final Map<String, dynamic> supply;

  @override
  State<DetailOrderSupplyMitraView> createState() =>
      _DetailOrderSupplyMitraViewState();
}

class _DetailOrderSupplyMitraViewState
    extends State<DetailOrderSupplyMitraView> {
  late final OrderController _order;
  late final SupplyController _supply;
  late Future<void> _muatFuture;

  @override
  void initState() {
    super.initState();
    final controllers = AppControllers.of(context);
    _order = controllers.order;
    _supply = controllers.supply;
    _muatFuture = Future<void>.delayed(Duration.zero, _muat);
  }

  Future<void> _muat() async {
    final id = widget.idOrder;
    if (id != null) await _order.loadOrderDetail(id);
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

  String _namaMitra() {
    final mitra = Formatter.map(widget.supply['mitra']);
    final nama = mitra?['nama_rental']?.toString() ??
        mitra?['nama_pemilik']?.toString();
    if (nama != null && nama.isNotEmpty && nama != '-') return nama;
    final idMitra = widget.supply['id_mitra']?.toString();
    final dariList = _supply.mitraList
        .where((m) => m['id_mitra']?.toString() == idMitra)
        .firstOrNull?['nama_rental']
        ?.toString();
    return dariList ?? '-';
  }

  Widget _baris(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            SizedBox(
              width: 120,
              child: Text(label,
                  style: const TextStyle(color: Colors.white70, fontSize: 10)),
            ),
            Expanded(
              child: Text(value,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return RentraScaffold(
      title: 'DETAIL ORDER SUPPLY',
      child: FutureBuilder<void>(
        future: _muatFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final id = widget.idOrder;
          final order = _order.selectedOrder;
          final valid = id != null &&
              (order?['id_order'] as num?)?.toInt() == id;
          final row = valid ? order! : <String, dynamic>{};
          final details = Formatter.rows(row['order_details']);
          final detail = details.isEmpty ? <String, dynamic>{} : details.first;
          final katalog = Formatter.map(detail['katalog']);
          final user = Formatter.map(row['user']);
          final mulai = DateTime.tryParse(
            detail['tanggal_pinjam']?.toString() ?? '',
          );
          final kembali = DateTime.tryParse(
            detail['tanggal_kembali']?.toString() ?? '',
          );
          final statusOrder = row['status']?.toString();
          final statusSupply = widget.supply['status']?.toString();
          final idSupply = (widget.supply['id_supply'] as num?)?.toInt();

          return SingleChildScrollView(
            child: Column(
              children: [
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Order Pelanggan',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      _baris(
                        'Kode Order',
                        row['transaction_code']?.toString() ?? '-',
                      ),
                      _baris(
                        'Pelanggan',
                        user?['nama_user']?.toString() ?? '-',
                      ),
                      _baris('No Telepon',
                          user?['no_telepon_user']?.toString() ?? '-'),
                      _baris('Tanggal Sewa', Formatter.tanggal(mulai)),
                      _baris('Tanggal Kembali', Formatter.tanggal(kembali)),
                      _baris(
                        'Total',
                        Formatter.rupiah(row['total_price'] as num?),
                      ),
                      _baris(
                        'Status Order',
                        Formatter.statusOrder(statusOrder),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                MitraMobilCard(
                  data: MitraMobilData(
                    nama: katalog?['nama_mobil']?.toString() ?? '-',
                    merk: '',
                    nopol: '',
                    spesifikasi: '',
                    kapasitas: '',
                    bbm: '',
                    harga: (katalog?['price'] as num?)?.toInt() ?? 0,
                    status: Formatter.statusOrder(statusOrder),
                    foto: katalog?['image']?.toString(),
                  ),
                ),
                const SizedBox(height: 10),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Konfirmasi Supply',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      _baris('ID Supply', '#${idSupply ?? '-'}'),
                      _baris('Mitra', _namaMitra()),
                      _baris('Status Supply', _label(statusSupply)),
                      _baris(
                        'Tanggal Supply',
                        widget.supply['tanggal_supply']?.toString() ?? '-',
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: SmallButton(
                          label: 'Lihat Bukti',
                          icon: Icons.receipt_long,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BuktiMitraView(
                                idSupply: idSupply,
                                supply: widget.supply,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
