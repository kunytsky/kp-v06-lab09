import 'package:flutter_test/flutter_test.dart';
import 'package:lab09/main.dart';
import 'package:material_ui/material_ui.dart';

import 'capture.dart';

void main() {
  testWidgets('Порожні поля та пробіли на всіх трьох екранах', (t) async {
    await mount(t, const AccessApp());
    for (final fields in [
      ['email', 'password'],
      ['name', 'email', 'password'],
      ['email'],
    ]) {
      if (fields.length == 3) await press(t, find.text('Створити акаунт'));
      if (fields.length == 1) await press(t, find.text('Забули пароль?'));
      for (final input in ['', '   ']) {
        for (final key in fields) {
          await t.enterText(find.byKey(ValueKey(key)), input);
        }
        await press(t, find.byType(ElevatedButton));
        expect(find.text('Заповніть поле'), findsNWidgets(fields.length));
        expect(find.byType(AlertDialog), findsNothing);
      }
      if (fields.length != 2) await press(t, find.text('Повернутися до входу'));
    }
  });

  testWidgets('Формат адреси та виправлення помилки у відновленні', (t) async {
    await mount(t, const AccessApp());
    await press(t, find.text('Забули пароль?'));
    final email = find.byKey(const ValueKey('email'));
    for (final value in [
      'olex',
      'olex@',
      '@host.ua',
      'olex@host',
      'olex@@host.ua',
      'olex@host..ua',
      'a b@example.org',
      'olex@host.',
    ]) {
      await t.enterText(email, value);
      await press(t, find.byType(ElevatedButton));
      expect(find.text('Перевірте формат електронної адреси'), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
    }
    await t.enterText(email, 'test+film@sub.example.org');
    await press(t, find.byType(ElevatedButton));
    expect(find.text('Перевірте формат електронної адреси'), findsNothing);
    expect(find.byType(AlertDialog), findsOneWidget);
    await press(t, find.text('Гаразд'));
  });

  testWidgets('Пароль із шести та семи видимих символів', (t) async {
    await mount(t, const AccessApp());
    await t.enterText(find.byKey(const ValueKey('email')), 'test@example.org');
    final password = find.byKey(const ValueKey('password'));
    for (final rejected in [' 123456 ', 'фільм🎞️']) {
      await t.enterText(password, rejected);
      await press(t, find.byType(ElevatedButton));
      expect(find.text('Мінімум 7 символів'), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
    }
    await t.enterText(password, 'фільм🎞️7');
    await press(t, find.byTooltip('Показати пароль'));
    expect(find.byTooltip('Сховати пароль'), findsOneWidget);
    await press(t, find.byType(ElevatedButton));
    expect(find.byType(AlertDialog), findsOneWidget);
    await press(t, find.text('Гаразд'));
  });
}
