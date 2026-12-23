import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:dnd_build_ai/main.dart';
import 'package:dnd_build_ai/theme/app_colors.dart';
import 'package:dnd_build_ai/theme/app_theme.dart';

Future<bool> _onlineCheck() async => true;

Future<bool> _offlineCheck() async => false;

void main() {
  test('snackbar colors contrast in light and dark themes', () {
    final themePalettes = [
      (AppTheme.lightTheme, AppColors.light),
      (AppTheme.darkTheme, AppColors.dark),
    ];

    for (final (theme, palette) in themePalettes) {
      expect(theme.snackBarTheme.backgroundColor, palette.text);
      expect(theme.snackBarTheme.contentTextStyle?.color, palette.background);
    }
  });

  testWidgets('application colors follow system brightness', (
    WidgetTester tester,
  ) async {
    Widget themedScreen(ThemeMode mode) {
      return MaterialApp(
        key: ValueKey(mode),
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: mode,
        home: Builder(
          builder: (context) =>
              Scaffold(backgroundColor: AppColors.of(context).background),
        ),
      );
    }

    await tester.pumpWidget(themedScreen(ThemeMode.dark));
    final darkScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(darkScaffold.backgroundColor, AppColors.dark.background);

    await tester.pumpWidget(themedScreen(ThemeMode.light));

    final lightScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(lightScaffold.backgroundColor, AppColors.light.background);
  });

  Future<void> openLogin(WidgetTester tester) async {
    await tester.pumpWidget(Loading(internetCheck: _onlineCheck));
    await tester.pump(const Duration(milliseconds: 3100));
    await tester.pumpAndSettle();
  }

  testWidgets('loading screen stays visible before login', (
    WidgetTester tester,
  ) async {
    final internetCheck = Completer<bool>();
    await tester.pumpWidget(Loading(internetCheck: () => internetCheck.future));

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.brightness, Brightness.light);
    expect(app.darkTheme?.brightness, Brightness.dark);
    expect(app.themeMode, ThemeMode.system);

    expect(find.text('Checking internet connection...'), findsOneWidget);
    expect(find.text('Sign in'), findsNothing);

    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Checking internet connection...'), findsOneWidget);
    expect(find.text('Sign in'), findsNothing);

    internetCheck.complete(true);
    await tester.pump();
    expect(find.text('Internet connected. Opening login...'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Internet connected. Opening login...'), findsNothing);
    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('loading keeps login closed when there is no internet', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(Loading(internetCheck: _offlineCheck));
    await tester.pumpAndSettle();

    expect(find.text('No internet connection. Tap to retry.'), findsOneWidget);
    expect(find.text('Sign in'), findsNothing);
  });

  testWidgets('loading opens the login screen', (WidgetTester tester) async {
    await openLogin(tester);

    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Client'), findsNothing);
    expect(find.text('Administrator'), findsNothing);
  });

  testWidgets('new client link opens registration', (
    WidgetTester tester,
  ) async {
    await openLogin(tester);

    final createAccount = find.text('Create a client account');
    await tester.ensureVisible(createAccount);
    await tester.tap(createAccount);
    await tester.pumpAndSettle();

    expect(find.text('Create your account'), findsOneWidget);
  });

  testWidgets('sign-in requires credentials before contacting the backend', (
    WidgetTester tester,
  ) async {
    await openLogin(tester);

    final signIn = find.text('Sign in');
    await tester.ensureVisible(signIn);
    await tester.tap(signIn);
    await tester.pumpAndSettle();

    expect(find.text('Enter your email address and password.'), findsOneWidget);
    expect(find.text('CLIENT WORKSPACE'), findsNothing);
    expect(find.text('Sign in'), findsOneWidget);
  });
}
