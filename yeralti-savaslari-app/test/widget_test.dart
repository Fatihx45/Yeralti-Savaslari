import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:derin_kazi/core/theme/app_theme.dart';
import 'package:derin_kazi/core/audio/audio_service.dart';
import 'package:derin_kazi/features/multiplayer/presentation/screens/main_menu_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    AudioService.isTestMode = true;
  });

  testWidgets('Ana menüden bölüm seçip oyun ekranına geçilebilmeli', (WidgetTester tester) async {
    final container = ProviderContainer();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: const MainMenuScreen(),
        ),
      ),
    );

    // Ana menü
    expect(find.byType(MainMenuScreen), findsOneWidget);
    expect(find.textContaining('Oyna: bölüm 1'), findsOneWidget);
    expect(find.text('Mağaza'), findsOneWidget);
    expect(find.text('Atölye'), findsOneWidget);

    // Oyna: bölüm seçimi açılır
    await tester.tap(find.textContaining('Oyna: bölüm 1'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Bölüm seçimi'), findsOneWidget);

    // 1. bölümü başlat
    await tester.tap(find.text('1').last);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    // Oyun ekranı kontrolleri
    expect(find.text('ÇANTA'), findsOneWidget);
    expect(find.text('KAZ / VUR'), findsOneWidget);
    expect(find.text('ATEŞ ET'), findsOneWidget);

    // Ekranı temizle ve zamanlayıcıları boşalt
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 10));
    container.dispose();
  });
}
