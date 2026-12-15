import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/design_system/lf.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';

void main() {
  setUp(() => GoogleFonts.config.allowRuntimeFetching = false);

  void definirTela(WidgetTester tester, Size tela) {
    tester.view.physicalSize = tela;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<SessaoDemo> abrir(WidgetTester tester, {required Size tela, Perfil perfil = Perfil.colaborador}) async {
    definirTela(tester, tela);
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: perfil);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/inicio'));
    await tester.pumpAndSettle();
    return s;
  }

  double larguraDoMenu(WidgetTester tester) {
    final menu = find.ancestor(
      of: find.byType(LfItemRecolherMenu),
      matching: find.byWidgetPredicate((w) {
        if (w is! Container) return false;
        final largura = w.constraints?.maxWidth;
        return largura == LfMedidas.menuLargura || largura == LfMedidas.menuRecolhido;
      }),
    ).first;
    return tester.getSize(menu).width;
  }

  double alturaDoTopo(WidgetTester tester) {
    final topo = find.byWidgetPredicate((w) {
      if (w is! Container) return false;
      final altura = w.constraints?.maxHeight;
      if (altura != LfMedidas.topoDesktop && altura != LfMedidas.topoCompacto) return false;
      final decoracao = w.decoration;
      return decoracao is BoxDecoration && decoracao.gradient is LinearGradient;
    });
    return tester.getSize(topo).height;
  }

  testWidgets('item alterna o menu 228 ↔ 64 e o topo mantém a altura e o perfil', (tester) async {
    final s = await abrir(tester, tela: const Size(1440, 900));
    expect(larguraDoMenu(tester), LfMedidas.menuLargura);
    expect(alturaDoTopo(tester), LfMedidas.topoDesktop);
    expect(tester.getTopLeft(find.text(s.eu.nome).first).dy, lessThan(110));

    final busca = tester.getCenter(find.text('Buscar pessoas e comunicados')).dx;
    final intranet = tester.getCenter(find.text('Intranet')).dx;
    final ajuda = tester.getCenter(find.byIcon(Icons.help_outline)).dx;
    final sino = tester.getCenter(find.byIcon(Icons.notifications_none)).dx;
    expect(busca, lessThan(intranet));
    expect(intranet, lessThan(ajuda));
    expect(ajuda, lessThan(sino));

    final handle = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.byType(LfItemRecolherMenu)).getSemanticsData().flagsCollection.isButton,
      isTrue,
    );
    handle.dispose();

    await tester.tap(find.text('Recolher menu'));
    await tester.pumpAndSettle();
    expect(larguraDoMenu(tester), LfMedidas.menuRecolhido);
    expect(alturaDoTopo(tester), LfMedidas.topoDesktop);
    expect(tester.getTopLeft(find.text(s.eu.nome).first).dy, lessThan(110));
    expect(find.text('Recolher menu'), findsNothing);
    expect(find.byTooltip('Abrir menu'), findsOneWidget);

    await tester.tap(find.descendant(of: find.byType(LfItemRecolherMenu), matching: find.byIcon(Icons.menu)));
    await tester.pumpAndSettle();
    expect(larguraDoMenu(tester), LfMedidas.menuLargura);
    expect(find.text('Recolher menu'), findsOneWidget);
  });

  testWidgets('abaixo de pontoDesktop o item de recolher não abre o menu', (tester) async {
    await abrir(tester, tela: const Size(900, 800));
    expect(larguraDoMenu(tester), LfMedidas.menuRecolhido);
    expect(find.text('Recolher menu'), findsNothing);
    await tester.tap(find.descendant(of: find.byType(LfItemRecolherMenu), matching: find.byIcon(Icons.menu)));
    await tester.pumpAndSettle();
    expect(larguraDoMenu(tester), LfMedidas.menuRecolhido);
  });

  Size tamanhoDoCorpo(WidgetTester tester) {
    final coluna = find.ancestor(of: find.text('corpo grande'), matching: find.byType(Column)).first;
    return tester.getSize(coluna);
  }

  Future<void> abrirGrande(WidgetTester tester, {Size tela = const Size(1440, 900), List<Widget>? botoes, String corpo = 'corpo grande'}) async {
    definirTela(tester, tela);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(builder: (context) {
          return LfBotao(
            rotulo: 'Abrir',
            aoTocar: () => lfAbrirModal(context, grande: true, titulo: 'Intranet', corpo: Text(corpo), botoes: botoes),
          );
        }),
      ),
    ));
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
  }

  testWidgets('modal grande: corpo sem rolagem, margem 32, fecha por Fechar, Esc e clique fora', (tester) async {
    await abrirGrande(tester);
    expect(find.ancestor(of: find.text('corpo grande'), matching: find.byType(Expanded)), findsOneWidget);
    expect(find.ancestor(of: find.text('corpo grande'), matching: find.byType(SingleChildScrollView)), findsNothing);
    expect(find.byIcon(Icons.close), findsNothing);
    expect(tester.widget<Text>(find.text('Intranet')).style?.color, Colors.white);
    final corpo = tamanhoDoCorpo(tester);
    expect(corpo.width, closeTo(1440 - 64, 1));
    expect(corpo.height, closeTo(900 - 64, 1));

    await tester.tap(find.text('Fechar'));
    await tester.pumpAndSettle();
    expect(find.text('Intranet'), findsNothing);

    await abrirGrande(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Intranet'), findsNothing);

    await abrirGrande(tester);
    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();
    expect(find.text('Intranet'), findsNothing);
  });

  testWidgets('modal grande no celular ocupa a tela toda, sem canto', (tester) async {
    await abrirGrande(tester, tela: const Size(390, 800));
    final tamanho = tamanhoDoCorpo(tester);
    expect(tamanho.width, closeTo(390, 1));
    expect(tamanho.height, closeTo(800, 1));
    final forma = tester.widget<Dialog>(find.byType(Dialog)).shape! as RoundedRectangleBorder;
    expect(forma.borderRadius.resolve(TextDirection.ltr).topLeft.x, 0);
  });

  testWidgets('modal grande aceita a lista de botões do rodapé', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(builder: (context) {
          return LfBotao(
            rotulo: 'Abrir',
            aoTocar: () => lfAbrirModal(
              context,
              grande: true,
              titulo: 'Intranet',
              corpo: const Text('corpo grande'),
              botoes: [
                LfBotao.contorno(rotulo: 'Fechar', aoTocar: () => Navigator.of(context).pop()),
                LfBotao(rotulo: 'Outro', aoTocar: () {}),
              ],
            ),
          );
        }),
      ),
    ));
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    expect(find.text('Fechar'), findsOneWidget);
    expect(find.text('Outro'), findsOneWidget);
    expect(find.text('Cancelar'), findsNothing);
    expect(find.text('Confirmar'), findsNothing);
  });

  testWidgets('modal de 480 continua com no máximo 480', (tester) async {
    definirTela(tester, const Size(1440, 900));
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(builder: (context) {
          return LfBotao(
            rotulo: 'Abrir',
            aoTocar: () => lfAbrirModal(context, titulo: 'Pequeno', corpo: const Text('corpo 480')),
          );
        }),
      ),
    ));
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    expect(find.ancestor(of: find.text('corpo 480'), matching: find.byType(SingleChildScrollView)), findsOneWidget);
    final caixa = find.descendant(
      of: find.byType(Dialog),
      matching: find.byWidgetPredicate((w) => w is ConstrainedBox && w.constraints.maxWidth == 480),
    );
    expect(tester.getSize(caixa).width, lessThanOrEqualTo(480));
    expect(tester.getSize(caixa).width, greaterThan(200));
  });
}
