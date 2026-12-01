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

class _ActivityItem {
  const _ActivityItem({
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
    required this.denda,
    this.mulai,
    this.kembali,
  });

  final int idOrder;
  final String transactionCode;
  final String carName;
  final String customer;
  final String phone;
  final String startDate;
  final String endDate;
  final DateTime? mulai;
  final DateTime? kembali;
  final String price;
  final String image;
  final String status;
  final num denda;
}

class _ActivityEvent {
  const _ActivityEvent({
    required this.label,
    required this.waktu,
    required this.item,
    required this.status,
    required this.urutan,
  });

  final String label;
  final DateTime? waktu;
  final _ActivityItem item;
  final String status;
  final int urutan;
}

class _ActivityGroup {
  const _ActivityGroup({
    required this.status,
    required this.label,
    required this.events,
  });

  final String status;
  final String label;
  final List<_ActivityEvent> events;
}

class ActivityView extends StatefulWidget {
  const ActivityView({super.key});

  @override
  State<ActivityView> createState() => _ActivityViewState();
}

class _ActivityViewState extends State<ActivityView> {
  late final OrderController _order;
  DateTime? _tanggalDipilih;
  String? _filterAktivitas;
  Timer? _refreshTimer;
  bool _sibuk = false;

  List<_ActivityEvent> get _events {
    final semua = _order.orders.expand(_eventsDariOrder).toList();
    semua.sort((a, b) {
      final wa = a.waktu;
      final wb = b.waktu;
      if (wa == null && wb == null) return b.urutan.compareTo(a.urutan);
      if (wa == null) return 1;
      if (wb == null) return -1;
      final beda = wb.compareTo(wa);
      return beda != 0 ? beda : b.urutan.compareTo(a.urutan);
    });
    final pilih = _tanggalDipilih;
    if (pilih == null) return semua;
    final hari = DateTime(pilih.year, pilih.month, pilih.day);
    return semua.where((event) {
      final waktu = event.waktu;
      if (waktu == null) return false;
      return DateTime(waktu.year, waktu.month, waktu.day) == hari;
    }).toList();
  }

  List<_ActivityGroup> _grup(List<_ActivityEvent> events) {
    final label = {
      'ongoing': 'Sedang Disewa',
      'confirmed': 'Dikonfirmasi',
      'completed': 'Selesai',
      'pending': 'Menunggu Konfirmasi',
      'rejected': 'Ditolak',
      'cancelled': 'Dibatalkan',
      'crud': 'CRUD',
    };
    final urutan = {
      'pending': 0,
      'confirmed': 1,
      'ongoing': 2,
      'completed': 3,
      'rejected': 3,
      'cancelled': 3,
      'crud': 4,
    };
    final grup = label.entries
        .map(
          (e) => _ActivityGroup(
            status: e.key,
            label: e.value,
            events: events.where((event) => event.status == e.key).toList(),
          ),
        )
        .where((group) => group.events.isNotEmpty)
        .toList();
    grup.sort((a, b) {
      final wa = a.events.first.waktu;
      final wb = b.events.first.waktu;
      if (wa == null && wb == null) {
        return (urutan[b.status] ?? 0).compareTo(urutan[a.status] ?? 0);
      }
      if (wa == null) return 1;
      if (wb == null) return -1;
      final beda = wb.compareTo(wa);
      return beda != 0
          ? beda
          : (urutan[b.status] ?? 0).compareTo(urutan[a.status] ?? 0);
    });
    return grup;
  }

  List<_ActivityEvent> _eventsDariOrder(Map<String, dynamic> row) {
    final item = _dariBaris(row);
    final status = item.status;
    final dibuat = DateTime.tryParse(row['created_at']?.toString() ?? '');
    final diperbarui = DateTime.tryParse(row['updated_at']?.toString() ?? '');
    final events = <_ActivityEvent>[
      _ActivityEvent(
        label: 'Menunggu Konfirmasi',
        waktu: dibuat,
        item: item,
        status: 'pending',
        urutan: 0,
      ),
    ];
    switch (status) {
      case 'confirmed':
        events.add(_ActivityEvent(
          label: 'Dikonfirmasi',
          waktu: dibuat,
          item: item,
          status: status,
          urutan: 1,
        ));
      case 'ongoing':
        events
          ..add(_ActivityEvent(
            label: 'Dikonfirmasi',
            waktu: dibuat,
            item: item,
            status: 'confirmed',
            urutan: 1,
          ))
          ..add(_ActivityEvent(
            label: 'Sedang Disewa',
            waktu: dibuat,
            item: item,
            status: status,
            urutan: 2,
          ));
      case 'completed':
        events
          ..add(_ActivityEvent(
            label: 'Dikonfirmasi',
            waktu: dibuat,
            item: item,
            status: 'confirmed',
            urutan: 1,
          ))
          ..add(_ActivityEvent(
            label: 'Sedang Disewa',
            waktu: dibuat,
            item: item,
            status: 'ongoing',
            urutan: 2,
          ))
          ..add(_ActivityEvent(
            label: 'Selesai',
            waktu: _tanggalKembaliAktual(row) ?? dibuat,
            item: item,
            status: status,
            urutan: 3,
          ));
      case 'rejected':
        events.add(_ActivityEvent(
          label: 'Ditolak',
          waktu: dibuat,
          item: item,
          status: status,
          urutan: 3,
        ));
      case 'cancelled':
        events.add(_ActivityEvent(
          label: 'Dibatalkan',
          waktu: dibuat,
          item: item,
          status: status,
          urutan: 3,
        ));
    }
    if (dibuat != null) {
      events.add(_ActivityEvent(
        label: 'Dibuat',
        waktu: dibuat,
        item: item,
        status: 'crud',
        urutan: 0,
      ));
    }
    if (diperbarui != null && diperbarui != dibuat) {
      events.add(_ActivityEvent(
        label: 'Diperbarui',
        waktu: diperbarui,
        item: item,
        status: 'crud',
        urutan: 1,
      ));
    }
    return events;
  }

  DateTime? _tanggalKembaliAktual(Map<String, dynamic> row) {
    for (final detail in Formatter.rows(row['order_details'])) {
      for (final denda in Formatter.rows(detail['denda'])) {
        final aktual = DateTime.tryParse(
          denda['tanggal_kembali_aktual']?.toString() ?? '',
        );
        if (aktual != null) return aktual;
      }
    }
    return null;
  }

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
      final hasil = await Future.wait([
        _order.loadAllOrders(),
        _order.loadDenda(),
        _order.loadStats(),
      ]);
      if (!hasil.every((e) => e) && !auto && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_order.errorMessage ?? 'Gagal memuat aktivitas'),
          ),
        );
      }
    } finally {
      _sibuk = false;
    }
  }

  _ActivityItem _dariBaris(Map<String, dynamic> row) {
    final details = Formatter.rows(row['order_details']);
    final detail = details.isEmpty ? <String, dynamic>{} : details.first;
    final katalog = Formatter.map(detail['katalog']);
    final user = Formatter.map(row['user']);
    final mulai = DateTime.tryParse(detail['tanggal_pinjam']?.toString() ?? '');
    final kembali = DateTime.tryParse(
      detail['tanggal_kembali']?.toString() ?? '',
    );

    num denda = 0;
    for (final d in details) {
      final dendaRows = Formatter.rows(d['denda']);
      for (final itemDenda in dendaRows) {
        denda += (itemDenda['total_denda'] as num?) ?? 0;
      }
    }

    return _ActivityItem(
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
      denda: denda,
      mulai: mulai,
      kembali: kembali,
    );
  }

  String _today() {
    final tanggal = _tanggalDipilih ?? DateTime.now();
    final day = tanggal.day.toString().padLeft(2, '0');
    final month = tanggal.month.toString().padLeft(2, '0');
    return '$day-$month-${tanggal.year}';
  }

  Future<void> _pilihTanggal() async {
    final pilihan = await showDatePicker(
      context: context,
      initialDate: _tanggalDipilih ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (pilihan == null || !mounted) return;
    setState(() => _tanggalDipilih = pilihan);
  }

  String _angka(String key) =>
      (_order.stats[key]?.toString() ?? '0').padLeft(3, '0');

  int _hitungFilter(List<_ActivityEvent> events, String? status) => status == null
      ? events.length
      : events.where((event) => event.status == status).length;

  @override
  Widget build(BuildContext context) {
    final layar = MediaQuery.of(context).size;
    final width = layar.width;
    final sidePadding = width * 0.06;
    final tinggiKosong = layar.height * 0.42;

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: AdminBottomBar(
        currentIndex: 4,
        onAddTap: () => showAddOptionsDialog(context),
      ),
      body: RentraBackground(
        child: SafeArea(
          bottom: false,
          child: ListenableBuilder(
            listenable: _order,
            builder: (context, _) {
              final semuaEvents = _events;
              final events = _filterAktivitas == null
                  ? semuaEvents
                  : semuaEvents
                      .where((e) => e.status == _filterAktivitas)
                      .toList();
              final grup = _grup(events);
              final daftarFilter = <MapEntry<String, String?>>[
                const MapEntry('Semua', null),
                const MapEntry('Sedang Disewa', 'ongoing'),
                const MapEntry('Dikonfirmasi', 'confirmed'),
                const MapEntry('Selesai', 'completed'),
                const MapEntry('Menunggu', 'pending'),
                const MapEntry('Ditolak', 'rejected'),
                const MapEntry('Dibatalkan', 'cancelled'),
                const MapEntry('CRUD', 'crud'),
              ];
              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(sidePadding, 16, sidePadding, 16),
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
                      'AKTIVITAS',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            icon: Icons.account_balance_wallet_outlined,
                            label: 'Pendapatan',
                            value: Formatter.rupiah(
                              _order.stats['total_pendapatan'] as num?,
                            ),
                            onTap: () => Navigator.of(context)
                                .pushNamed(AppRoutes.adminPendapatan),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.calendar_today_outlined,
                            label: 'Tanggal',
                            value: _today(),
                            onTap: _pilihTanggal,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            icon: Icons.directions_car_outlined,
                            label: 'Total Mobil',
                            value: _angka('total_mobil'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.key_outlined,
                            label: 'Sewa Aktif',
                            value: _angka('order_ongoing'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Denda tercatat: ${_order.dendaList.where((d) => ((d['total_denda'] as num?) ?? 0) > 0).length}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 9,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final filter in daftarFilter)
                          _FilterChip(
                            label:
                                '${filter.key} (${_hitungFilter(semuaEvents, filter.value)})',
                            selected: _filterAktivitas == filter.value,
                            color: filter.value == null
                                ? AppColors.textPrimary
                                : _warnaStatus(filter.value!),
                            onTap: () => setState(
                              () => _filterAktivitas = filter.value,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (_order.isLoading && events.isEmpty)
                      const Center(child: CircularProgressIndicator())
                    else if (events.isEmpty)
                      SizedBox(
                        height: tinggiKosong,
                        child: Center(
                          child: Text(
                            _tanggalDipilih == null
                                ? 'Belum ada aktivitas'
                                : 'Belum ada aktivitas pada ${_today()}',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final group in grup) ...[
                            _ActivitySectionHeader(
                              label: group.label,
                              jumlah: group.events.length,
                              color: _warnaStatus(group.status),
                            ),
                            for (var i = 0; i < group.events.length; i++) ...[
                              _ActivityCard(
                                item: group.events[i].item,
                                label: group.events[i].label,
                                status: group.events[i].status,
                                waktu: group.events[i].waktu,
                                onProof: () => Navigator.of(context).pushNamed(
                                  AppRoutes.adminPaymentProof,
                                  arguments: group.events[i].item.idOrder,
                                ),
                              ),
                              if (i < group.events.length - 1)
                                const SizedBox(height: 12),
                            ],
                            const SizedBox(height: 12),
                          ],
                        ],
                      ),
                  ],
                ),
              );
            },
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
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? const Color(0x333B82F6) : const Color(0x14FFFFFF),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? color : const Color(0x40FFFFFF)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? color : AppColors.textSecondary,
            fontSize: 9,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

Color _warnaStatus(String status) => switch (status) {
      'completed' => const Color(0xFF4ADE80),
      'rejected' || 'cancelled' => const Color(0xFFEF4444),
      'ongoing' || 'confirmed' => const Color(0xFF60A5FA),
      'crud' => const Color(0xFFC084FC),
      _ => const Color(0xFFFB923C),
    };

class _ActivitySectionHeader extends StatelessWidget {
  const _ActivitySectionHeader({
    required this.label,
    required this.jumlah,
    required this.color,
  });

  final String label;
  final int jumlah;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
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
            '$jumlah aktivitas',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: const Color(0x26FFFFFF),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, size: 14, color: AppColors.textPrimary),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 9,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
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
            if (onTap != null)
              const Icon(
                Icons.chevron_right,
                size: 16,
                color: AppColors.textSecondary,
              ),
          ],
        ),
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    required this.item,
    required this.label,
    required this.status,
    required this.waktu,
    required this.onProof,
  });

  final _ActivityItem item;
  final String label;
  final String status;
  final DateTime? waktu;
  final VoidCallback onProof;

  Color _statusColor() => _warnaStatus(status);

  @override
  Widget build(BuildContext context) {
    final imageWidth = MediaQuery.of(context).size.width * 0.26;
    final statusColor = _statusColor();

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
                _Chip(
                  label: label,
                  color: statusColor,
                ),
                if (item.denda > 0 && status == 'completed') ...[
                  const SizedBox(height: 4),
                  _Chip(
                    label: 'Denda ${Formatter.rupiah(item.denda)}',
                    color: const Color(0xFFEF4444),
                  ),
                ],
                const SizedBox(height: 4),
                _Chip(
                  label: 'Bukti',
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
                _DetailLine(label: 'Waktu', value: Formatter.tanggal(waktu)),
                _DetailLine(label: 'Kode', value: item.transactionCode),
                _DetailLine(label: 'Nama', value: item.customer),
                _DetailLine(label: 'No telepon', value: item.phone),
                _DetailLine(label: 'Tanggal sewa', value: item.startDate),
                _DetailLine(label: 'Tanggal kembali', value: item.endDate),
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

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.color, this.onTap});

  final String label;
  final Color color;
  final VoidCallback? onTap;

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
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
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
