import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ads/ad_service.dart';
import '../../audio/audio_service.dart';
import '../../data/target_stage_data.dart';
import '../../data/weapon_data.dart';
import '../../economy/game_economy.dart';
import '../../game/worlds/broken_toy_game.dart';
import '../../shared/cartoon_widgets.dart';
import '../automation/automation_shop_sheet.dart';
import '../construction/house_screen.dart';
import '../mutations/mutation_lab_screen.dart';
import '../rebirth/rebirth_screen.dart';
import '../settings/settings_screen.dart';
import '../settings/stats_achievements_screen.dart';
import '../story/story_screen.dart';
import '../upgrades/upgrade_shop_sheet.dart';
import '../weapons/weapon_shop_sheet.dart';
import 'game_state.dart';
import 'offline_reward_dialog.dart';

class GameplayScreen extends ConsumerStatefulWidget {
  const GameplayScreen({super.key});

  @override
  ConsumerState<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends ConsumerState<GameplayScreen>
    with WidgetsBindingObserver {
  late final BrokenToyGame _game;
  bool _offlineDialogShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _game = BrokenToyGame(
      controller: ref.read(gameControllerProvider.notifier),
      audioService: ref.read(audioServiceProvider),
      initialState: ref.read(gameControllerProvider),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkOfflineReward());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      ref.read(gameControllerProvider.notifier).saveNow();
      _game.pauseEngine();
    } else if (state == AppLifecycleState.resumed) {
      _game.resumeEngine();
    }
  }

  void _checkOfflineReward() {
    if (!mounted || _offlineDialogShown) return;
    final pending = ref.read(gameControllerProvider).pendingOfflineCandy;
    if (pending > 0) {
      _offlineDialogShown = true;
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const OfflineRewardDialog(),
      );
    }
  }

  Future<void> _promptDoubleCandyAd() async {
    final adService = ref.read(adServiceProvider);
    final controller = ref.read(gameControllerProvider.notifier);

    final shown = await adService.showRewardedAd(
      onUserEarnedReward: controller.activateDoubleCandyBoost,
    );
    if (!shown && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Rewarded ad is still loading. Please try again shortly.'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _onMenuButtonAction(VoidCallback action) {
    action();
    ref.read(adServiceProvider).maybeShowButtonInterstitial();
  }

  Future<void> _openDialogWithInterstitial(Widget dialog) async {
    await ref.read(adServiceProvider).maybeShowButtonInterstitial();
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => dialog,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<GameState>(gameControllerProvider, (prev, next) {
      _game.syncGameState(next);
      if (prev != null &&
          next.currentStage > prev.currentStage &&
          (next.currentStage - 1) % 5 == 0) {
        ref.read(adServiceProvider).maybeShowTransitionInterstitial();
      }
    });

    final state = ref.watch(gameControllerProvider);
    final controller = ref.read(gameControllerProvider.notifier);
    final profile = TargetStageCatalog.forStage(state.currentStage);
    final weaponDef = WeaponCatalog.byId(state.equippedWeapon);
    final hpRatio = (state.targetHp / state.targetMaxHp).clamp(0.0, 1.0);
    final ownedMachines =
        state.machineLevels.values.where((lvl) => lvl > 0).length;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: GameWidget(game: _game),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Column(
                children: [
                  _TopHudBar(
                    state: state,
                    profile: profile,
                    weaponDef: weaponDef,
                    hpRatio: hpRatio,
                    onOpenStats: () =>
                        _openDialogWithInterstitial(const StatsAchievementsScreen()),
                    onOpenSettings: () =>
                        _openDialogWithInterstitial(const SettingsScreen()),
                    onOpenMenu: () =>
                        _onMenuButtonAction(controller.returnToMainMenu),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CartoonButton(
                          label: 'LAB (M${state.mutationStage})',
                          icon: Icons.biotech_rounded,
                          compact: true,
                          color: const Color(0xFFD500F9),
                          textColor: Colors.white,
                          onPressed: () => _openDialogWithInterstitial(
                            const MutationLabScreen(),
                          ),
                        ),
                        const SizedBox(height: 6),
                        CartoonButton(
                          label: 'REBIRTH',
                          icon: Icons.autorenew_rounded,
                          compact: true,
                          color: const Color(0xFFFFD166),
                          onPressed: () => _openDialogWithInterstitial(
                            const RebirthScreen(),
                          ),
                        ),
                        const SizedBox(height: 6),
                        CartoonButton(
                          label: 'HOUSE',
                          icon: Icons.house_rounded,
                          compact: true,
                          color: const Color(0xFFFFB300),
                          onPressed: () => _openDialogWithInterstitial(
                            const HouseScreen(),
                          ),
                        ),
                        const SizedBox(height: 6),
                        CartoonButton(
                          label: 'STORY (${state.discoveredStories.length})',
                          icon: Icons.menu_book_rounded,
                          compact: true,
                          color: const Color(0xFF90A4AE),
                          onPressed: () => _openDialogWithInterstitial(
                            const StoryScreen(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  _BottomActionBar(
                    ownedMachines: ownedMachines,
                    doubleCandySeconds: state.doubleCandySeconds,
                    onBoost2x: _promptDoubleCandyAd,
                    onOpenWeapons: () => _openDialogWithInterstitial(
                      const WeaponShopSheet(),
                    ),
                    onOpenUpgrades: () => _openDialogWithInterstitial(
                      const UpgradeShopSheet(),
                    ),
                    onOpenAutomation: () => _openDialogWithInterstitial(
                      const AutomationShopSheet(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopHudBar extends StatelessWidget {
  const _TopHudBar({
    required this.state,
    required this.profile,
    required this.weaponDef,
    required this.hpRatio,
    required this.onOpenStats,
    required this.onOpenSettings,
    required this.onOpenMenu,
  });

  final GameState state;
  final TargetStageProfile profile;
  final WeaponDefinition weaponDef;
  final double hpRatio;
  final VoidCallback onOpenStats;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenMenu;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CurrencyBadge(
                  icon: Icons.cookie_rounded,
                  iconColor: const Color(0xFFFF6B9D),
                  value: GameEconomy.formatNumber(state.candy),
                  label: 'CANDY',
                ),
                const SizedBox(width: 8),
                CurrencyBadge(
                  icon: Icons.hardware_rounded,
                  iconColor: const Color(0xFFFFD166),
                  value: '${state.goldenHammers}',
                  label: 'HAMMERS',
                ),
              ],
            ),
            const SizedBox(height: 6),
            CartoonCard(
              color: const Color(0xFF191D2E),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: Text(
                'TAP: ${GameEconomy.formatNumber(state.currentTapBaseDamage)}  •  AUTO: ${GameEconomy.formatNumber(state.totalDps)}/s',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: CartoonCard(
                color: const Color(0xFF191D2E),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'STAGE ${state.currentStage} • ${profile.name}',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        if (state.comboCount > 1) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFD166),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${state.comboCount}x COMBO',
                              style: const TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.w900,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            height: 16,
                            color: const Color(0xFF2D334D),
                          ),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: hpRatio,
                              child: Container(
                                height: 16,
                                color: const Color(0xFFFF4D6D),
                              ),
                            ),
                          ),
                          Text(
                            '${GameEconomy.formatNumber(state.targetHp)} / ${GameEconomy.formatNumber(state.targetMaxHp)} HP',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 10,
                              shadows: [
                                Shadow(color: Colors.black, blurRadius: 2),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Row(
          children: [
            CartoonButton(
              label: 'STATS',
              icon: Icons.emoji_events_rounded,
              compact: true,
              color: const Color(0xFFFFD166),
              onPressed: onOpenStats,
            ),
            const SizedBox(width: 6),
            CartoonButton(
              label: 'SET',
              icon: Icons.settings_rounded,
              compact: true,
              color: const Color(0xFF90A4AE),
              onPressed: onOpenSettings,
            ),
            const SizedBox(width: 6),
            CartoonButton(
              label: 'MENU',
              icon: Icons.menu_rounded,
              compact: true,
              color: const Color(0xFF90A4AE),
              onPressed: onOpenMenu,
            ),
          ],
        ),
      ],
    );
  }
}

class _BottomActionBar extends StatelessWidget {
  const _BottomActionBar({
    required this.ownedMachines,
    required this.doubleCandySeconds,
    required this.onBoost2x,
    required this.onOpenWeapons,
    required this.onOpenUpgrades,
    required this.onOpenAutomation,
  });

  final int ownedMachines;
  final double doubleCandySeconds;
  final VoidCallback onBoost2x;
  final VoidCallback onOpenWeapons;
  final VoidCallback onOpenUpgrades;
  final VoidCallback onOpenAutomation;

  @override
  Widget build(BuildContext context) {
    final boostActive = doubleCandySeconds > 0;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CartoonButton(
          label: boostActive
              ? '2X CANDY (${doubleCandySeconds.ceil()}s)'
              : '2X CANDY (AD)',
          icon: Icons.bolt_rounded,
          compact: true,
          color: boostActive
              ? const Color(0xFF76FF03)
              : const Color(0xFFFFD166),
          onPressed: boostActive ? null : onBoost2x,
        ),
        Row(
          children: [
            CartoonButton(
              label: 'WEAPONS',
              icon: Icons.hardware_rounded,
              compact: true,
              color: const Color(0xFFFF6B9D),
              onPressed: onOpenWeapons,
            ),
            const SizedBox(width: 10),
            CartoonButton(
              label: 'UPGRADES',
              icon: Icons.trending_up_rounded,
              compact: true,
              color: const Color(0xFF76FF03),
              onPressed: onOpenUpgrades,
            ),
            const SizedBox(width: 10),
            CartoonButton(
              label: 'MACHINES ($ownedMachines)',
              icon: Icons.precision_manufacturing_rounded,
              compact: true,
              color: const Color(0xFF00E5FF),
              onPressed: onOpenAutomation,
            ),
          ],
        ),
      ],
    );
  }
}
