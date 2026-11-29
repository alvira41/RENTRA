import 'package:flutter/material.dart';

/// Logo RENTRA yang sudah memotong padding transparan pada aset.
///
/// `logo.png` berukuran 500x500, tetapi isinya hanya di Y 212..288.
/// Dengan [BoxFit.fitWidth], gambar dirender `width x width` di dalam box
/// setinggi `76 * skala`. `Alignment.center` otomatis memotong bagian tengah
/// itulah, jadi padding transparan atas/bawah tidak mendorong teks turun.
class RentraLogo extends StatelessWidget {
  const RentraLogo({super.key, required this.width});

  /// Lebar logo yang terlihat di layar.
  final double width;

  static const _ukuranAsli = 500.0;
  static const _isiTinggi = 76.0;

  @override
  Widget build(BuildContext context) {
    final skala = width / _ukuranAsli;

    return SizedBox(
      width: width,
      height: _isiTinggi * skala,
      child: DecoratedBox(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/logo.png'),
            fit: BoxFit.fitWidth,
            alignment: Alignment.center,
          ),
        ),
      ),
    );
  }
}
