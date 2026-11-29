import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:sama_budget/configs/theme.dart';
import 'package:sama_budget/utils/formatters.dart';

/// Modèle immuable représentant une tranche colorée du graphique en anneau des dépenses.
class ChartSlice {
  /// Nom de la catégorie (ex. : "Logement", "Alimentation").
  final String name;

  /// Montant dépensé dans cette catégorie en FCFA.
  final int value;

  /// Couleur associée à la tranche dans le graphique et la légende.
  final Color color;

  /// Constructeur constant d'une tranche du graphique.
  const ChartSlice({
    required this.name,
    required this.value,
    required this.color,
  });
}

/// Graphique en anneau (Donut chart) affichant la répartition des dépenses par catégorie
/// avec le montant total dépensé au centre.
class SpendingDonutChart extends StatelessWidget {
  /// Liste des tranches à dessiner autour de l'anneau.
  final List<ChartSlice> slices;

  /// Montant total des dépenses en FCFA affiché au centre de l'anneau.
  final int totalExpense;

  /// Constructeur du graphique en anneau.
  const SpendingDonutChart({
    super.key,
    required this.slices,
    required this.totalExpense,
  });

  @override
  Widget build(BuildContext context) {
    // Superposition du dessin de l'anneau (CustomPaint) et du texte centré (Stack).
    return SizedBox(
      height: 218,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Dessin vectoriel des segments de l'anneau.
          CustomPaint(
            size: const Size(204, 204),
            painter: _DonutChartPainter(
              slices: slices,
              total: totalExpense,
            ),
          ),
          // Texte au centre de l'anneau indiquant le total dépensé en FCFA.
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                formatAmountOnly(totalExpense),
                style: AppTheme.displayStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'FCFA dépensés',
                style: AppTheme.sansStyle(
                  fontSize: 10,
                  color: AppTheme.mutedForeground,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Peintre personnalisé ([CustomPainter]) traçant les arcs de cercle du graphique en anneau.
class _DonutChartPainter extends CustomPainter {
  final List<ChartSlice> slices;
  final int total;

  _DonutChartPainter({
    required this.slices,
    required this.total,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Calcul du centre et des rayons intérieur/extérieur de l'anneau.
    final center = Offset(size.width / 2, size.height / 2);
    const outerRadius = 96.0;
    const innerRadius = 72.0;
    const strokeWidth = outerRadius - innerRadius;
    const radius = (outerRadius + innerRadius) / 2;

    // Si aucune dépense n'est enregistrée, on trace un cercle gris neutre.
    if (total <= 0) {
      final emptyPaint = Paint()
        ..color = AppTheme.muted
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth;
      canvas.drawCircle(center, radius, emptyPaint);
      return;
    }

    // On conserve uniquement les catégories ayant un montant strictement positif.
    final nonEmptySlices = slices.where((s) => s.value > 0).toList();
    // Espace angulaire de séparation (6 degrés) entre deux tranches consécutives.
    final gapRadians = nonEmptySlices.length > 1 ? (6 * math.pi / 180) : 0.0;
    final totalAvailableRadians =
        (2 * math.pi) - (gapRadians * nonEmptySlices.length);

    // Départ du tracé au sommet du cercle (-90 degrés).
    double startAngle = -math.pi / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Tracé de chaque tranche proportionnellement à sa part dans le total des dépenses.
    for (final slice in nonEmptySlices) {
      final sweep = (slice.value / total) * totalAvailableRadians;
      final paint = Paint()
        ..color = slice.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(
        rect,
        startAngle + gapRadians / 2,
        math.max(sweep, 0.02),
        false,
        paint,
      );
      startAngle += sweep + gapRadians;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) {
    return oldDelegate.total != total || oldDelegate.slices != slices;
  }
}

