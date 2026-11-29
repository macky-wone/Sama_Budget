import 'package:flutter/material.dart';
import 'package:sama_budget/widgets/glass_container.dart';
import 'package:sama_budget/configs/theme.dart';
import 'package:sama_budget/utils/formatters.dart';

/// Carte principale de l'écran d'accueil affichant le solde disponible,
/// le total des revenus et le total des dépenses, avec un bouton pour masquer les montants.
class BalanceCard extends StatefulWidget {
  /// Solde disponible en FCFA.
  final int balance;

  /// Total des revenus du mois en FCFA.
  final int income;

  /// Total des dépenses du mois en FCFA.
  final int expense;

  /// Constructeur de la carte de solde.
  const BalanceCard({
    super.key,
    required this.balance,
    required this.income,
    required this.expense,
  });

  @override
  State<BalanceCard> createState() => _BalanceCardState();
}

class _BalanceCardState extends State<BalanceCard> {
  /// Variable d'état contrôlant l'affichage ou le masquage des montants ("•• •••").
  bool _visible = true;

  @override
  Widget build(BuildContext context) {
    // Couleur semi-transparente utilisée pour les lignes de séparation internes.
    final dividerColor = AppTheme.secondary.withValues(alpha: 0.19);

    // Carte principale sur fond vert sapin avec ombre portée flottante.
    return GlassContainer(
      hero: true,
      radius: 24,
      padding: const EdgeInsets.fromLTRB(22, 19, 22, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Ligne supérieure : libellé "Solde disponible", bouton œil et icône graphique.
          Row(
            children: [
              Text(
                'Solde disponible',
                style: AppTheme.sansStyle(
                  fontSize: 12,
                  color: AppTheme.heroText,
                ),
              ),
              const SizedBox(width: 8),
              // Bouton permettant de masquer ou d'afficher les montants financiers.
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() => _visible = !_visible),
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: Icon(
                    _visible
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 17,
                    color: AppTheme.heroText,
                  ),
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.bar_chart_rounded,
                size: 20,
                color: AppTheme.secondary,
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Affichage du montant principal du solde suivi de la devise FCFA.
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  _visible ? formatAmountOnly(widget.balance) : '•• •••',
                  style: AppTheme.displayStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryForeground,
                    height: 1.12,
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Text(
                'FCFA',
                style: AppTheme.sansStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.heroText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Sous-titre rassurant accompagné d'une puce ronde vert tendre.
          Row(
            children: [
              Container(
                width: 5,
                height: 5,
                decoration: const BoxDecoration(
                  color: AppTheme.secondary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'Un mois à votre rythme.',
                style: AppTheme.sansStyle(
                  fontSize: 10,
                  color: AppTheme.heroText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Partie inférieure divisée en deux colonnes : Revenus à gauche, Dépenses à droite.
          Container(
            padding: const EdgeInsets.only(top: 18),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: dividerColor)),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: _BalanceDetailColumn(
                      label: 'Revenus',
                      icon: Icons.south_west_rounded,
                      amountText: _visible
                          ? '+${formatAmountOnly(widget.income)}'
                          : '•••',
                    ),
                  ),
                  // Trait vertical séparant les revenus et les dépenses.
                  Container(
                    width: 1,
                    color: dividerColor,
                    margin: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  Expanded(
                    child: _BalanceDetailColumn(
                      label: 'Dépenses',
                      icon: Icons.north_east_rounded,
                      amountText: _visible
                          ? '−${formatAmountOnly(widget.expense)}'
                          : '•••',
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

/// Sous-widget privé affichant une colonne de détail (Revenus ou Dépenses) dans [BalanceCard].
class _BalanceDetailColumn extends StatelessWidget {
  /// Intitulé de la colonne ("Revenus" ou "Dépenses").
  final String label;

  /// Flèche directionnelle illustrant l'entrée ou la sortie d'argent.
  final IconData icon;

  /// Montant déjà formaté (ou masqué par des points).
  final String amountText;

  const _BalanceDetailColumn({
    required this.label,
    required this.icon,
    required this.amountText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Ligne icône + libellé ("Revenus" / "Dépenses").
        Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: AppTheme.secondary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 13,
                color: AppTheme.heroText,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTheme.sansStyle(
                fontSize: 10,
                color: AppTheme.heroText,
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        // Ligne montant + unité FCFA.
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Flexible(
              child: Text(
                amountText,
                style: AppTheme.displayStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryForeground,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              'FCFA',
              style: AppTheme.sansStyle(
                fontSize: 9,
                color: AppTheme.heroText,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

