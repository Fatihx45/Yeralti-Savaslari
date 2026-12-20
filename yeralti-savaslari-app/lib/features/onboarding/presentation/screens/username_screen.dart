import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/localization/game_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/cave_scaffold.dart';
import '../../../../core/persistence/save_service.dart';
import '../../../mining/application/game_notifier.dart';
import '../../../multiplayer/presentation/screens/main_menu_screen.dart';

class UsernameScreen extends ConsumerStatefulWidget {
  const UsernameScreen({super.key});

  @override
  ConsumerState<UsernameScreen> createState() => _UsernameScreenState();
}

class _UsernameScreenState extends ConsumerState<UsernameScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  String? _errorMessage;

  final List<String> _randomNames = const [
    'mert.k',
    'madenci_61',
    'kaya47',
    'Deniz_D',
    'ferhat1907',
    'koray.maden',
    'ElifK',
    'tunc_34',
    'Burak.T',
    'selim_ozt',
  ];

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      if (mounted) setState(() {});
    });
    _pickRandomName();
  }

  void _pickRandomName() {
    final rnd = Random();
    _controller.text = _randomNames[rnd.nextInt(_randomNames.length)];
    _errorMessage = null;
    setState(() {});
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _controller.text.trim();

    if (name.isEmpty) {
      setState(
        () => _errorMessage = tx(
          deviceIsEn,
          'Lütfen bir madenci adı girin.',
          'Please enter a miner name.',
        ),
      );
      return;
    }
    if (name.length < 3) {
      setState(
        () => _errorMessage = tx(
          deviceIsEn,
          'İsim en az 3 karakter olmalıdır.',
          'Name must be at least 3 characters.',
        ),
      );
      return;
    }
    if (name.length > 16) {
      setState(
        () => _errorMessage = tx(
          deviceIsEn,
          'İsim en fazla 16 karakter olabilir.',
          'Name can be at most 16 characters.',
        ),
      );
      return;
    }

    ref.read(gameNotifierProvider.notifier).setPlayerName(name);
    final updatedPlayer = ref
        .read(gameNotifierProvider)
        .player
        .copyWith(playerName: name);
    await SaveService.savePlayer(updatedPlayer);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_onboarding', true);

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, _, _) => const MainMenuScreen(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CaveScaffold(
      showHeader: false,
      title: tx(deviceIsEn, 'Madenci kimliği', 'Miner ID'),
      icon: Icons.badge_rounded,
      bottom: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
        child: GlowButton(
          icon: Icons.play_arrow_rounded,
          label: tx(deviceIsEn, 'Oyuna başla', 'Start game'),
          onPressed: _submit,
        ),
      ),
      body: Center(
        child: LayoutBuilder(
          builder: (context, c) {
            final bool wide = c.maxWidth >= 480;
            final avatar = _buildAvatar(
              wide ? min(150.0, c.maxHeight * .58) : 96,
            );
            final form = _buildForm(compact: c.maxHeight < 340);
            return SingleChildScrollView(
              padding: const EdgeInsets.all(10),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(flex: 4, child: Center(child: avatar)),
                          const SizedBox(width: AppTheme.spaceXL),
                          Expanded(flex: 6, child: form),
                        ],
                      )
                    : Column(
                        children: [
                          avatar,
                          const SizedBox(height: AppTheme.spaceMD),
                          form,
                        ],
                      ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// Canlı önizleme: yazılan ismin baş harfi, parlayan halkalı rozet ve isim.
  Widget _buildAvatar(double size) {
    final String name = _controller.text.trim();
    final String initial = name.isEmpty
        ? '?'
        : name.characters.first.toUpperCase();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: size * 0.98,
                height: size * 0.98,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.panelBox,
                ),
              ),
              Container(
                width: size * 0.62,
                height: size * 0.62,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.lavaOrange,
                  border: Border.all(color: AppColors.steelLight, width: 3),
                ),
                child: Text(
                  initial,
                  style: AppTheme.resultTitle.copyWith(
                    fontSize: size * 0.30,
                    color: AppColors.onLava,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTheme.spaceSM),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: size * 1.6),
          child: Text(
            name.isEmpty
                ? tx(deviceIsEn, 'Adsız Madenci', 'Unnamed Miner')
                : name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.screenTitle.copyWith(fontSize: 24),
          ),
        ),
      ],
    );
  }

  Widget _rule(String text, bool ok) {
    final Color c = ok ? AppColors.neonGreen : AppColors.disabledText;
    return Padding(
      padding: const EdgeInsets.only(right: AppTheme.spaceMD),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            ok ? Icons.check_circle_rounded : Icons.circle_outlined,
            size: 15,
            color: c,
          ),
          const SizedBox(width: 5),
          Text(
            text,
            style: AppTheme.label.copyWith(
              color: c,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm({required bool compact}) {
    final int len = _controller.text.trim().length;
    return GlassPanel(
      accent: AppColors.lavaOrange,
      glow: true,
      padding: EdgeInsets.all(compact ? 10 : AppTheme.spaceLG),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tx(deviceIsEn, 'Madenci kimliğini oluştur', 'Create your miner ID'),
            style: AppTheme.screenTitle.copyWith(
              fontSize: compact ? 20 : 26,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: AppTheme.spaceXS),
          Container(
            width: 56,
            height: 3,
            decoration: BoxDecoration(
              color: AppColors.lavaOrange,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: AppTheme.spaceSM),
          Text(
            tx(
              deviceIsEn,
              'Yeraltı Savaşları dünyasında diğer madenciler seni bu isimle tanıyacak.',
              'Other miners will know you by this name in the world of Underground Wars.',
            ),
            style: AppTheme.body.copyWith(
              color: AppColors.secondaryText,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppTheme.spaceMD),

          // İsim girişi + zar
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  maxLength: 16,
                  buildCounter:
                      (
                        context, {
                        required currentLength,
                        required isFocused,
                        maxLength,
                      }) => null,
                  style: AppTheme.body.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 17,
                  ),
                  decoration: InputDecoration(
                    hintText: tx(
                      deviceIsEn,
                      'Madenci adını yaz...',
                      'Type your miner name...',
                    ),
                    hintStyle: AppTheme.body.copyWith(
                      color: AppColors.disabledText,
                    ),
                    errorText: _errorMessage,
                    errorStyle: AppTheme.label.copyWith(
                      color: AppColors.badgeRed,
                    ),
                    prefixIcon: const Icon(
                      Icons.person_rounded,
                      color: AppColors.goldText,
                      size: 20,
                    ),
                    suffixText: '${_controller.text.length}/16',
                    suffixStyle: AppTheme.label.copyWith(
                      color: AppColors.secondaryText,
                    ),
                    filled: true,
                    fillColor: Colors.black.withValues(alpha: 0.35),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spaceMD,
                      vertical: AppTheme.spaceMD + 2,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.outlineStrong,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.lavaOrange,
                        width: 1.8,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.badgeRed,
                        width: 1.2,
                      ),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.badgeRed,
                        width: 1.6,
                      ),
                    ),
                  ),
                  onChanged: (_) {
                    if (_errorMessage != null) {
                      setState(() => _errorMessage = null);
                    }
                  },
                  onSubmitted: (_) => _submit(),
                ),
              ),
              const SizedBox(width: AppTheme.spaceSM),
              Tooltip(
                message: tx(deviceIsEn, 'Rastgele İsim', 'Random name'),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _pickRandomName,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: AppColors.panelBox,
                        border: Border.all(color: AppColors.outline),
                      ),
                      child: const Icon(
                        Icons.casino_rounded,
                        color: AppColors.lavaOrange,
                        size: 26,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceSM),

          // Canlı kurallar
          Wrap(
            runSpacing: 4,
            children: [
              _rule(
                tx(deviceIsEn, '3-16 karakter', '3-16 characters'),
                len >= 3 && len <= 16,
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceMD),

          // Öneriler
          if (!compact) ...[
            Text(
              tx(deviceIsEn, 'Önerilen isimler', 'Suggested names'),
              style: AppTheme.label.copyWith(
                color: AppColors.secondaryText,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppTheme.spaceSM),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _randomNames.take(6).map((n) {
                final bool sel = _controller.text == n;
                return GestureDetector(
                  onTap: () {
                    _controller.text = n;
                    _controller.selection = TextSelection.collapsed(
                      offset: n.length,
                    );
                    setState(() => _errorMessage = null);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: sel
                          ? AppColors.lavaOrange.withValues(alpha: 0.2)
                          : AppColors.panelBox,
                      border: Border.all(
                        color: sel ? AppColors.lavaOrange : AppColors.outline,
                      ),
                    ),
                    child: Text(
                      n,
                      style: AppTheme.label.copyWith(
                        color: sel
                            ? AppColors.lavaGlow
                            : AppColors.secondaryText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}
