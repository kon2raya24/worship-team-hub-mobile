import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:worship_team_hub/core/router.dart';
import 'package:worship_team_hub/data/db/app_db.dart';
import 'package:worship_team_hub/data/sync/sync_service.dart';
import 'package:worship_team_hub/features/auth/biometric_service.dart' show sharedPrefsProvider;

import 'support/fake_session.dart';

void main() {
  testWidgets('back goes Home, a planned day opens its form, signing out ends on the login page', (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDb.forTesting(NativeDatabase.memory());
    Future<void> settle() async {
      for (var i = 0; i < 12; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
        await tester.pump(const Duration(milliseconds: 60));
        tester.takeException(); // the fonts aren't there in tests
      }
    }

    await tester.runAsync(() async {
      await Supabase.initialize(
        url: 'http://localhost:1',
        publishableKey: 'k',
        debug: false,
        httpClient: MockClient((r) async {
          // Long enough for the login page to replace the dialog meanwhile.
          if (r.url.path.endsWith('/logout')) {
            await Future<void>.delayed(const Duration(milliseconds: 200));
          }
          return http.Response('[]', 200, request: r);
        }),
        authOptions: const FlutterAuthClientOptions(
          localStorage: EmptyLocalStorage(),
          autoRefreshToken: false,
          detectSessionInUri: false,
        ),
      );
      await signIn('a');
    });
    await tester.pumpWidget(ProviderScope(
      overrides: [
        appDbProvider.overrideWithValue(db),
        sharedPrefsProvider.overrideWith((ref) => prefs),
      ],
      child: Consumer(
        builder: (_, ref, _) => MaterialApp.router(routerConfig: ref.watch(routerProvider)),
      ),
    ));
    await settle();
    // Back: a page opened from a tab returns to that tab, a tab returns to Home.
    final router = GoRouter.of(tester.element(find.byType(NavigationBar)));
    int tab() => tester.widget<NavigationBar>(find.byType(NavigationBar).last).selectedIndex;
    Future<void> back() async {
      await tester.binding.handlePopRoute();
      await settle();
    }
    router.go('/schedule');
    await settle();
    unawaited(router.push('/setlists/new?date=2027-03-02'));
    await settle();
    final formDay = find.textContaining('Mar 2, 2027').evaluate().length;
    await back();
    final afterForm = tab();
    await back();
    final afterTab = tab();

    await tester.tap(find.text('More'));
    await settle();
    await tester.drag(find.byType(ListView).last, const Offset(0, -600));
    await settle();
    await tester.tap(find.text('Sign out'));
    await settle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await settle();
    final onLogin = find.text('Create an account').evaluate().length;

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
    tester.takeException();
    expect(formDay, 1);
    expect([afterForm, afterTab], [1, 0]);
    expect(onLogin, 1);
  });
}
