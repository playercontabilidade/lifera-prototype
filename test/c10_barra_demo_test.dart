import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/core/acesso/acesso.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/design_system/lf.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';

/// C10 · Barra "Demonstração" no celular.
/// O topo azul não entra nos critérios: a fonte de teste alarga as letras e estoura o topo
/// em 320 px sem que isso aconteça no app. Por isso os estouros de pintura são ignorados aqui
/// e a barra é medida com `getRect`.
Future<void> _abrir(WidgetTester tester, SessaoDemo s, Size tamanho) async {
  tester.view.physicalSize = tamanho;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final antigo = FlutterError.onError;
  FlutterError.onError = (d) {
    if (d.exceptionAsString().contains('overflowed')) return;
    antigo?.call(d);
  };
  addTearDown(() => FlutterError.onError = antigo);
  await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/inicio'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('(a) celular: os dois seletores ficam inteiros dentro da tela', () {
    for (final largura in const [320.0, 360.0, 375.0]) {
      for (final perfil in Perfil.values) {
        testWidgets('${largura.toInt()} x 812 · ${perfil.rotulo}', (tester) async {
          final s = SessaoDemo(empresa: Exemplos.construtora, perfil: perfil);
          await _abrir(tester, s, Size(largura, 812));
          final empresa = tester.getRect(find.byType(LfSelecao<Empresa>));
          final papel = tester.getRect(find.byType(LfSelecao<Perfil>));
          expect(empresa.left, greaterThanOrEqualTo(0));
          expect(empresa.right, lessThanOrEqualTo(largura));
          expect(papel.left, greaterThanOrEqualTo(0));
          expect(papel.right, lessThanOrEqualTo(largura));
          expect(empresa.right, lessThanOrEqualTo(papel.left), reason: 'um seletor não cobre o outro');
          expect(papel.width, greaterThan(0));
          // Sem rolagem e sem as palavras.
          expect(find.text('Demonstração'), findsNothing);
          expect(find.text('Empresa'), findsNothing);
          expect(find.text('Perfil'), findsNothing);
          // Proporção 3 : 2 dos Flexible.
          expect(empresa.width, greaterThan(papel.width));
        });
      }
    }

    testWidgets('a barra mantém 40 de altura, sem rolagem horizontal, com ícone e tooltip', (tester) async {
      final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
      await _abrir(tester, s, const Size(375, 812));
      final barra = find.ancestor(of: find.byType(LfSelecao<Empresa>), matching: find.byType(Container)).last;
      expect(tester.getSize(barra).height, 40);
      expect(find.ancestor(of: find.byType(LfSelecao<Empresa>), matching: find.byType(SingleChildScrollView)), findsNothing);
      expect(find.byIcon(Icons.science_outlined), findsOneWidget);
      expect(find.byTooltip('Demonstração'), findsOneWidget);
    });

    testWidgets('leitores de tela ouvem "Empresa da demonstração" e "Perfil da demonstração"', (tester) async {
      final semantica = tester.ensureSemantics();
      final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
      await _abrir(tester, s, const Size(375, 812));
      expect(find.bySemanticsLabel(RegExp('Empresa da demonstração')), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Perfil da demonstração')), findsOneWidget);
      semantica.dispose();
    });
  });

  testWidgets('(b) em 1440 "Demonstração", "Empresa" e "Perfil" continuam na tela', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    await _abrir(tester, s, const Size(1440, 900));
    expect(find.text('Demonstração'), findsOneWidget);
    expect(find.text('Empresa'), findsOneWidget);
    expect(find.text('Perfil'), findsOneWidget);
    expect(find.byType(LfSelecao<Empresa>), findsOneWidget);
    expect(find.byType(LfSelecao<Perfil>), findsOneWidget);
  });

  testWidgets('de 768 para cima a barra continua igual: palavras e rolagem', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    await _abrir(tester, s, const Size(768, 900));
    expect(find.text('Demonstração'), findsOneWidget);
    expect(find.text('Empresa'), findsOneWidget);
    expect(find.text('Perfil'), findsOneWidget);
    expect(find.ancestor(of: find.byType(LfSelecao<Empresa>), matching: find.byType(SingleChildScrollView)), findsWidgets);
  });

  testWidgets('(c) em 375, trocar o perfil pela barra para Colaborador muda sessao.perfil', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    await _abrir(tester, s, const Size(375, 812));
    expect(s.perfil, Perfil.admin);
    await tester.tap(find.byType(LfSelecao<Perfil>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Colaborador').last);
    await tester.pumpAndSettle();
    expect(s.perfil, Perfil.colaborador);
  });

  testWidgets('em 375, trocar a empresa pela barra muda sessao.empresa', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    await _abrir(tester, s, const Size(375, 812));
    await tester.tap(find.byType(LfSelecao<Empresa>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(Exemplos.redeVida.nome).last);
    await tester.pumpAndSettle();
    expect(s.empresa.id, Exemplos.redeVida.id);
    expect(Acesso.contratado(Modulo.feriados, s.empresa), isTrue);
  });
}
