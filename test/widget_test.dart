import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stag_login/stag_login.dart';

void main() {
  testWidgets('clips the wide panel with the reference cutouts', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: StagLogin(
          onLogin: (_) async => null,
          panel: const ColoredBox(color: Colors.red),
        ),
      ),
    );
    final clip = tester.widget<ClipPath>(find.byType(ClipPath).last);
    final size = tester.getSize(find.byType(ClipPath).last);
    final path = clip.clipper!.getClip(size);
    expect(path.contains(const Offset(1, 1)), isFalse);
    expect(path.contains(Offset(size.width - 1, size.height - 1)), isFalse);
    expect(path.contains(Offset(size.width / 2, size.height / 2)), isTrue);
  });

  testWidgets('validates and passes login credentials', (tester) async {
    StagLoginData? submitted;
    await tester.pumpWidget(
      MaterialApp(
        home: StagLogin(
          onLogin: (data) async {
            submitted = data;
            return null;
          },
        ),
      ),
    );
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();
    expect(find.text('Informe um e-mail válido.'), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'user@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'password');
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();
    expect(submitted?.name, 'user@example.com');
    expect(submitted?.password, 'password');
  });

  testWidgets('signup validates confirmation and shows callback error', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: StagLogin(
          onLogin: (_) async => null,
          onSignup: (_) async => 'Conta já existente',
        ),
      ),
    );
    await tester.tap(find.text('Não tem uma conta? Cadastre-se'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'user@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'secret');
    await tester.enterText(find.byType(TextFormField).at(2), 'different');
    await tester.ensureVisible(find.text('Cadastrar'));
    await tester.tap(find.text('Cadastrar'));
    await tester.pumpAndSettle();
    expect(find.text('As senhas não coincidem.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(2), 'secret');
    await tester.tap(find.text('Cadastrar'));
    await tester.pumpAndSettle();
    expect(find.text('Conta já existente'), findsOneWidget);
  });
}
