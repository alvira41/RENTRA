import 'package:flutter/material.dart';
import '../../controllers/order_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/controllers/app_controllers.dart';
import '../../core/utils/formatter.dart';
import '../widgets/rentra_scaffold.dart';

const _statusBerpenghasilan = ['confirmed', 'ongoing', 'completed'];

class PendapatanView extends StatefulWidget {
  const PendapatanView({super.key});

  @override
  State<PendapatanView> createState() => _PendapatanViewState();
}

class _PendapatanViewState extends State<PendapatanView> {
  late final OrderController _order;
  bool _siap = false;
  int _pilihan = 0;

  @override
  void initState() {
    super.initState();
    _order = AppControllers.of(context).order;
    WidgetsBinding.instance.addPostFrameCallback((_) => _muat());
  }

  Future<void> _muat() async {
    await Future.wait([
      _order.loadAllOrders(),
      _order.loadDenda(),
    ]);
    if (mounted) setState(() => _siap = true);
  }

  List<Map<String, dynamic>> get _sewa => _order.orders
      .where((o) => _statusBerpenghasilan.contains(o['status']?.toString()))
      .toList();

  num get _totalSewa => _sewa.fold<num>(
      0, (total, o) => total + ((o['total_price'] as num?) ?? 0));

  num get _totalDenda => _order.dendaList.fold<num>(
      0, (total, d) => total + ((d['total_denda'] as num?) ?? 0));

  Map<int, String> get _kodeOrder => {
        for (final o in _order.orders)
          if ((o['id_order'] as num?)?.toInt() != null)
            (o['id_order'] as num).toInt():
                o['transaction_code']?.toString() ?? '-',
      };

  _SewaItem _sewaDari(Map<String, dynamic> row) {
    final details = Formatter.rows(row['order_details']);
    final detail = details.isEmpty ? <String, dynamic>{} : details.first;
    final katalog = Formatter.map(detail['katalog']);
    final user = Formatter.map(row['user']);
    final mulai = DateTime.tryParse(detail['tanggal_pinjam']?.toString() ?? '');
    final kembali =
        DateTime.tryParse(detail['tanggal_kembali']?.toString() ?? '');
    final transaksi = DateTime.tryParse(row['created_at']?.toString() ?? '') ??
        mulai;
    return _SewaItem(
      kode: row['transaction_code']?.toString() ?? '-',
      mobil: katalog?['nama_mobil']?.toString() ?? '-',
      penyewa: user?['nama_user']?.toString() ?? '-',
      tanggal: Formatter.tanggal(transaksi),
      periode: '${Formatter.tanggal(mulai)} - ${Formatter.tanggal(kembali)}',
      status: Formatter.statusOrder(row['status']?.toString()),
      jumlah: (row['total_price'] as num?) ?? 0,
    );
  }

  _DendaItem _dendaDari(Map<String, dynamic> row) {
    final detail = Formatter.map(row['order_details']);
    final katalog = Formatter.map(detail?['katalog']);
    final idOrder = (detail?['id_order'] as num?)?.toInt();
    final aktual = row['tanggal_kembali_aktual']?.toString();
    final tanggal = aktual != null && aktual.isNotEmpty
        ? aktual
        : row['tanggal_kembali_seharusnya']?.toString();
    return _DendaItem(
      kode: idOrder == null ? '-' : (_kodeOrder[idOrder] ?? '-'),
      mobil: katalog?['nama_mobil']?.toString() ?? '-',
      tanggal: Formatter.tanggalJam(DateTime.tryParse(tanggal ?? '')),
      jam: (row['keterlambatan_jam'] as num?)?.toInt() ??
          (((row['keterlambatan_hari'] as num?)?.toInt() ?? 0) * 24),
      jumlah: (row['total_denda'] as num?) ?? 0,
    );
  }

  Widget _chipPilihan({
    required String label,
    required int index,
    required Color warna,
    required int jumlah,
  }) {
    final selected = _pilihan == index;
    return ChoiceChip(
      label: Text('$label ($jumlah)'),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => setState(() => _pilihan = index),
      backgroundColor: const Color(0x1AFFFFFF),
      selectedColor: warna.withAlpha(40),
      side: BorderSide(color: selected ? warna : const Color(0x40FFFFFF)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      visualDensity: VisualDensity.compact,
      labelStyle: TextStyle(
        color: selected ? warna : AppColors.textSecondary,
        fontSize: 10,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RentraScaffold(
      title: 'PENDAPATAN',
      child: ListenableBuilder(
        listenable: _order,
        builder: (context, _) {
          if (!_siap) {
            return const Center(child: CircularProgressIndicator());
          }
          final sewa = _sewa.map(_sewaDari).toList();
          final denda = _order.dendaList
              .where((row) => ((row['total_denda'] as num?) ?? 0) > 0)
              .map(_dendaDari)
              .toList();
          final total = _totalSewa + _totalDenda;

          return RefreshIndicator(
            onRefresh: _muat,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 16),
              children: [
                _Ringkasan(
                  total: total,
                  sewa: _totalSewa,
                  denda: _totalDenda,
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _chipPilihan(
                      label: 'Sewa Mobil',
                      index: 0,
                      warna: const Color(0xFF4ADE80),
                      jumlah: sewa.length,
                    ),
                    _chipPilihan(
                      label: 'Denda',
                      index: 1,
                      warna: const Color(0xFFEF4444),
                      jumlah: denda.length,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (_pilihan == 0) ...[
                  _JudulBagian(
                    label: 'Pendapatan Sewa Mobil',
                    jumlah: sewa.length,
                    warna: const Color(0xFF4ADE80),
                  ),
                  const SizedBox(height: 8),
                  if (sewa.isEmpty)
                    const _Kosong(teks: 'Belum ada pendapatan sewa mobil')
                  else
                    for (var i = 0; i < sewa.length; i++) ...[
                      _BarisPendapatan(
                        ikon: Icons.directions_car_outlined,
                        judul: sewa[i].mobil,
                        baris1: 'Kode : ${sewa[i].kode}',
                        baris2: 'Penyewa : ${sewa[i].penyewa}',
                        baris3: 'Tanggal : ${sewa[i].tanggal}',
                        baris4: 'Periode : ${sewa[i].periode}',
                        status: sewa[i].status,
                        jumlah: sewa[i].jumlah,
                        warna: const Color(0xFF4ADE80),
                      ),
                      if (i < sewa.length - 1) const SizedBox(height: 10),
                    ],
                ] else ...[
                  _JudulBagian(
                    label: 'Pendapatan Denda',
                    jumlah: denda.length,
                    warna: const Color(0xFFEF4444),
                  ),
                  const SizedBox(height: 8),
                  if (denda.isEmpty)
                    const _Kosong(teks: 'Belum ada pendapatan denda')
                  else
                    for (var i = 0; i < denda.length; i++) ...[
                      _BarisPendapatan(
                        ikon: Icons.gavel_outlined,
                        judul: denda[i].mobil,
                        baris1: 'Kode : ${denda[i].kode}',
                        baris2: 'Dikembalikan : ${denda[i].tanggal}',
                        baris3: 'Keterlambatan : ${denda[i].jam} jam',
                        jumlah: denda[i].jumlah,
                        warna: const Color(0xFFEF4444),
                      ),
                      if (i < denda.length - 1) const SizedBox(height: 10),
                    ],
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SewaItem {
  const _SewaItem({
    required this.kode,
    required this.mobil,
    required this.penyewa,
    required this.tanggal,
    required this.periode,
    required this.status,
    required this.jumlah,
  });

  final String kode;
  final String mobil;
  final String penyewa;
  final String tanggal;
  final String periode;
  final String status;
  final num jumlah;
}

class _DendaItem {
  const _DendaItem({
    required this.kode,
    required this.mobil,
    required this.tanggal,
    required this.jam,
    required this.jumlah,
  });

  final String kode;
  final String mobil;
  final String tanggal;
  final int jam;
  final num jumlah;
}

class _Ringkasan extends StatelessWidget {
  const _Ringkasan({
    required this.total,
    required this.sewa,
    required this.denda,
  });

  final num total;
  final num sewa;
  final num denda;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'TOTAL PENDAPATAN',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 9,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            Formatter.rupiah(total),
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MiniTotal(
                  label: 'Sewa Mobil',
                  value: sewa,
                  warna: const Color(0xFF4ADE80),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MiniTotal(
                  label: 'Denda',
                  value: denda,
                  warna: const Color(0xFFEF4444),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniTotal extends StatelessWidget {
  const _MiniTotal({
    required this.label,
    required this.value,
    required this.warna,
  });

  final String label;
  final num value;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: warna.withAlpha(26),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: warna.withAlpha(120)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: warna, shape: BoxShape.circle),
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 9,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            Formatter.rupiah(value),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _JudulBagian extends StatelessWidget {
  const _JudulBagian({
    required this.label,
    required this.jumlah,
    required this.warna,
  });

  final String label;
  final int jumlah;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: warna, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Text(
          '$jumlah transaksi',
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 9,
          ),
        ),
      ],
    );
  }
}

class _BarisPendapatan extends StatelessWidget {
  const _BarisPendapatan({
    required this.ikon,
    required this.judul,
    required this.baris1,
    required this.baris2,
    required this.baris3,
    required this.jumlah,
    required this.warna,
    this.baris4,
    this.status,
  });

  final IconData ikon;
  final String judul;
  final String baris1;
  final String baris2;
  final String baris3;
  final String? baris4;
  final num jumlah;
  final Color warna;
  final String? status;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: warna.withAlpha(26),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: warna.withAlpha(120)),
            ),
            child: Icon(ikon, size: 16, color: warna),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        judul,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (status != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 1),
                        decoration: BoxDecoration(
                          color: const Color(0x333B82F6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          status!,
                          style: const TextStyle(
                            color: Color(0xFF60A5FA),
                            fontSize: 8,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                _Baris(teks: baris1),
                _Baris(teks: baris2),
                _Baris(teks: baris3),
                if (baris4 != null) _Baris(teks: baris4!),
                const SizedBox(height: 4),
                Text(
                  Formatter.rupiah(jumlah),
                  style: TextStyle(
                    color: warna,
                    fontSize: 12,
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

class _Baris extends StatelessWidget {
  const _Baris({required this.teks});

  final String teks;

  @override
  Widget build(BuildContext context) {
    return Text(
      teks,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 9,
        height: 1.4,
      ),
    );
  }
}

class _Kosong extends StatelessWidget {
  const _Kosong({required this.teks});

  final String teks;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Center(
        child: Text(
          teks,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 10,
          ),
        ),
      ),
    );
  }
}
