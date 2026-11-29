import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sama_budget/configs/theme.dart';
import 'package:sama_budget/utils/onboarding_storage.dart';

/// Données d'une étape de l'écran de bienvenue (onboarding).
class _OnboardingStepData {
  final String titleLine1;
  final String titleLine2;
  final String subtitle;

  const _OnboardingStepData({
    required this.titleLine1,
    required this.titleLine2,
    required this.subtitle,
  });
}

/// Écran de bienvenue en 3 étapes affiché lors de la première ouverture de l'application
/// avant l'écran de connexion, inspiré du design vert profond avec portefeuille 3D.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  static const List<_OnboardingStepData> _steps = [
    _OnboardingStepData(
      titleLine1: 'Votre Argent',
      titleLine2: 'Jours Meilleurs',
      subtitle:
          'Épargnez, dépensez et gérez votre budget — tout au même endroit.',
    ),
    _OnboardingStepData(
      titleLine1: 'Vos Budgets',
      titleLine2: 'Sur Mesure',
      subtitle:
          'Créez, modifiez et ajustez librement vos plafonds par catégorie selon vos besoins.',
    ),
    _OnboardingStepData(
      titleLine1: 'Vos Finances',
      titleLine2: 'Sous Contrôle',
      subtitle:
          'Suivez vos opérations en temps réel et recevez des alertes avant tout dépassement.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    await ref.read(onboardingSeenProvider.notifier).completeOnboarding();
    if (mounted) {
      context.go('/connexion');
    }
  }

  void _nextOrFinish() {
    if (_currentIndex < _steps.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finishOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final stepNumber = (_currentIndex + 1).toString().padLeft(2, '0');
    final totalNumber = _steps.length.toString().padLeft(2, '0');

    return Scaffold(
      backgroundColor: const Color(0xFF0E1C38),
      body: Stack(
        children: [
          // Fond dégradé vert forêt profond avec halos lumineux subtils.
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF142545),
                    Color(0xFF0C1931),
                    Color(0xFF081224),
                  ],
                ),
              ),
              child: CustomPaint(
                painter: _AmbientBackgroundPainter(),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(26, 18, 26, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Barre supérieure : "01 / 03", 3 segments de progression et bouton "Passer" (Skip).
                      Row(
                        children: [
                          Text(
                            '$stepNumber / $totalNumber',
                            style: AppTheme.sansStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.primaryForeground,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Row(
                              children: List.generate(_steps.length, (index) {
                                final isActive = index <= _currentIndex;
                                return Expanded(
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 250),
                                    margin: EdgeInsets.only(
                                      right: index < _steps.length - 1 ? 6 : 0,
                                    ),
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: isActive
                                          ? const Color(0xFFC8D1E2)
                                          : const Color(0xFF2B3A57),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ),
                          const SizedBox(width: 14),
                          InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: _finishOnboarding,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 4,
                              ),
                              child: Text(
                                'Passer',
                                style: AppTheme.sansStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primaryForeground,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 36),
                      // Contenu défilant en 3 slides.
                      Expanded(
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: _steps.length,
                          onPageChanged: (index) {
                            setState(() => _currentIndex = index);
                          },
                          itemBuilder: (context, index) {
                            final step = _steps[index];
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Grand titre sur deux lignes ("Votre Argent" / "Jours Meilleurs").
                                Text(
                                  step.titleLine1,
                                  style: AppTheme.displayStyle(
                                    fontSize: 40,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    height: 1.08,
                                    letterSpacing: -1.0,
                                  ),
                                ),
                                Text(
                                  step.titleLine2,
                                  style: AppTheme.displayStyle(
                                    fontSize: 40,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFFC5CEE0),
                                    height: 1.12,
                                    letterSpacing: -1.0,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                // Sous-titre explicatif clair.
                                Text(
                                  step.subtitle,
                                  style: AppTheme.sansStyle(
                                    fontSize: 14,
                                    color: const Color(0xFFD0D6E2),
                                    height: 1.5,
                                  ),
                                ),
                                const Spacer(),
                                // Illustration centrale du portefeuille vert 3D avec carte bancaire.
                                Center(
                                  child: _WalletHeroIllustration(
                                    stepIndex: index,
                                  ),
                                ),
                                const Spacer(),
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Bouton blanc principal en bas : "Commencer ->".
                      SizedBox(
                        height: 58,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF6F6F2),
                            foregroundColor: const Color(0xFF0E1729),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          onPressed: _nextOrFinish,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _currentIndex == _steps.length - 1
                                    ? 'Commencer'
                                    : 'Suivant',
                                style: AppTheme.displayStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF0E1729),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                size: 20,
                                color: Color(0xFF0E1729),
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
          ),
        ],
      ),
    );
  }
}

/// Illustration visuelle 3D du portefeuille en cuir vert avec sa carte bancaire inclinée
/// et son socle cylindrique, reproduisant fidèlement l'image fournie.
class _WalletHeroIllustration extends StatelessWidget {
  final int stepIndex;

  const _WalletHeroIllustration({required this.stepIndex});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      height: 290,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Socle circulaire 3D sous le portefeuille.
          Positioned(
            bottom: 8,
            child: Container(
              width: 220,
              height: 54,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(110),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF313F5A),
                    Color(0xFF141F35),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.45),
                    blurRadius: 24,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
            ),
          ),
          // Ombre portée du portefeuille sur le socle.
          Positioned(
            bottom: 34,
            child: Container(
              width: 140,
              height: 22,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(60),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.55),
                    blurRadius: 18,
                  ),
                ],
              ),
            ),
          ),
          // Ensemble portefeuille + carte inclinée.
          Transform.rotate(
            angle: -0.24,
            child: SizedBox(
              width: 220,
              height: 220,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  // Carte bancaire vert sauge dépassant du haut du portefeuille.
                  Positioned(
                    top: 6,
                    right: 18,
                    child: Transform.rotate(
                      angle: 0.48,
                      child: Container(
                        width: 150,
                        height: 98,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF7B879E),
                              Color(0xFF536078),
                              Color(0xFF3E495F),
                            ],
                          ),
                          border: Border.all(
                            color: const Color(0xFFB4BDCF).withValues(alpha: 0.5),
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.35),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Puce dorée et texte vertical.
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  width: 28,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(5),
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFFD9B88C),
                                        Color(0xFFB38D5D),
                                      ],
                                    ),
                                  ),
                                  child: CustomPaint(
                                    painter: _ChipLinesPainter(),
                                  ),
                                ),
                                Icon(
                                  stepIndex == 0
                                      ? Icons.contactless_rounded
                                      : stepIndex == 1
                                          ? Icons.pie_chart_rounded
                                          : Icons.trending_up_rounded,
                                  size: 18,
                                  color: Colors.white.withValues(alpha: 0.75),
                                ),
                              ],
                            ),
                            // Double cercle type Mastercard en bas à droite de la carte.
                            Align(
                              alignment: Alignment.bottomRight,
                              child: SizedBox(
                                width: 38,
                                height: 24,
                                child: Stack(
                                  children: [
                                    Positioned(
                                      left: 0,
                                      child: Container(
                                        width: 22,
                                        height: 22,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: const Color(0xFFD7BA94)
                                              .withValues(alpha: 0.85),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      right: 0,
                                      child: Container(
                                        width: 22,
                                        height: 22,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.white
                                              .withValues(alpha: 0.85),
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
                  // Pan arrière du portefeuille en cuir vert sombre.
                  Positioned(
                    bottom: 24,
                    child: Container(
                      width: 178,
                      height: 126,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        color: const Color(0xFF0A1324),
                        border: Border.all(
                          color: const Color(0xFF283652),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  // Corps avant du portefeuille en cuir vert avec surpiqûres.
                  Positioned(
                    bottom: 18,
                    child: Container(
                      width: 176,
                      height: 128,
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF22314D),
                            Color(0xFF131E33),
                            Color(0xFF0B1322),
                          ],
                        ),
                        border: Border.all(
                          color: const Color(0xFF394969),
                          width: 1.4,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.5),
                            blurRadius: 20,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: CustomPaint(
                        painter: _StitchingBorderPainter(),
                      ),
                    ),
                  ),
                  // Languette de fermeture avec bouton-pression doré à droite.
                  Positioned(
                    right: 12,
                    bottom: 58,
                    child: Container(
                      width: 64,
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF263655),
                            Color(0xFF121C30),
                          ],
                        ),
                        border: Border.all(
                          color: const Color(0xFF3F5070),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.4),
                            blurRadius: 8,
                            offset: const Offset(-2, 4),
                          ),
                        ],
                      ),
                      alignment: Alignment.centerLeft,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const RadialGradient(
                            colors: [
                              Color(0xFFF3D7AE),
                              Color(0xFFB7905E),
                              Color(0xFF7D5D34),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.45),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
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
}

/// Peintre dessinant les courbes et reflets lumineux d'arrière-plan de l'écran de bienvenue.
class _AmbientBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF384C72).withValues(alpha: 0.35),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.85, size.height * 0.62),
          radius: size.width * 0.75,
        ),
      );
    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.62),
      size.width * 0.75,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Peintre dessinant les surpiqûres du portefeuille en cuir.
class _StitchingBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(16),
    );
    final path = Path()..addRRect(rect);
    final paint = Paint()
      ..color = const Color(0xFF566789).withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      const dashWidth = 5.0;
      const dashSpace = 4.0;
      while (distance < metric.length) {
        final next = math.min(distance + dashWidth, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Peintre dessinant les traits de la puce de la carte bancaire.
class _ChipLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF7D5C34).withValues(alpha: 0.55)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(0, size.height * 0.5),
      Offset(size.width, size.height * 0.5),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 0.35, 0),
      Offset(size.width * 0.35, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 0.65, 0),
      Offset(size.width * 0.65, size.height),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

