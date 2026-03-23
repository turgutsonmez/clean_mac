import 'package:flutter/material.dart';
import 'package:clean_mac/core/l10n/app_localizations.dart';
import 'package:clean_mac/core/theme/app_theme.dart';

class RiskBadge extends StatelessWidget {
  final String riskLevel;

  const RiskBadge({super.key, required this.riskLevel});

  String get _label {
    switch (riskLevel) {
      case 'safe':
        return tr('risk_safe');
      case 'moderate':
        return tr('risk_moderate');
      case 'caution':
        return tr('risk_caution');
      default:
        return tr('risk_safe');
    }
  }

  IconData get _icon {
    switch (riskLevel) {
      case 'safe':
        return Icons.check_circle_rounded;
      case 'moderate':
        return Icons.warning_amber_rounded;
      case 'caution':
        return Icons.error_rounded;
      default:
        return Icons.check_circle_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.getRiskColor(context, riskLevel);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withValues(alpha: 0.25),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            _label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
