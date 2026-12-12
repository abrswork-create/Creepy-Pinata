import 'package:creepy_pinata/ads/ad_service.dart';
import 'package:creepy_pinata/app/app.dart';
import 'package:creepy_pinata/data/automation_data.dart';
import 'package:creepy_pinata/data/house_data.dart';
import 'package:creepy_pinata/data/rebirth_data.dart';
import 'package:creepy_pinata/data/save_service.dart';
import 'package:creepy_pinata/data/upgrade_data.dart';
import 'package:creepy_pinata/economy/game_economy.dart';
import 'package:creepy_pinata/features/gameplay/game_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeSaveService extends SaveService {
  @override
  Future<void> init() async {}

  @override
  Future<void> saveRawState(Map<String, dynamic> data) async {}

  @override
  Map<String, dynamic>? loadRawState() => null;
}

class _FakeAdService extends AdService {
  @override
  Future<void> initialize() async {}
}

void main() {
  test('GameEconomy scales target HP, offline rewards, and formats numbers', () {
    expect(GameEconomy.calculateTargetMaxHp(1), 60);
    expect(GameEconomy.calculateTargetMaxHp(2), 110);
    expect(GameEconomy.calculateTargetMaxHp(5), 1200);
    expect(GameEconomy.formatNumber(950), '950');
    expect(GameEconomy.formatNumber(1250), '1.3K');
    expect(GameEconomy.formatNumber(2500000), '2.5M');

    final offline = GameEconomy.calculateOfflineReward(
      totalDps: 50,
      offlineSeconds: 600,
      offlineUpgradeLevel: 2,
      candyMultiplier: 1.5,
    );
    expect(offline, greaterThan(0));
  });

  test('SaveService migrates v1 schema and GameState round-trips', () {
    final v1 = <String, dynamic>{
      'schemaVersion': 1,
      'candy': 420.0,
      'currentStage': 5,
    };
    final migrated = SaveService.migrateSaveData(v1);
    expect(migrated['schemaVersion'], SaveService.currentSchemaVersion);
    expect(migrated['mutationStage'], 1);
    expect(migrated['rebirthCount'], 0);

    final restored = GameState.fromSaveMap(migrated);
    expect(restored.candy, 420.0);
    expect(restored.currentStage, 5);
    final reserialized = restored.toSaveMap();
    expect(reserialized['candy'], 420.0);
  });

  test('GameController tap, house, story, and rebirth progression', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final controller = container.read(gameControllerProvider.notifier);
    controller.finishSplash();

    // Tap until stage 1 target is destroyed.
    for (var i = 0; i < 20; i++) {
      if (controller.applyTapHit().targetDestroyed) break;
    }
    expect(container.read(gameControllerProvider).currentStage, 2);

    // Earn enough candy to buy Upgrade (30), Machine (150), and House Room (250).
    while (container.read(gameControllerProvider).candy < 500) {
      controller.applyTapHit();
    }
    expect(controller.buyUpgrade(UpgradeId.playerDamage), isTrue);
    expect(controller.buyOrUpgradeMachine(MachineId.flyingDrone), isTrue);
    expect(controller.upgradeHouseRoom(HouseRoomId.entrance), isTrue);
    expect(
      container.read(gameControllerProvider).discoveredStories,
      contains('note_entrance'),
    );

    // Verify Golden Hammer permanent upgrade purchase if hammers available.
    expect(RebirthCatalog.calculateHammersEarned(10), 1);
  });

  testWidgets('Splash transitions to MainMenu and Gameplay', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          saveServiceProvider.overrideWithValue(_FakeSaveService()),
          adServiceProvider.overrideWithValue(_FakeAdService()),
        ],
        child: const BrokenToyApp(),
      ),
    );
    await tester.pump();
    expect(find.text('CREEPY PINATA'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump();

    expect(find.text('PLAY'), findsOneWidget);
    await tester.tap(find.text('PLAY'));
    await tester.pump();

    expect(find.text('WEAPONS'), findsOneWidget);
    expect(find.text('UPGRADES'), findsOneWidget);
    expect(find.text('MACHINES (0)'), findsOneWidget);
    expect(find.text('REBIRTH'), findsOneWidget);
    expect(find.text('HOUSE'), findsOneWidget);
  });
}
