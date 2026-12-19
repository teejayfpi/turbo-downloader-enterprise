import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:turbo_downloader/coopvest.dart';
import 'package:turbo_downloader/screens/downloads_screen.dart';
import 'package:turbo_downloader/services/settings_store.dart';
import 'package:turbo_downloader/state.dart';
import 'package:turbo_downloader/theme.dart';
import 'package:turbo_downloader/widgets/partner_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<TurboState> pump(WidgetTester tester) async {
    final state = TurboState()..loading = false;
    addTearDown(state.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider<TurboState>.value(
        value: state,
        child: MaterialApp(
          theme: buildTurboTheme(TurboAccents.of('cyan')),
          home: const Scaffold(body: DownloadsScreen()),
        ),
      ),
    );
    await tester.pump();
    return state;
  }

  group('partner card', () {
    testWidgets('appears above the queue and is labelled as sponsored',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      await pump(tester);

      expect(find.byType(PartnerCard), findsOneWidget);
      expect(find.text('SPONSORED'), findsOneWidget);
      expect(find.text(Coopvest.headline), findsOneWidget);
      expect(find.text(Coopvest.ctaLabel), findsOneWidget);
    });

    testWidgets('dismissing hides it and records the choice', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final state = await pump(tester);
      expect(find.text(Coopvest.headline), findsOneWidget);

      await tester.tap(find.byTooltip('Hide this card'));
      await tester.pumpAndSettle();

      expect(find.text(Coopvest.headline), findsNothing);
      expect(state.showPartnerCard, isFalse);

      // The choice is persisted, not just held in memory.
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(SettingsStore.kShowPartnerCard), isFalse);
    });

    testWidgets('starts hidden when the stored preference is false',
        (tester) async {
      SharedPreferences.setMockInitialValues(
          {SettingsStore.kShowPartnerCard: false});

      // Drive the real preference load so this covers the read path, not just
      // the field default.
      final state = TurboState();
      addTearDown(state.dispose);
      await tester.runAsync(() => state.init());
      await tester.pump();

      await tester.pumpWidget(
        ChangeNotifierProvider<TurboState>.value(
          value: state,
          child: MaterialApp(
            theme: buildTurboTheme(TurboAccents.of('cyan')),
            home: const Scaffold(body: DownloadsScreen()),
          ),
        ),
      );
      await tester.pump();

      expect(state.showPartnerCard, isFalse);
      expect(find.text(Coopvest.headline), findsNothing);
    });

    test('the destination is the Coopvest site', () {
      // Guards against a copy-paste pointing the advert somewhere else.
      expect(Coopvest.uri.host, 'coopvest-website.vercel.app');
      expect(Coopvest.uri.scheme, 'https');
      // Attribution only works if these survive: a bare URL would make an
      // in-app tap look like an organic visit on the site's analytics.
      expect(Coopvest.uri.queryParameters['utm_source'], 'turbo-downloader');
      expect(Coopvest.uri.queryParameters['utm_medium'], 'in_app_card');
      expect(Coopvest.name, 'Coopvest Africa');
    });
  });
}
