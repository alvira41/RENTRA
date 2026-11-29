import 'package:flutter/material.dart';
import '../../controllers/supply_controller.dart';
import '../../core/controllers/app_controllers.dart';
import '../widgets/mitra_mobil_card.dart';
import '../widgets/mitra_page.dart';
import '../widgets/rentra_scaffold.dart';
import 'bukti_mitra_view.dart';
import 'detail_order_supply_mitra_view.dart';

class StatusSupplyMitraView extends StatefulWidget {
  const StatusSupplyMitraView({super.key});

  @override
  State<StatusSupplyMitraView> createState() => _StatusSupplyMitraViewState();
}

class _StatusSupplyMitraViewState extends State<StatusSupplyMitraView> {
  late final SupplyController _supply;
  late final String? _idMitra;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final controllers = AppControllers.of(context);
    _supply = controllers.supply;
    _idMitra = controllers.auth.idMitra;
    WidgetsBinding.instance.addPostFrameCallback((_) => _muat());
  }

  Future<void> _muat() async {
    final ok = await _supply.loadSupplies(idMitra: _idMitra);
    if (!mounted) return;
    setState(() => _loading = false);
    if (!ok) {
      _pesan(_supply.errorMessage ?? 'Gagal memuat status supply');
    }
  }

  void _pesan(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _bukaDetail(Map<String, dynamic> row) {
    final idOrder = (row['id_order'] as num?)?.toInt();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DetailOrderSupplyMitraView(
          idOrder: idOrder,
          supply: row,
        ),
      ),
    );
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

  int _hitung(String status) =>
      _supply.supplies.where((s) => s['status']?.toString() == status).length;

  Widget _chip(String label, String value) => Expanded(
        child: GlassCard(
          radius: 16,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Column(
            children: [
              Text(label,
                  style: const TextStyle(color: Colors.white70, fontSize: 9)),
              const SizedBox(height: 3),
              Text(value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  )),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return MitraPage(
      title: 'STATUS SUPPLY',
      navIndex: 3,
      child: ListenableBuilder(
        listenable: _supply,
        builder: (context, _) {
          final data = _supply.supplies;
          if (_loading) {
            return const Center(child: CircularProgressIndicator());
          }
          return Column(
            children: [
              Row(
                children: [
                  _chip('Menunggu', '${_hitung('pending')}'),
                  const SizedBox(width: 6),
                  _chip('Diterima', '${_hitung('approved')}'),
                  const SizedBox(width: 6),
                  _chip('Ditolak', '${_hitung('rejected')}'),
                  const SizedBox(width: 6),
                  _chip('Selesai', '${_hitung('returned')}'),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: data.isEmpty
                    ? const Center(
                        child: Text('Belum ada supply',
                            style: TextStyle(
                                color: Colors.white70, fontSize: 11)),
                      )
                    : ListView.separated(
                        itemCount: data.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (_, i) {
                          final row = data[i];
                          final id = (row['id_supply'] as num?)?.toInt() ?? 0;
                          final status = row['status']?.toString();
                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _bukaDetail(row),
                            child: MitraMobilCard(
                            data: MitraMobilData(
                              nama: 'Supply #$id',
                              merk: row['mitra']?['nama_rental']?.toString() ?? '',
                              nopol: '',
                              spesifikasi: '',
                              kapasitas: '',
                              bbm: '',
                              harga: 0,
                              status: _label(status),
                            ),
                            actions: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Tanggal supply : ${row['tanggal_supply'] ?? '-'}',
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 9),
                                ),
                                Text(
                                  'Tanggal kembali : ${row['tanggal_kembali'] ?? '-'}',
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 9),
                                ),
                                Text(
                                  'ID Order : ${row['id_order'] ?? '-'}',
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 9),
                                ),
                                const Text(
                                  'Ketuk card untuk detail order',
                                  style: TextStyle(
                                      color: Colors.white54, fontSize: 8),
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  alignment: WrapAlignment.end,
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    SmallButton(
                                      label: 'Detail Order',
                                      icon: Icons.article_outlined,
                                      onTap: () => _bukaDetail(row),
                                    ),
                                    SmallButton(
                                      label: 'Lihat Bukti',
                                      icon: Icons.receipt_long,
                                      onTap: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => BuktiMitraView(
                                            idSupply: id,
                                            supply: row,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                             ),
                           ),
                         );
                       },
                     ),
               ),
            ],
          );
        },
      ),
    );
  }
}
