import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/voice_language_provider.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';

class VoiceLanguageScreen extends StatelessWidget {
  const VoiceLanguageScreen({super.key});

  static Future<void> showAsBottomSheet(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => const Padding(
        padding: EdgeInsets.only(bottom: 24),
        child: VoiceLanguageSelectionWidget(isModal: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Voice Explanation Language'),
      ),
      body: const SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: VoiceLanguageSelectionWidget(isModal: false),
        ),
      ),
    );
  }
}

class VoiceLanguageSelectionWidget extends StatelessWidget {
  final bool isModal;

  const VoiceLanguageSelectionWidget({super.key, required this.isModal});

  @override
  Widget build(BuildContext context) {
    final voiceProvider = Provider.of<VoiceLanguageProvider>(context);
    final currentLang = voiceProvider.voiceLanguage;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isModal) ...[
            Center(
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.record_voice_over_outlined, color: AppTheme.primary, size: 24),
                const SizedBox(width: 10),
                const Text(
                  'Voice Explanation Language',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],

          // Exact explanatory note required by specification
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.primaryLight.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.primaryLight, width: 1),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, color: AppTheme.primaryDark, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    isModal
                        ? 'This changes spoken explanations only. The app stays in English.'
                        : 'Only the spoken result changes. All app text and written disease details remain in English.',
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AppTheme.primaryDark,
                      height: 1.4,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Radio option: English
          _buildOptionTile(
            context: context,
            title: 'English',
            subtitle: 'Voice accent: en-US',
            flagEmoji: '🇺🇸',
            value: AppConstants.langEnglish,
            groupValue: currentLang,
            onChanged: (val) {
              if (val != null) voiceProvider.setVoiceLanguage(val);
            },
          ),
          const SizedBox(height: 10),

          // Radio option: Tamil
          _buildOptionTile(
            context: context,
            title: 'Tamil',
            subtitle: 'Voice accent: ta-IN',
            flagEmoji: '🇮🇳',
            value: AppConstants.langTamil,
            groupValue: currentLang,
            onChanged: (val) {
              if (val != null) voiceProvider.setVoiceLanguage(val);
            },
          ),
          const SizedBox(height: 10),

          // Radio option: Sinhala
          _buildOptionTile(
            context: context,
            title: 'Sinhala',
            subtitle: 'Voice accent: si-LK',
            flagEmoji: '🇱🇰',
            value: AppConstants.langSinhala,
            groupValue: currentLang,
            onChanged: (val) {
              if (val != null) voiceProvider.setVoiceLanguage(val);
            },
          ),
          const SizedBox(height: 24),

          if (isModal)
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Done', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
    );
  }

  Widget _buildOptionTile({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String flagEmoji,
    required String value,
    required String groupValue,
    required ValueChanged<String?> onChanged,
  }) {
    final isSelected = value == groupValue;

    return InkWell(
      onTap: () => onChanged(value),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryLight.withValues(alpha: 0.15) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.primary : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(flagEmoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? AppTheme.primaryDark : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppTheme.primary : Colors.grey.shade400,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.primary,
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
