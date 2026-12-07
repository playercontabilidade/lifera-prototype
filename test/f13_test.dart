import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';
import 'package:lifera/dados/modelos.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('(f) Humor tem 5 valores', () {
    expect(Humor.values.length, 5);
    expect(Humor.values.map((h) => h.nota).toList(), [1, 2, 3, 4, 5]);
  });

  testWidgets('(a) Admin identificado: pessoa mostra Humor individual e Voltar para todos', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/humorometro'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButton<String>).at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bruno Siqueira').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('HUMOR INDIVIDUAL'), findsOneWidget);
    expect(find.text('Voltar para todos'), findsOneWidget);
  });

  testWidgets('(b) Rede Vida anônimo + RH: pessoa desabilitada e sem nome de colaborador', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final s = SessaoDemo(empresa: Exemplos.redeVida, perfil: Perfil.rh);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/humorometro'));
    await tester.pumpAndSettle();
    expect(s.humorIdentificado, isFalse);
    expect(find.text('Indisponível (anônimo)'), findsOneWidget);
    expect(find.text('Felipe Andrade'), findsNothing);
    expect(find.text('Financeiro'), findsNothing);
    expect(find.text('Administrativo'), findsNothing);
    expect(find.text('Lojas'), findsOneWidget);
  });

  testWidgets('(c) período Personalizado muda o cabeçalho para dd/mm a dd/mm', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/humorometro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Personalizado'));
    await tester.pumpAndSettle();
    expect(find.text('Escolha o período'), findsOneWidget);
    await tester.tap(find.text('1').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('10').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aplicar'));
    await tester.pumpAndSettle();
    // O seletor só aceita datas ≤ hoje; o rótulo fica "dd/mm a dd/mm" (mês do intervalo escolhido).
    expect(
      find.byWidgetPredicate((w) {
        if (w is! Text) return false;
        final t = w.data ?? w.textSpan?.toPlainText() ?? '';
        return RegExp(r'\d{2}/\d{2} a \d{2}/\d{2}').hasMatch(t);
      }),
      findsWidgets,
    );
  });

  testWidgets('(d) Gestor não vê Quem precisa de atenção', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.gestor);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/humorometro'));
    await tester.pumpAndSettle();
    expect(find.text('Quem precisa de atenção'), findsNothing);
    expect(find.text('Pessoa'), findsNothing);
    expect(find.text('Obras'), findsWidgets);
    expect(find.text('Financeiro'), findsNothing);
  });

  testWidgets('(e) colaborador vê 5 humores e o aviso do modo da empresa', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/humorometro'));
    await tester.pumpAndSettle();
    for (final h in Humor.values) {
      expect(find.text(h.rotulo), findsOneWidget);
    }
    expect(find.text('O RH vê a sua resposta, para poder ajudar quando precisar.'), findsOneWidget);
    expect(find.text('Humor positivo'), findsNothing);
  });

  testWidgets('(e) colaborador da Rede Vida vê o aviso anônimo', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final s = SessaoDemo(empresa: Exemplos.redeVida, perfil: Perfil.colaborador);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/humorometro'));
    await tester.pumpAndSettle();
    expect(find.text('Ninguém vê o seu nome, nem o RH.'), findsOneWidget);
    expect(find.text('Muito ruim'), findsOneWidget);
  });
}
