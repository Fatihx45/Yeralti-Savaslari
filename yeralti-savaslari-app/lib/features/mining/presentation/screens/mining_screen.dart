import '../../domain/models/tool_model.dart';
import '../../../../core/game_art/equipment_art.dart';

import '../../../../core/localization/game_messages.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/forge_components.dart';
import '../../../../core/localization/app_strings.dart';
import '../../application/game_notifier.dart';
import '../widgets/hud_bar.dart';
import '../widgets/inventory_dialog.dart';
import '../widgets/mining_grid_view.dart';
import '../widgets/directional_pad.dart';
import '../widgets/bottom_progress_bar.dart';
import '../widgets/boss_health_bar.dart';
import '../widgets/mining_toast_badge.dart';

import '../../../tutorial/tutorial_overlay.dart';

import 'package:derin_kazi/features/battle_royale/presentation/widgets/player_scoreboard_panel.dart';
import 'package:derin_kazi/features/battle_royale/presentation/widgets/inventory_slot_bar.dart';
import 'package:derin_kazi/features/battle_royale/presentation/widgets/countdown_overlay.dart';
import 'package:derin_kazi/features/battle_royale/presentation/widgets/battle_result_dialog.dart';
import 'package:derin_kazi/features/multiplayer/presentation/widgets/reaction_bar.dart';
import 'package:derin_kazi/features/ai_team/application/ai_team_engine.dart';
import '../../../../core/ads/ad_service.dart';
import '../../../../core/audio/audio_service.dart';

class MiningScreen extends ConsumerStatefulWidget {
  const MiningScreen({super.key});

  @override
  ConsumerState<MiningScreen> createState() => _MiningScreenState();
}

class _MiningScreenState extends ConsumerState<MiningScreen> {
  Timer? _botLoopTimer;

  @override
  void initState() {
    super.initState();
    // Mağara Arka Plan Müziğini Başlat
    _updateMusic(ref.read(gameNotifierProvider));

    // Sistem Madenci Botları Kazı Döngüsü (Canlı Yapay Zeka Adımları)
    _botLoopTimer = Timer.periodic(const Duration(milliseconds: 750), (timer) {
      if (!mounted) return;
      final grid = ref.read(gameNotifierProvider).grid;
      if (grid.otherPlayers.isNotEmpty) {
        ref.read(aiTeamNotifierProvider.notifier).performAiTurn(grid, (
          pos,
          damage,
          minerId,
        ) {
          ref
              .read(gameNotifierProvider.notifier)
              .botDigTile(pos, damage, minerId);
        });
      }
    });
  }

  @override
  void dispose() {
    _botLoopTimer?.cancel();

    AudioService().startBgm(scene: "menu");
    super.dispose();
  }

  void _updateMusic(GameState state) {
    final scene = state.gameMode == GameMode.battleRoyale
        ? (state.battlePhase.isDeathmatch ? "deathmatch" : "arena")
        : state.grid.enemies.any((enemy) => enemy.isBoss && enemy.isAlive)
        ? "boss"
        : state.grid.otherPlayers.isNotEmpty
        ? "team"
        : "mine";
    AudioService().startBgm(
      scene: scene,
      biome: ((state.grid.stage - 1) ~/ 50 + 1).clamp(1, 10),
    );
  }

  void _onGameStateChanged(GameState? previous, GameState next) {
    if (previous != null) {
      _updateMusic(next);
      if (next.player.hp < previous.player.hp) AudioService().playHurt();
      if (next.battlePhase.isCountdown &&
          next.battlePhase.countdownSeconds !=
              previous.battlePhase.countdownSeconds) {
        AudioService().cue("countdown");
      }
      if (next.battlePhase.isScavenge && previous.battlePhase.isCountdown) {
        AudioService().cue("go");
      }
      final oldBoss = previous.grid.enemies.any((e) => e.isBoss && e.isAlive);
      final newBoss = next.grid.enemies.any((e) => e.isBoss && e.isAlive);
      if (oldBoss && !newBoss && previous.grid.stage == next.grid.stage) {
        AudioService().cue("boss_clear");
      }
      if (!oldBoss && newBoss) AudioService().cue("boss");
    }
    // 1. Battle Royale Oyun Sonu Dialog'u (Sadece BR Modunda)
    if (next.gameMode == GameMode.battleRoyale &&
        next.battlePhase.isFinished &&
        previous?.battlePhase.isFinished != true) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => BattleResultDialog(
          winnerName: next.battlePhase.winnerName,
          isDraw: next.battlePhase.isDraw,
          onPlayAgain: () {
            Navigator.pop(ctx);
            ref.read(gameNotifierProvider.notifier).startBattleRoyaleMatch();
          },
          onMainMenu: () {
            Navigator.pop(ctx);
            Navigator.pop(context);
          },
        ),
      );
    }
  }

  Widget _buildBagButton(BuildContext context, String lang) {
    return Material(
      color: const Color(0x80121620),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: () => InventoryDialog.showInventoryDialog(context),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.outlineStrong, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.backpack_rounded,
                size: 16,
                color: AppColors.primaryText,
              ),
              const SizedBox(width: 4),
              Text(
                AppStrings.tr('bag', lang: lang),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<GameState>(gameNotifierProvider, _onGameStateChanged);

    final gameState = ref.watch(gameNotifierProvider);

    final grid = gameState.grid;
    final team = grid.otherPlayers.isNotEmpty;
    final pad = MediaQuery.paddingOf(context);
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const RepaintBoundary(child: MiningGridView()),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, box) {
                final w = box.maxWidth, h = box.maxHeight;
                final cw = (w + pad.horizontal) / grid.columns;
                final ch = (h + pad.vertical) / grid.rows;
                final focus = [grid.playerPosition, grid.targetCellPosition]
                    .map(
                      (p) => Rect.fromLTWH(
                        p.col * cw - pad.left,
                        p.row * ch - pad.top,
                        cw,
                        ch,
                      ),
                    )
                    .toList();
                // Keep hit targets fixed during a held gesture. Only fade the artwork.
                Widget overlay(Rect area, Widget child) => AnimatedOpacity(
                  duration: Duration(milliseconds: reduced ? 0 : 90),
                  opacity: focus.any(area.overlaps) ? 0.23 : 1,
                  child: child,
                );
                // Allow 8 logical pixels between the meters and either thumb control.
                final middle = (w - 332).clamp(0.0, 324.0);
                final meterLeft = ((w - middle) / 2)
                    .clamp(0.0, (w - 184 - middle).clamp(0.0, w))
                    .toDouble();
                final noticeWidth = (w - 304).clamp(0.0, 510.0);
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: overlay(
                        Rect.fromLTWH(0, 0, w, 44),
                        const HudBar(),
                      ),
                    ),
                    Positioned(
                      top: 46,
                      left: (w - noticeWidth) / 2,
                      width: noticeWidth,
                      child: overlay(
                        Rect.fromLTWH(
                          (w - noticeWidth) / 2,
                          46,
                          noticeWidth,
                          112,
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TutorialBanner(lang: gameState.player.languageCode),
                            const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: SizedBox(
                                width: 370,
                                child: BossHealthBar(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (team || gameState.gameMode == GameMode.battleRoyale)
                      Positioned(
                        top: 48,
                        bottom: 148,
                        left: 8,
                        width: 132,
                        child: overlay(
                          Rect.fromLTWH(8, 48, 132, h - 196),
                          const SingleChildScrollView(
                            child: PlayerScoreboardPanel(),
                          ),
                        ),
                      ),
                    Positioned(
                      top: 48,
                      right: 8,
                      width: 144,
                      bottom: 146,
                      child: overlay(
                        Rect.fromLTWH(w - 152, 48, 144, h - 194),
                        SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              if (team) const ReactionBar(),
                              IgnorePointer(
                                child: MiningToastBadge(
                                  message: gameState.lastMessage == null
                                      ? null
                                      : localizeGameMessage(
                                          gameState.lastMessage!,
                                          gameState.player.languageCode == 'en',
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 10,
                      left: 12,
                      child: overlay(
                        Rect.fromLTWH(12, h - 138, 128, 128),
                        const DirectionalPad(),
                      ),
                    ),
                    Positioned(
                      bottom: 10,
                      right: 12,
                      child: overlay(
                        Rect.fromLTWH(w - 176, h - 140, 164, 130),
                        // Alt: Çanta, Ateş, KAZ
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Çanta Butonu (ikincil stil)
                            _buildBagButton(
                              context,
                              gameState.player.languageCode,
                            ),
                            const SizedBox(height: 8),
                            const Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                _TurboShootButton(),
                                SizedBox(width: 6),
                                _TurboDigButton(),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 8,
                      left: meterLeft,
                      width: middle,
                      child: overlay(
                        Rect.fromLTWH(meterLeft, h - 94, middle, 94),
                        const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox(
                            width: 324,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                BottomProgressBar(),
                                InventorySlotBar(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          // MODAL OVERLAY KATMANLARI
          if (gameState.gameMode == GameMode.battleRoyale)
            const CountdownOverlay(),

          if (gameState.showStageCompleteDialog)
            _buildStageCompleteOverlay(context, ref, gameState),

          if (gameState.pendingLootMessage != null)
            _buildLootFoundOverlay(context, ref, gameState),

          if (!gameState.player.isAlive)
            _buildPlayerDeathOverlay(context, ref, gameState),
        ],
      ),
    );
  }

  Widget _buildPlayerDeathOverlay(
    BuildContext context,
    WidgetRef ref,
    GameState gameState,
  ) {
    final bool isEn = gameState.player.languageCode == 'en';
    return Container(
      color: Colors.black.withValues(alpha: 0.72),
      child: Center(
        child: ForgeDialog(
          accentColor: AppColors.badgeRed,
          title: isEn ? 'You fell in the mine' : 'Madende yenildin',
          icon: Icons.dangerous_rounded,
          content: Text(
            isEn
                ? 'Your health reached zero. Watch a short rewarded ad to revive once, or restart this stage.'
                : 'Canın tükendi. Kısa bir ödüllü reklam izleyerek bir kez canlanabilir ya da bölüme yeniden başlayabilirsin.',
            style: AppTheme.body.copyWith(
              color: AppColors.secondaryText,
              height: 1.4,
            ),
          ),
          actions: [
            ForgeSecondaryButton(
              label: isEn ? 'Restart Stage' : 'Tekrar İn',
              icon: Icons.refresh_rounded,
              minHeight: 42,
              onPressed: () {
                ref
                    .read(gameNotifierProvider.notifier)
                    .restartStageAfterDeath();
              },
            ),
            ForgePrimaryButton(
              label: isEn ? 'Revive (Ad)' : 'Canlan (Reklam)',
              icon: Icons.play_circle_outline_rounded,
              expand: false,
              minHeight: 42,
              onPressed: () {
                AdService.instance.showRewardedAd(
                  placement: 'revive_in_mine',
                  onRewarded: () {
                    ref.read(gameNotifierProvider.notifier).reviveAfterDeath();
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStageCompleteOverlay(
    BuildContext context,
    WidgetRef ref,
    GameState state,
  ) {
    final lang = state.player.languageCode;
    final isEn = lang == 'en';

    return Container(
      color: Colors.black.withValues(alpha: 0.72),
      child: Center(
        child: ForgeDialog(
          accentColor: AppColors.lavaOrange,
          title: AppStrings.tr('stage_completed', lang: lang),
          icon: Icons.emoji_events_rounded,
          content: Text(
            isEn
                ? 'All monsters defeated!\nProceed to Stage ${state.grid.stage + 1}?'
                : 'Tüm düşmanlar ve canavarlar alt edildi!\nBölüm ${state.grid.stage + 1}\'e geçmek istiyor musunuz?',
            style: AppTheme.body.copyWith(
              color: AppColors.secondaryText,
              height: 1.4,
            ),
          ),
          actions: [
            ForgeSecondaryButton(
              label: isEn ? 'Stay Here' : 'Burada Kal',
              icon: Icons.close_rounded,
              minHeight: 42,
              onPressed: () {
                ref.read(gameNotifierProvider.notifier).declineStageAdvance();
              },
            ),
            ForgePrimaryButton(
              label: isEn ? 'Proceed' : 'Devam Et',
              icon: Icons.arrow_forward_rounded,
              expand: false,
              minHeight: 42,
              onPressed: () {
                AdService.instance.showInterstitialAd(
                  onDismissed: () {
                    ref
                        .read(gameNotifierProvider.notifier)
                        .advanceStageConfirmed();
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLootFoundOverlay(
    BuildContext context,
    WidgetRef ref,
    GameState state,
  ) {
    final lang = state.player.languageCode;
    final isEn = lang == 'en';

    return Container(
      color: Colors.black.withValues(alpha: 0.72),
      child: Center(
        child: ForgeDialog(
          accentColor: AppColors.lavaOrange,
          title: localizeGameMessage(
            state.pendingLootName ?? AppStrings.tr('item_found', lang: lang),
            isEn,
          ),
          icon: Icons.inventory_2_rounded,
          content: Text(
            localizeGameMessage(
              state.pendingLootMessage ??
                  AppStrings.tr('item_found_sub', lang: lang),
              isEn,
            ),
            style: AppTheme.body.copyWith(
              color: AppColors.secondaryText,
              height: 1.4,
            ),
          ),
          actions: [
            ForgeSecondaryButton(
              label: AppStrings.tr('leave', lang: lang),
              icon: Icons.close_rounded,
              minHeight: 42,
              onPressed: () {
                ref.read(gameNotifierProvider.notifier).declineLoot();
              },
            ),
            ForgePrimaryButton(
              label: AppStrings.tr('take_it', lang: lang),
              icon: Icons.check_rounded,
              expand: false,
              minHeight: 42,
              onPressed: () {
                ref.read(gameNotifierProvider.notifier).acceptLoot();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TurboDigButton extends ConsumerStatefulWidget {
  const _TurboDigButton();

  @override
  ConsumerState<_TurboDigButton> createState() => _TurboDigButtonState();
}

class _TurboDigButtonState extends ConsumerState<_TurboDigButton> {
  Timer? _initialDelayTimer;
  Timer? _rapidRepeatTimer;

  @override
  void dispose() {
    _stopAction();
    super.dispose();
  }

  void _startAction() {
    _stopAction();
    // İlk basışta anında kaz/vur
    ref.read(gameNotifierProvider.notifier).digTargetTile();

    // 140ms sonra seri tekrar (her 80ms'de bir)
    _initialDelayTimer = Timer(const Duration(milliseconds: 140), () {
      _rapidRepeatTimer = Timer.periodic(const Duration(milliseconds: 80), (_) {
        ref.read(gameNotifierProvider.notifier).digTargetTile();
      });
    });
  }

  void _stopAction() {
    _initialDelayTimer?.cancel();
    _initialDelayTimer = null;
    _rapidRepeatTimer?.cancel();
    _rapidRepeatTimer = null;
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _startAction(),
      onPointerUp: (_) => _stopAction(),
      onPointerCancel: (_) => _stopAction(),
      child: _PressFace(
        child: Container(
          width: 82,
          height: 82,
          decoration: BoxDecoration(
            color: const Color(0x753f2408),
            borderRadius: BorderRadius.circular(42),
            border: Border.all(color: AppColors.goldText, width: 2.2),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              EquipmentArt(
                ref.watch(
                      gameNotifierProvider.select((s) => s.player.activeTool),
                    ) ??
                    ToolType.pickaxe,
                size: 32,
              ),
              const SizedBox(height: 2),
              Text(
                AppStrings.tr(
                  'dig_hit',
                  lang: ref.watch(
                    gameNotifierProvider.select((s) => s.player.languageCode),
                  ),
                ),
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                  color: AppColors.goldText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TurboShootButton extends ConsumerStatefulWidget {
  const _TurboShootButton();

  @override
  ConsumerState<_TurboShootButton> createState() => _TurboShootButtonState();
}

class _TurboShootButtonState extends ConsumerState<_TurboShootButton> {
  Timer? _initialDelayTimer;
  Timer? _rapidRepeatTimer;

  @override
  void dispose() {
    _stopAction();
    super.dispose();
  }

  void _startAction() {
    _stopAction();
    // İlk basışta anında ateş et
    ref.read(gameNotifierProvider.notifier).fireWeapon();

    // 160ms sonra seri tekrar
    _initialDelayTimer = Timer(const Duration(milliseconds: 160), () {
      _rapidRepeatTimer = Timer.periodic(const Duration(milliseconds: 100), (
        _,
      ) {
        ref.read(gameNotifierProvider.notifier).fireWeapon();
      });
    });
  }

  void _stopAction() {
    _initialDelayTimer?.cancel();
    _initialDelayTimer = null;
    _rapidRepeatTimer?.cancel();
    _rapidRepeatTimer = null;
  }

  @override
  Widget build(BuildContext context) {
    final player = ref.watch(gameNotifierProvider.select((s) => s.player));
    final hasAmmo = player.currentAmmo > 0;
    final lang = player.languageCode;

    return Listener(
      onPointerDown: (_) => _startAction(),
      onPointerUp: (_) => _stopAction(),
      onPointerCancel: (_) => _stopAction(),
      child: _PressFace(
        child: Container(
          width: 76,
          height: 82,
          decoration: BoxDecoration(
            color: hasAmmo ? const Color(0x75380716) : const Color(0x80121620),
            borderRadius: BorderRadius.circular(42),
            border: Border.all(
              color: hasAmmo ? AppColors.badgeRed : Colors.white24,
              width: 2.0,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              EquipmentArt(player.equippedWeapon, size: 26),
              const SizedBox(height: 1),
              Text(
                AppStrings.tr('fire', lang: lang),
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: AppColors.primaryText,
                ),
              ),
              Container(
                margin: const EdgeInsets.only(top: 2),
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: Colors.black45,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${player.currentAmmo}',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: hasAmmo ? Colors.amberAccent : Colors.redAccent,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PressFace extends StatefulWidget {
  final Widget child;
  const _PressFace({required this.child});
  @override
  State<_PressFace> createState() => _PressFaceState();
}

class _PressFaceState extends State<_PressFace> {
  bool down = false;
  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => setState(() => down = true),
    onPointerUp: (_) => setState(() => down = false),
    onPointerCancel: (_) => setState(() => down = false),
    child: AnimatedScale(
      scale: down ? 0.93 : 1,
      duration: Duration(
        milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 75,
      ),
      child: widget.child,
    ),
  );
}
