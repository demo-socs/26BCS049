abstract final class AppFormatters {
  static String currency(double? value, {String symbol = '₹'}) {
    if (value == null) return 'N/A';
    return '$symbol${value.toStringAsFixed(value >= 100 ? 0 : 2)}';
  }

  static String percent(double? value, {bool estimated = false}) {
    if (value == null) return 'N/A';
    final formatted = '${value.toStringAsFixed(1)}%';
    return estimated ? '~$formatted' : formatted;
  }

  static String weightKg(double? kg) {
    if (kg == null || kg <= 0) return 'N/A';
    if (kg < 1) return '${(kg * 1000).round()} g';
    final text = kg == kg.roundToDouble()
        ? kg.toInt().toString()
        : kg.toStringAsFixed(2);
    return '$text kg';
  }

  static String shortDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
