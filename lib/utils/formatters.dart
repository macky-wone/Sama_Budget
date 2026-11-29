/// Formate un montant numérique en FCFA avec un espace entre les milliers et sans décimales.
/// Exemple : `65000` devient `"65 000 FCFA"`.
String formatMoney(num value) {
  // On arrondit la valeur à l'entier le plus proche.
  final rounded = value.round();
  // On mémorise si le montant est négatif pour placer le signe au début.
  final isNegative = rounded < 0;
  // On convertit la valeur absolue en chaîne de chiffres.
  final digits = rounded.abs().toString();
  final buffer = StringBuffer();

  // On parcourt chaque chiffre en insérant un espace tous les 3 caractères en partant de la droite.
  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write(' ');
    }
    buffer.write(digits[i]);
  }

  // On reconstitue le nombre avec son signe éventuel et l'unité monétaire FCFA.
  final formattedNumber = isNegative ? '-$buffer' : buffer.toString();
  return '$formattedNumber FCFA';
}

/// Formate un montant numérique avec séparateur de milliers mais sans le suffixe `" FCFA"`.
/// Utile lorsque l'unité FCFA est affichée dans un widget de texte séparé.
String formatAmountOnly(num value) {
  return formatMoney(value).replaceAll(' FCFA', '');
}

/// Formate la date d'une opération par rapport à la date du jour ([DateTime.now]) :
/// - Même jour qu'aujourd'hui : `"Aujourd’hui"`
/// - Veille d'aujourd'hui : `"Hier"`
/// - Autre jour : jour et mois abrégé en français (ex. : `"14 nov."`).
String formatOperationDate(DateTime date) {
  // On récupère la date actuelle sans les heures pour comparer uniquement les jours calendaires.
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  final target = DateTime(date.year, date.month, date.day);

  // Comparaison avec aujourd'hui et hier.
  if (target == today) {
    return 'Aujourd’hui';
  }
  if (target == yesterday) {
    return 'Hier';
  }

  // Liste des abréviations françaises des 12 mois de l'année.
  const monthsShort = [
    'janv.',
    'févr.',
    'mars',
    'avr.',
    'mai',
    'juin',
    'juil.',
    'août',
    'sept.',
    'oct.',
    'nov.',
    'déc.',
  ];

  // Sélection du mois correspondant (1 à 12) et assemblage avec le numéro du jour.
  final monthIndex = date.month;
  final monthName =
      (monthIndex >= 1 && monthIndex <= 12) ? monthsShort[monthIndex - 1] : '';
  return '${date.day} $monthName';
}

