import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../widgets/rentra_logo.dart';

class LandingView extends StatefulWidget {
  const LandingView({super.key});

  @override
  State<LandingView> createState() => _LandingViewState();
}

class _LandingViewState extends State<LandingView>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _morph;
  late final Animation<double> _keluar;
  bool _berjalan = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _morph = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.22, curve: Curves.easeOut),
    );
    _keluar = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.18, 1.0, curve: Curves.easeInCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _drive() {
    if (_berjalan) return;
    setState(() => _berjalan = true);
    _controller.forward(from: 0).then((_) {
      if (!mounted) return;
      Navigator.of(context).pushNamed(AppRoutes.login).then((_) {
        if (!mounted) return;
        _controller.reset();
        setState(() => _berjalan = false);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.35,
              child: Image.asset(
                'assets/images/background.jpeg',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.background.withValues(alpha: 0.6),
                    AppColors.background.withValues(alpha: 0.2),
                    AppColors.background.withValues(alpha: 0.8),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                SizedBox(height: size.height * 0.08),
                RentraLogo(width: size.width * 0.6),
                const SizedBox(height: 4),
                const Text(
                  'DRIVE YOUR JOURNEY',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    letterSpacing: 3,
                  ),
                ),
                const Spacer(),
                Center(
                  child: SizedBox(
                    height: 44,
                    child: ElevatedButton(
                      onPressed: _drive,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.textPrimary,
                        foregroundColor: AppColors.buttonText,
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            "Let's Drive",
                            style: TextStyle(fontSize: 14),
                          ),
                          const SizedBox(width: 10),
                          AnimatedBuilder(
                            animation: _controller,
                            builder: (context, _) => SizedBox(
                              width: 18,
                              height: 18,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Opacity(
                                    opacity: 1 - _morph.value,
                                    child: const Icon(
                                      Icons.arrow_forward,
                                      size: 18,
                                    ),
                                  ),
                                  Opacity(
                                    opacity: _morph.value,
                                    child: Transform.scale(
                                      scale: 0.8 + 0.2 * _morph.value,
                                      child: const Icon(
                                        Icons.directions_car,
                                        size: 18,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.bottomRight,
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, _) => Transform.translate(
                        offset: Offset(
                          24 - _keluar.value * size.width * 1.3,
                          0,
                        ),
                        child: Image.asset(
                          'assets/images/car1.png',
                          width: size.width * 0.85,
                          fit: BoxFit.contain,
                          alignment: Alignment.bottomRight,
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
  }
}
