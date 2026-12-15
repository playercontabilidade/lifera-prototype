import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/app/rotas.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/design_system/lf.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';
import 'package:lifera/modulos/intranet/comunicacao/comunicacao_tela.dart';
import 'package:lifera/modulos/intranet/galeria/galeria_tela.dart';
import 'package:lifera/modulos/intranet/inicio/inicio_tela.dart';
import 'package:lifera/modulos/intranet/intranet_modal.dart';

void main() {
  setUp(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<void> abrir(WidgetTester tester, {String inicial = '/inicio', Perfil perfil = Perfil.colaborador}) async {
    tester.view.physicalSize = const Size(1440, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: perfil);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: inicial));
    await tester.pumpAndSettle();
  }

  Future<void> abrirIntranet(WidgetTester tester) async {
    await abrir(tester);
    await tester.tap(find.text('Intranet'));
    await tester.pumpAndSettle();
    expect(find.byType(IntranetModal), findsOneWidget);
    // Menu da Intranet vem recolhido: abre para ver os rótulos.
    await tester.tap(find.descendant(of: find.byType(IntranetModal), matching: find.byTooltip('Abrir menu')));
    await tester.pumpAndSettle();
  }

  testWidgets('(a) context.go dentro do modal não muda a rota do fundo', (tester) async {
    await abrirIntranet(tester);
    // IntranetModal fica acima do Router interno: GoRouter.of pega o roteador principal.
    final fundoAntes = GoRouter.of(tester.element(find.byType(IntranetModal))).state.uri.path;

    await tester.tap(find.descendant(of: find.byType(IntranetModal), matching: find.text('Comunicação')));
    await tester.pumpAndSettle();
    expect(find.byType(ComunicacaoTela), findsOneWidget);

    final fundoDepois = GoRouter.of(tester.element(find.byType(IntranetModal))).state.uri.path;
    expect(fundoDepois, fundoAntes);
    expect(fundoDepois, '/intranet');
  });

  testWidgets('(b) lfAbrirModal abre por cima e fecha sem fechar a Intranet', (tester) async {
    await abrirIntranet(tester);
    final ctx = tester.element(find.byType(IntranetModal));
    lfAbrirModal(
      ctx,
      titulo: 'Aviso de teste',
      corpo: const Text('corpo-modal-sobre'),
      soFechar: true,
    );
    await tester.pumpAndSettle();
    expect(find.text('corpo-modal-sobre'), findsOneWidget);
    expect(find.byType(IntranetModal), findsOneWidget);

    await tester.tap(find.text('Entendi'));
    await tester.pumpAndSettle();
    expect(find.text('corpo-modal-sobre'), findsNothing);
    expect(find.byType(IntranetModal), findsOneWidget);
  });

  testWidgets('(c) Esc com lfAbrirModal aberto fecha só ele (Intranet permanece)', (tester) async {
    await abrirIntranet(tester);
    final ctx = tester.element(find.byType(IntranetModal));
    lfAbrirModal(
      ctx,
      titulo: 'Sobre',
      corpo: const Text('so-esc'),
      soFechar: true,
    );
    await tester.pumpAndSettle();
    expect(find.text('so-esc'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('so-esc'), findsNothing);
    expect(find.byType(IntranetModal), findsOneWidget);

    // Esc com o GoRouter interno por baixo NÃO fecha o DialogRoute da Intranet (nota do portão).
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(IntranetModal), findsOneWidget);
  });

  testWidgets('(d) Fechar e o voltar do navegador fecham o modal', (tester) async {
    await abrirIntranet(tester);
    await tester.tap(find.descendant(of: find.byType(IntranetModal), matching: find.text('Fechar')));
    await tester.pumpAndSettle();
    expect(find.byType(IntranetModal), findsNothing);

    await tester.tap(find.text('Intranet'));
    await tester.pumpAndSettle();
    expect(find.byType(IntranetModal), findsOneWidget);

    final router = GoRouter.of(tester.element(find.text('Intranet').first));
    router.pop();
    await tester.pumpAndSettle();
    expect(find.byType(IntranetModal), findsNothing);
    expect(router.state.uri.path, '/inicio');
  });

  testWidgets('(e) só Início, Comunicação e Galeria têm tela; deep link abre no campo', (tester) async {
    // Admin vê Publicações (gestão); colaborador não.
    await abrir(tester, inicial: '/intranet/galeria', perfil: Perfil.admin);
    expect(find.byType(IntranetModal), findsOneWidget);
    expect(find.byType(GaleriaTela), findsOneWidget);

    await tester.tap(find.descendant(of: find.byType(IntranetModal), matching: find.byTooltip('Abrir menu')));
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(of: find.byType(IntranetModal), matching: find.text('Início')));
    await tester.pumpAndSettle();
    expect(find.byType(InicioTela), findsWidgets);

    await tester.tap(find.descendant(of: find.byType(IntranetModal), matching: find.text('Publicações')));
    await tester.pumpAndSettle();
    expect(find.text('Em construção no Lifera'), findsOneWidget);
  });

  test('(f) rota antiga /comunicacao redireciona para /intranet/comunicacao', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    expect(redirecionar('/comunicacao', s), '/intranet/comunicacao');
    expect(redirecionar('/galeria/abc', s), '/intranet/galeria/abc');
  });
}
