import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class SeverityBadge extends StatelessWidget {
  final String severity;

  const SeverityBadge({super.key, required this.severity});

  String get _label {
    switch (severity.toLowerCase().trim()) {
      case 'none':
      case 'healthy':
        return 'Healthy';
      case 'low':
        return 'Low Severity';
      case 'medium':
        return 'Medium Severity';
      case 'high':
        return 'High Severity';
      default:
        return 'Monitored';
    }
  }

  IconData get _icon {
    switch (severity.toLowerCase().trim()) {
      case 'none':
      case 'healthy':
        return Icons.check_circle_outline;
      case 'low':
        return Icons.info_outline;
      case 'medium':
        return Icons.warning_amber_rounded;
      case 'high':
        return Icons.dangerous_outlined;
      default:
        return Icons.eco_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.getSeverityColor(severity);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, color: color, size: 16),
          const SizedBox(width: 6),
          Text(
            _label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
