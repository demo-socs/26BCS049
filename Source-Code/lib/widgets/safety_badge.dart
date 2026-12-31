import 'package:material_ui/material_ui.dart';

import '../models/ingredient_flag.dart';
import '../models/scan_record.dart';
import '../theme/app_theme.dart';

class SafetyBadge extends StatelessWidget {
  const SafetyBadge({
    super.key,
    required this.label,
    required this.color,
    required this.icon,
    this.compact = false,
  });

  factory SafetyBadge.forVerdict(
    SuitabilityVerdict verdict, {
    bool compact = false,
  }) {
    return switch (verdict) {
      SuitabilityVerdict.suitable => SafetyBadge(
          label: verdict.label,
          color: AppTheme.safeColor,
          icon: Icons.check_circle_outline,
          compact: compact,
        ),
      SuitabilityVerdict.caution => SafetyBadge(
          label: verdict.label,
          color: AppTheme.cautionColor,
          icon: Icons.warning_amber_rounded,
          compact: compact,
        ),
      SuitabilityVerdict.notRecommended => SafetyBadge(
          label: verdict.label,
          color: AppTheme.avoidColor,
          icon: Icons.error_outline,
          compact: compact,
        ),
      SuitabilityVerdict.unsafe => SafetyBadge(
          label: verdict.label,
          color: AppTheme.toxicColor,
          icon: Icons.dangerous_outlined,
          compact: compact,
        ),
      SuitabilityVerdict.unknown => SafetyBadge(
          label: verdict.label,
          color: AppTheme.infoColor,
          icon: Icons.help_outline,
          compact: compact,
        ),
    };
  }

  factory SafetyBadge.forSeverity(
    WarningSeverity severity, {
    String? labelOverride,
    bool compact = true,
  }) {
    final (color, icon) = switch (severity) {
      WarningSeverity.critical => (AppTheme.toxicColor, Icons.dangerous_outlined),
      WarningSeverity.high => (AppTheme.avoidColor, Icons.error_outline),
      WarningSeverity.medium => (AppTheme.cautionColor, Icons.warning_amber_rounded),
      WarningSeverity.low => (AppTheme.cautionColor, Icons.info_outline),
      WarningSeverity.info => (AppTheme.infoColor, Icons.info_outline),
    };
    return SafetyBadge(
      label: labelOverride ?? severity.label,
      color: color,
      icon: icon,
      compact: compact,
    );
  }

  final String label;
  final Color color;
  final IconData icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 14 : 16, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: compact ? 12 : 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
