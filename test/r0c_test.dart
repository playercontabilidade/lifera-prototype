import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/app/rotas.dart';
import 'package:lifera/core/acesso/acesso.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/casca/lf_casca.dart';
import 'package:lifera/core/design_system/lf.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';

void main() {
  setUp(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<SessaoDemo> abrir(WidgetTester tester, Empresa empresa, Perfil perfil) async {
    tester.view.physicalSize = const Size(1440, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final s = SessaoDemo(empresa: empresa, perfil: perfil);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/inicio'));
    await tester.pumpAndSettle();
    return s;
  }

  String caminho(WidgetTester tester) => GoRouter.of(tester.element(find.byType(LfCasca))).state.uri.path;

  bool menuTemInicio(WidgetTester tester) {
    final menu = find.byType(LfItemRecolherMenu);
    return find.descendant(of: find.ancestor(of: menu, matching: find.byType(ListView)).first, matching: find.text('Início')).evaluate().isNotEmpty;
  }

  testWidgets('Rede Vida RH abre no Início, vê o item e não vê o botão Intranet', (tester) async {
    await abrir(tester, Exemplos.redeVida, Perfil.rh);
    // I1: Início para todos, com ou sem Intranet.
    expect(caminho(tester), '/inicio');
    expect(menuTemInicio(tester), isTrue);
    expect(find.text('Intranet'), findsNothing);
  });

  testWidgets('Rede Vida Admin abre no Início, vê o botão e o modal com cadeados', (tester) async {
    await abrir(tester, Exemplos.redeVida, Perfil.admin);
    // I1: sem Intranet o Admin também fica no Início; o botão e os cadeados não mudam.
    expect(caminho(tester), '/inicio');
    expect(menuTemInicio(tester), isTrue);
    expect(find.text('Intranet'), findsWidgets);
    expect(find.byIcon(Icons.hub_outlined), findsNothing);

    await tester.tap(find.text('Intranet').first);
    await tester.pumpAndSettle();
    expect(find.text('O que sua empresa ganha'), findsOneWidget);
    expect(find.textContaining('não contratada: veja o que a empresa ganha'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsWidgets);
    expect(find.text('Fechar'), findsOneWidget);
    expect(find.text('Falar com vendas'), findsOneWidget);

    await tester.tap(find.text('Falar com vendas'));
    await tester.pumpAndSettle();
    expect(find.text('Pedido enviado para o comercial'), findsOneWidget);
  });

  testWidgets('Rede Vida Gestor abre no Início e não vê o botão Intranet', (tester) async {
    await abrir(tester, Exemplos.redeVida, Perfil.gestor);
    // I1: Gestor sem Intranet também entra no Início.
    expect(caminho(tester), '/inicio');
    expect(menuTemInicio(tester), isTrue);
    expect(find.text('Intranet'), findsNothing);
  });

  testWidgets('Rede Vida Colaborador abre no Início e vê o item Início', (tester) async {
    await abrir(tester, Exemplos.redeVida, Perfil.colaborador);
    // I1: Colaborador sem Intranet também entra no Início.
    expect(caminho(tester), '/inicio');
    expect(menuTemInicio(tester), isTrue);
    expect(find.text('Intranet'), findsNothing);
  });

  testWidgets('Horizonte mantém o item Início e o botão Intranet só com texto', (tester) async {
    await abrir(tester, Exemplos.construtora, Perfil.admin);
    expect(caminho(tester), '/inicio');
    expect(menuTemInicio(tester), isTrue);
    final botao = find.ancestor(of: find.text('Intranet').first, matching: find.byType(Row)).first;
    expect(find.descendant(of: botao, matching: find.byIcon(Icons.hub_outlined)), findsNothing);
    final busca = tester.getCenter(find.text('Buscar pessoas e comunicados')).dx;
    final intranet = tester.getCenter(find.text('Intranet').first).dx;
    final ajuda = tester.getCenter(find.byIcon(Icons.help_outline)).dx;
    expect(busca, lessThan(intranet));
    expect(intranet, lessThan(ajuda));
  });

  test('sem Intranet, /inicio fica no Início para todos os perfis', () {
    // I1: /inicio deixa de redirecionar; destinoSemIntranet segue só em /intranet.
    for (final perfil in Perfil.values) {
      expect(redirecionar('/inicio', SessaoDemo(empresa: Exemplos.redeVida, perfil: perfil)), isNull);
    }
    final gestor = SessaoDemo(empresa: Exemplos.redeVida, perfil: Perfil.gestor);
    expect(redirecionar('/intranet', gestor), destinoSemIntranet(gestor));
    expect(destinoSemIntranet(gestor), isNot('/inicio'));
  });
}
