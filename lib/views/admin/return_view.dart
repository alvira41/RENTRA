import 'package:flutter/material.dart';
import '../../controllers/order_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/controllers/app_controllers.dart';
import '../../core/utils/formatter.dart';
import '../widgets/add_options_dialog.dart';
import '../widgets/admin_bottom_bar.dart';

class _ReturnItem {
  const _ReturnItem({
    required this.idOrder,
    required this.idOrderDetail,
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
    required this.kembali,
    required this.tarifDenda,
    required this.selesai,
  });

  final int idOrder;
  final int idOrderDetail;
  final String transactionCode;
  final String carName;
  final String customer;
  final String phone;
  final String startDate;
  final String endDate;
  final String price;
  final String image;
  final String status;
  final num denda;
  final DateTime? kembali;
  final num tarifDenda;
  final bool selesai;
}

int _jamTelat(_ReturnItem item, DateTime aktual) {
  if (item.kembali == null) return 0;
  return Formatter.jamTerlambat(item.kembali!, aktual);
}

num _dendaItem(_ReturnItem item, DateTime aktual, num? tarifOverride) {
  if (item.selesai) return item.denda;
  final tarif = tarifOverride ?? item.tarifDenda;
  return _jamTelat(item, aktual) * tarif;
}

String _labelDendaCard(_ReturnItem item, DateTime aktual, num? tarifOverride) {
  if (item.selesai) {
    return item.denda > 0
        ? 'Denda\n${Formatter.rupiah(item.denda)}'
        : 'Tanpa denda';
  }
  if (item.kembali == null) return 'Belum ada tanggal';
  final jam = _jamTelat(item, aktual);
  if (jam == 0) return 'Belum denda';
  return 'Telat $jam jam\n${Formatter.rupiah(_dendaItem(item, aktual, tarifOverride))}';
}

Color _warnaDenda(_ReturnItem item, DateTime aktual) {
  final ada = item.selesai ? item.denda > 0 : _jamTelat(item, aktual) > 0;
  return ada ? const Color(0xFFFBBF24) : const Color(0xFF4ADE80);
}

class ReturnView extends StatefulWidget {
  const ReturnView({super.key, this.idOrder});

  final int? idOrder;

  @override
  State<ReturnView> createState() => _ReturnViewState();
}

class _ReturnViewState extends State<ReturnView> {
  late final OrderController _order;
  late final TextEditingController _dendaController;
  int? _idOrder;
  DateTime _tanggal = DateTime.now();
  List<_ReturnItem> _items = [];
  final Set<int> _selected = {};
  bool _dimuat = false;

  @override
  void initState() {
    super.initState();
    _order = AppControllers.of(context).order;
    _dendaController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_dimuat) return;
    _dimuat = true;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (widget.idOrder != null) {
      _idOrder = widget.idOrder;
    } else if (args is int) {
      _idOrder = args;
    } else if (args is Map) {
      final rawId = args['idOrder'];
      _idOrder = rawId is int ? rawId : null;
      final rawDenda = args['dendaPerJam'];
      if (rawDenda != null) _dendaController.text = rawDenda.toString();
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => _muat());
  }

  @override
  void dispose() {
    _dendaController.dispose();
    super.dispose();
  }

  Future<void> _muat() async {
    if (_idOrder != null) {
      final ok = await _order.loadOrderDetail(_idOrder!);
      final row = _order.selectedOrder;
      if (!mounted) return;
      if (!ok ||
          row == null ||
          (row['id_order'] as num?)?.toInt() != _idOrder) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _order.errorMessage ?? 'Detail pesanan tidak ditemukan',
            ),
          ),
        );
        return;
      }
      setState(() => _items = _dariOrder(row));
      return;
    }

    final ongoingOk = await _order.loadAllOrders(status: 'ongoing');
    final ongoing = List<Map<String, dynamic>>.from(_order.orders);
    final confirmedOk = await _order.loadAllOrders(status: 'confirmed');
    final confirmed = List<Map<String, dynamic>>.from(_order.orders);
    if (!mounted) return;
    final semua = [...ongoing, ...confirmed];
    setState(() {
      _items = semua.expand(_dariOrder).toList();
    });
    if (!ongoingOk || !confirmedOk) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_order.errorMessage ?? 'Gagal memuat pesanan aktif'),
        ),
      );
    }
  }

  List<_ReturnItem> _dariOrder(Map<String, dynamic> row) {
    final status = row['status']?.toString() ?? '';
    if (status != 'confirmed' && status != 'ongoing') return [];

    final user = Formatter.map(row['user']);
    final details = Formatter.rows(row['order_details']);

    return details.map((detail) {
      final katalog = Formatter.map(detail['katalog']);
      final mulai = DateTime.tryParse(
        detail['tanggal_pinjam']?.toString() ?? '',
      );
      final kembali = DateTime.tryParse(
        detail['tanggal_kembali']?.toString() ?? '',
      );
      final dendaRows = Formatter.rows(detail['denda']);
      final denda = dendaRows.fold<num>(
        0,
        (jumlah, d) => jumlah + ((d['total_denda'] as num?) ?? 0),
      );
      final tarifTersimpan = dendaRows.isEmpty
          ? null
          : ((dendaRows.first['denda_per_jam'] as num?) ??
                (((dendaRows.first['denda_per_hari'] as num?) ?? 0) / 24));
      final tarifKatalog = katalog?['denda_per_jam'] as num?;
      final tarifDefault = tarifKatalog != null && tarifKatalog > 0
          ? tarifKatalog
          : ((katalog?['price'] as num?) ?? 0) / 24;
      return _ReturnItem(
        idOrder: (row['id_order'] as num?)?.toInt() ?? 0,
        idOrderDetail: (detail['id_order_details'] as num?)?.toInt() ?? 0,
        transactionCode: row['transaction_code']?.toString() ?? '-',
        carName: katalog?['nama_mobil']?.toString() ?? '-',
        customer: user?['nama_user']?.toString() ?? '-',
        phone: user?['no_telepon_user']?.toString() ?? '-',
        startDate: Formatter.tanggalJam(mulai),
        endDate: Formatter.tanggalJam(kembali),
        price: Formatter.rupiah(katalog?['price'] as num?),
        image: katalog?['image']?.toString() ?? '',
        status: status,
        denda: denda,
        kembali: kembali,
        tarifDenda: tarifTersimpan ?? tarifDefault,
        selesai: status == 'completed',
      );
    }).toList();
  }

  void _toggle(_ReturnItem item) {
    if (item.selesai) return;
    setState(() {
      if (_selected.contains(item.idOrderDetail)) {
        _selected.remove(item.idOrderDetail);
      } else {
        _selected.add(item.idOrderDetail);
      }
    });
  }

  Future<void> _pilihWaktu() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(DateTime.now().year - 1),
      lastDate: DateTime(DateTime.now().year + 1),
    );
    if (hasil == null || !mounted) return;
    final jamAwal = TimeOfDay.fromDateTime(_tanggal);
    final jam = await showTimePicker(context: context, initialTime: jamAwal);
    if (!mounted) return;
    final pilihanJam = jam ?? jamAwal;
    setState(() {
      _tanggal = DateTime(
        hasil.year,
        hasil.month,
        hasil.day,
        pilihanJam.hour,
        pilihanJam.minute,
      );
    });
  }

  Future<void> _onReturn() async {
    final terpilih = _items
        .where((e) => _selected.contains(e.idOrderDetail))
        .toList();
    if (terpilih.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih mobil yang dikembalikan')),
      );
      return;
    }

    final ids = terpilih.map((e) => e.idOrder).toSet();
    final dendaPerJam = num.tryParse(_dendaController.text.trim());
    var sukses = 0;
    String? gagal;
    for (final id in ids) {
      final ok = await _order.completeOrder(
        id,
        tanggalKembaliAktual: _tanggal,
        dendaPerJam: dendaPerJam,
        refreshStatus: 'ongoing',
      );
      if (ok) {
        sukses++;
      } else {
        gagal = _order.errorMessage ?? 'Pengembalian gagal diproses';
        break;
      }
    }

    if (!mounted) return;
    if (sukses > 0) {
      _selected.clear();
      await _muat();
      if (!mounted) return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          sukses > 0
              ? '$sukses pengembalian diproses'
              : gagal ?? 'Pengembalian gagal diproses',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final sidePadding = width * 0.06;
    final tarifOverride = num.tryParse(_dendaController.text.trim());

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: AdminBottomBar(
        currentIndex: 1,
        onAddTap: () => showAddOptionsDialog(context),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.15,
              child: Image.asset(
                'assets/images/background.jpeg',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
              ),
            ),
          ),
          SafeArea(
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
                  child: const Text(
                    'PENGEMBALIAN',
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
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: _pilihWaktu,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0x26FFFFFF),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: const Color(0x40FFFFFF),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Aktual : ${Formatter.tanggalJam(_tanggal)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 9,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SizedBox(
                          height: 32,
                          child: TextField(
                            controller: _dendaController,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 9,
                            ),
                            decoration: const InputDecoration(
                              hintText: 'Denda /jam (opsional)',
                              hintStyle: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 9,
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(10),
                                ),
                                borderSide: BorderSide(
                                  color: Color(0x40FFFFFF),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(10),
                                ),
                                borderSide: BorderSide(
                                  color: Color(0xFF60A5FA),
                                ),
                              ),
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
                      if (_order.isLoading && _items.isEmpty) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return _items.isEmpty
                          ? const Center(
                              child: Text(
                                'Tidak ada mobil yang perlu dikembalikan',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            )
                          : ListView.separated(
                              padding: EdgeInsets.fromLTRB(
                                sidePadding,
                                8,
                                sidePadding,
                                12,
                              ),
                              itemCount: _items.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final item = _items[index];
                                return _ReturnCard(
                                  item: item,
                                  checked: _selected.contains(
                                    item.idOrderDetail,
                                  ),
                                  tanggal: _tanggal,
                                  tarifOverride: tarifOverride,
                                  onToggle: () => _toggle(item),
                                );
                              },
                            );
                    },
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(sidePadding, 4, sidePadding, 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _PillButton(
                        label: 'Cancel',
                        fill: const Color(0x33EF4444),
                        border: const Color(0xFFEF4444),
                        textColor: const Color(0xFFEF4444),
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      _PillButton(
                        label: 'Kembali',
                        fill: const Color(0x333B82F6),
                        border: const Color(0xFF3B82F6),
                        textColor: const Color(0xFF60A5FA),
                        onTap: _onReturn,
                      ),
                    ],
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

class _ReturnCard extends StatelessWidget {
  const _ReturnCard({
    required this.item,
    required this.checked,
    required this.tanggal,
    required this.tarifOverride,
    required this.onToggle,
  });

  final _ReturnItem item;
  final bool checked;
  final DateTime tanggal;
  final num? tarifOverride;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final imageWidth = MediaQuery.of(context).size.width * 0.28;
    final labelDenda = _labelDendaCard(item, tanggal, tarifOverride);
    final warnaDenda = _warnaDenda(item, tanggal);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onToggle,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0x26FFFFFF),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: checked
                ? const Color(0xFF60A5FA)
                : item.selesai
                ? const Color(0x404ADE80)
                : const Color(0x40FFFFFF),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: imageWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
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
                  const SizedBox(height: 5),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xB30F172A),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0x66FFFFFF)),
                    ),
                    child: Text(
                      labelDenda,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: warnaDenda,
                        fontSize: 7,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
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
                  _DetailLine(
                    label: 'Status',
                    value: Formatter.statusOrder(item.status),
                  ),
                  _DetailLine(label: 'Nama', value: item.customer),
                  _DetailLine(label: 'No telepon', value: item.phone),
                  _DetailLine(label: 'Tanggal sewa', value: item.startDate),
                  _DetailLine(label: 'Tanggal kembali', value: item.endDate),
                  _DetailLine(
                    label: 'Denda / jam',
                    value: Formatter.rupiah(tarifOverride ?? item.tarifDenda),
                  ),
                  const Text(
                    'Harga tidak termasuk BBM',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 8,
                    ),
                  ),
                  const SizedBox(height: 6),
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
            const SizedBox(width: 6),
            Icon(
              item.selesai
                  ? Icons.check_circle_rounded
                  : checked
                  ? Icons.check_box_rounded
                  : Icons.check_box_outline_blank_rounded,
              size: 18,
              color: item.selesai
                  ? const Color(0xFF4ADE80)
                  : AppColors.textPrimary,
            ),
          ],
        ),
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
        height: 1.5,
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.fill,
    required this.border,
    required this.textColor,
    required this.onTap,
  });

  final String label;
  final Color fill;
  final Color border;
  final Color textColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: textColor,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
