import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/voice_language_provider.dart';
import '../screens/voice_language_screen.dart';
import '../utils/app_theme.dart';

class VoiceLanguageButton extends StatelessWidget {
  final bool compact;

  const VoiceLanguageButton({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Consumer<VoiceLanguageProvider>(
      builder: (context, voiceProvider, child) {
        if (compact) {
          return IconButton(
            tooltip: 'Voice Explanation Language',
            icon: const Icon(Icons.record_voice_over_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const VoiceLanguageScreen(),
                ),
              );
            },
          );
        }

        return OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppTheme.primaryDark,
            side: const BorderSide(color: AppTheme.primaryLight, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          icon: const Icon(Icons.volume_up_outlined, color: AppTheme.primary),
          label: Text(
            'Voice: ${voiceProvider.displayName}',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.primaryDark,
            ),
          ),
          onPressed: () {
            VoiceLanguageScreen.showAsBottomSheet(context);
          },
        );
      },
    );
  }
}
