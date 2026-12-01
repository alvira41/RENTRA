import 'package:flutter/material.dart';
import '../../controllers/katalog_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/controllers/app_controllers.dart';
import '../widgets/mitra_mobil_card.dart';
import '../widgets/rentra_scaffold.dart';
import '../widgets/user_car_card.dart';
import 'checkout_view.dart';

class JenisMobilDetailView extends StatefulWidget {
  const JenisMobilDetailView({
    super.key,
    required this.idJenis,
    required this.namaJenis,
  });

  final int idJenis;
  final String namaJenis;

  @override
  State<JenisMobilDetailView> createState() => _JenisMobilDetailViewState();
}

class _JenisMobilDetailViewState extends State<JenisMobilDetailView> {
  late final KatalogController _katalog;
  bool _siap = false;

  @override
  void initState() {
    super.initState();
    _katalog = AppControllers.of(context).katalog;
    WidgetsBinding.instance.addPostFrameCallback((_) => _muat());
  }

  Future<void> _muat() async {
    final ok = await _katalog.loadKatalog();
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_katalog.errorMessage ?? 'Gagal memuat katalog'),
        ),
      );
    }
    setState(() => _siap = true);
  }

  List<MitraMobilData> get _mobil => _katalog.katalog
      .map((row) => MitraMobilData.fromKatalog(row))
      .where((m) => m.idJenis == widget.idJenis)
      .toList();

  void _pesan(MitraMobilData m) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CheckoutView(mobil: m)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final side = width * 0.06;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RentraBackground(
        child: SafeArea(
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
                        'User',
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
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.maybePop(context),
                      child: const Padding(
                        padding: EdgeInsets.only(right: 10),
                        child: Icon(
                          Icons.arrow_back_ios_new,
                          color: AppColors.textPrimary,
                          size: 16,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'MOBIL ${widget.namaJenis.toUpperCase()}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListenableBuilder(
                    listenable: _katalog,
                    builder: (context, _) {
                      if (!_siap) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final data = _mobil;
                      if (data.isEmpty) {
                        return const Center(
                          child: Text(
                            'Belum ada mobil untuk jenis ini',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        );
                      }
                      return RefreshIndicator(
                        onRefresh: _muat,
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: data.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final m = data[index];
                            return UserCarCard(
                              mobil: m,
                              onPesan: m.status == 'Tersedia'
                                  ? () => _pesan(m)
                                  : null,
                            );
                          },
                        ),
                      );
                    },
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
