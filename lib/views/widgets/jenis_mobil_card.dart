import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Kartu jenis mobil, mengikuti gaya kartu mobil yang sudah ada.
class JenisMobilCard extends StatelessWidget {
  final String nama;
  final String kategori;
  final List<Map<String, dynamic>> mobil;
  final VoidCallback? onTap;
  final Widget? actions;

  const JenisMobilCard({
    super.key,
    required this.nama,
    required this.kategori,
    required this.mobil,
    this.onTap,
    this.actions,
  });

  int get _jumlah => mobil.length;

  int get _tersedia => _jumlah;

  int get _disewa => 0;

  Widget _baris(String label, String value) {
    final teks = value.trim();
    if (teks.isEmpty || teks == '-') return const SizedBox.shrink();
    return Text(
      '$label : $teks',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 9,
        height: 1.4,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0x26FFFFFF),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0x40FFFFFF)),
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 64,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0x14FFFFFF),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0x4DFFFFFF)),
                  ),
                  child: const Icon(
                    Icons.directions_car_filled_rounded,
                    color: AppColors.textPrimary,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      _baris('Kategori', kategori),
                      _baris(
                        'Jumlah Mobil',
                        _jumlah == 0 ? 'Belum ada' : '$_jumlah unit',
                      ),
                      _baris('Tersedia', '$_tersedia unit'),
                      _baris('Disewa', '$_disewa unit'),
                    ],
                  ),
                ),
                if (onTap != null && actions == null)
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textPrimary,
                    size: 20,
                  ),
              ],
            ),
            if (actions != null) ...[const SizedBox(height: 8), actions!],
          ],
        ),
      ),
    );
  }
}
