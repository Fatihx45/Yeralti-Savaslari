import '../../../onboarding/presentation/screens/onboarding_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/cave_scaffold.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../mining/application/game_notifier.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameNotifierProvider);
    final player = gameState.player;
    final notifier = ref.read(gameNotifierProvider.notifier);
    final lang = player.languageCode;

    return CaveScaffold(
      title: AppStrings.tr('game_settings', lang: lang).toUpperCase(),
      subtitle: lang == 'en'
          ? 'Sound, notifications, language'
          : 'Ses, bildirim ve dil',
      icon: Icons.settings_rounded,
      accent: AppColors.steelLight,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(AppTheme.spaceLG),
            children: [
              GlowButton(
                minHeight: 46,
                icon: Icons.bolt_rounded,
                label: AppStrings.tr('activate_all_settings', lang: lang),
                onPressed: () {
                  notifier.activateAllSettings();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: AppColors.lavaOrange,
                      content: Text(
                        AppStrings.tr('all_settings_activated', lang: lang),
                        style: const TextStyle(
                          color: AppColors.onLava,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppTheme.spaceLG),

              // 1. Ses & Titreşim
              _buildSectionHeader(AppStrings.tr('audio_vibration', lang: lang)),
              _buildSliderTile(
                title: AppStrings.tr('sfx_volume', lang: lang),
                value: player.sfxVolume,
                onChanged: (val) {
                  notifier.updateSettings(sfxVolume: val);
                },
              ),
              _buildSliderTile(
                title: AppStrings.tr('music_volume', lang: lang),
                value: player.musicVolume,
                onChanged: (val) {
                  notifier.updateSettings(musicVolume: val);
                },
              ),
              _buildSwitchTile(
                title: AppStrings.tr('vibration', lang: lang),
                subtitle: AppStrings.tr('vibration_sub', lang: lang),
                value: player.vibrationEnabled,
                onChanged: (val) =>
                    notifier.updateSettings(vibrationEnabled: val),
              ),
              const SizedBox(height: 8),

              // 2. Bildirimler
              _buildSectionHeader(AppStrings.tr('notifications', lang: lang)),
              _buildSwitchTile(
                title: AppStrings.tr('reminder_notif', lang: lang),
                subtitle: AppStrings.tr('reminder_notif_sub', lang: lang),
                value:
                    player.notificationsEnergyFull ||
                    player.notificationsDailyQuest ||
                    player.notificationsInvites,
                onChanged: (val) => notifier.updateSettings(
                  notificationsEnergyFull: val,
                  notificationsDailyQuest: val,
                  notificationsInvites: val,
                ),
              ),
              const SizedBox(height: 8),

              // 3. Dil & Bölge
              _buildSectionHeader(AppStrings.tr('language_region', lang: lang)),
              _buildSegmentedTile(
                title: AppStrings.tr('selected_language', lang: lang),
                currentValue: player.languageCode,
                options: const ['tr', 'en'],
                labels: const ['Türkçe', 'English'],
                onSelected: (val) => notifier.setLanguage(val),
              ),
              const SizedBox(height: 8),

              GlowButton(
                minHeight: 44,
                icon: Icons.help_outline_rounded,
                label: lang == 'en' ? 'How to play' : 'Nasıl oynanır?',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        OnboardingScreen(replay: true, languageCode: lang),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // 4. Hakkında
              _buildSectionHeader(AppStrings.tr('about', lang: lang)),
              _buildInfoTile(
                AppStrings.tr('game_version', lang: lang),
                'v1.1.0 (20)',
              ),
              _buildInfoTile(
                AppStrings.tr('developer', lang: lang),
                'Ölmez Tech',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: AppTheme.spaceSM,
        top: AppTheme.spaceXS,
      ),
      child: SectionLabel(title, accent: AppColors.goldText),
    );
  }

  Widget _tile({
    required Widget child,
    Color accent = AppColors.outlineStrong,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spaceSM),
      child: GlassPanel(
        accent: accent,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: child,
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return _tile(
      accent: value ? AppColors.lavaOrange : AppColors.outlineStrong,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.body.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  subtitle,
                  style: AppTheme.label.copyWith(
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeThumbColor: Colors.white,
            activeTrackColor: AppColors.lavaOrange,
            inactiveTrackColor: AppColors.panelBox,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildSliderTile({
    required String title,
    required double value,
    required ValueChanged<double> onChanged,
  }) {
    return _tile(
      accent: AppColors.goldText,
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              title,
              style: AppTheme.body.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 5,
                activeTrackColor: AppColors.goldText,
                inactiveTrackColor: AppColors.panelBox,
                thumbColor: Colors.white,
                overlayColor: AppColors.goldText.withValues(alpha: 0.2),
              ),
              child: Slider(
                value: value,
                min: 0.0,
                max: 1.0,
                onChanged: onChanged,
              ),
            ),
          ),
          SizedBox(
            width: 44,
            child: Text(
              '%${(value * 100).round()}',
              textAlign: TextAlign.end,
              style: AppTheme.label.copyWith(
                color: AppColors.goldText,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentedTile({
    required String title,
    required String currentValue,
    required List<String> options,
    required List<String> labels,
    required ValueChanged<String> onSelected,
  }) {
    return _tile(
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTheme.body.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          ...List.generate(options.length, (idx) {
            final opt = options[idx];
            final isSel = currentValue == opt;
            return Padding(
              padding: const EdgeInsets.only(left: 8),
              child: GestureDetector(
                onTap: () => onSelected(opt),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: isSel
                        ? AppColors.goldText.withValues(alpha: 0.2)
                        : AppColors.panelBox,
                    border: Border.all(
                      color: isSel ? AppColors.goldText : AppColors.outline,
                      width: isSel ? 1.4 : 1,
                    ),
                  ),
                  child: Text(
                    labels[idx],
                    style: AppTheme.label.copyWith(
                      color: isSel
                          ? AppColors.goldText
                          : AppColors.secondaryText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildInfoTile(String title, String value) {
    return _tile(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: AppTheme.label.copyWith(color: AppColors.secondaryText),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTheme.body.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
