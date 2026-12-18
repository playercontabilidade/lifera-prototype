import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/core/acesso/acesso.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/casca/lf_casca.dart';
import 'package:lifera/core/design_system/lf.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';

/// Segunda tela (reunião de 2026-12-14): a Intranet sai do menu lateral e vira um espaço próprio.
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

  testWidgets('(a) no Início o botão "Intranet" fica no topo, ao lado da Ajuda, e o menu não tem módulo dela', (tester) async {
    await abrir(tester, Exemplos.construtora, Perfil.colaborador);
    expect(find.text('Intranet'), findsOneWidget);
    // Pedido do Levi (2026-12-14): o botão está no topo (acima do menu), à esquerda do "?".
    expect(tester.getTopLeft(find.text('Intranet')).dy, lessThan(100));
    expect(tester.getCenter(find.text('Intranet')).dx, lessThan(tester.getCenter(find.byIcon(Icons.help_outline)).dx));
    expect(find.text(Modulo.galeria.rotuloMenu), findsNothing);
    expect(find.text(Modulo.biblioteca.rotuloMenu), findsNothing);
    // Os outros grupos continuam no menu.
    expect(find.text(Modulo.espelho.rotuloMenu), findsOneWidget);
    expect(find.text('Voltar ao Lifera'), findsNothing);
  });

  testWidgets('(b) entrar na Intranet abre o modal com o menu dela (R0b1)', (tester) async {
    await abrir(tester, Exemplos.construtora, Perfil.colaborador);
    await tester.tap(find.text('Intranet'));
    await tester.pumpAndSettle();
    // R0b1: modal próprio — ainda não remove o espaço antigo (R0b2).
    expect(find.text('Voltar ao Lifera'), findsNothing);
    expect(find.text('Fechar'), findsOneWidget);
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.byTooltip('Abrir menu')));
    await tester.pumpAndSettle();
    expect(find.text(Modulo.galeria.rotuloMenu), findsOneWidget);
    expect(find.text(Modulo.biblioteca.rotuloMenu), findsOneWidget);
    // O menu geral (Espelho) continua atrás do modal; o modal não o lista.
    expect(find.descendant(of: find.byType(Dialog), matching: find.text(Modulo.espelho.rotuloMenu)), findsNothing);
  });

  testWidgets('(c) Fechar devolve o menu geral', (tester) async {
    await abrir(tester, Exemplos.construtora, Perfil.colaborador);
    await tester.tap(find.text('Intranet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fechar'));
    await tester.pumpAndSettle();
    expect(find.text('Fechar'), findsNothing);
    expect(find.text(Modulo.galeria.rotuloMenu), findsNothing);
    expect(find.text('Intranet'), findsOneWidget);
    expect(find.text(Modulo.espelho.rotuloMenu), findsOneWidget);
  });

  testWidgets('(d) Rede Vida + Admin: o botão Intranet abre o modal com cadeados', (tester) async {
    await abrir(tester, Exemplos.redeVida, Perfil.admin);
    // R0c: o botão é só texto. O cadeado fica no modal, não no botão.
    final botao = find.text('Intranet').first;
    await tester.tap(botao);
    await tester.pumpAndSettle();
    expect(find.text('Voltar ao Lifera'), findsNothing);
    expect(find.text('O que sua empresa ganha'), findsOneWidget);
    expect(find.text('Fechar'), findsOneWidget);
    expect(find.text('Falar com vendas'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsWidgets);
  });

  testWidgets('(e) o contador do item Intranet soma as pendências dos módulos dela', (tester) async {
    final s = await abrir(tester, Exemplos.construtora, Perfil.admin);
    final soma = pendenciasIntranet(s);
    expect(soma, greaterThan(0));
    final item = find.ancestor(of: find.text('Intranet').first, matching: find.byType(Row)).first;
    expect(find.descendant(of: item, matching: find.byType(LfQtd)), findsOneWidget);
    expect(find.descendant(of: item, matching: find.text(LfQtd.texto(soma))), findsOneWidget);
  });

  test('(f) R0b2: o menu geral não lista módulos da Intranet', () {
    // Galeria/Biblioteca só aparecem no modal; noEspacoIntranet saiu na R0b2.
    expect(Modulo.galeria.grupo.name, 'intranet');
    expect(Modulo.biblioteca.grupo.name, 'intranet');
  });

  testWidgets('(g) Admin: Intranet não aparece no menu lateral; a configuração fica no modal', (tester) async {
    await abrir(tester, Exemplos.construtora, Perfil.admin);
    expect(find.text('Intranet'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Intranet')).dy, lessThan(100));
    final admin = itensDoMenu(SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin))
        .firstWhere((g) => g.$1 == GrupoMenu.admin)
        .$2
        .map((i) => i.$1);
    expect(admin, isNot(contains(Modulo.adminIntranet)));
    await tester.tap(find.text('Intranet'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.byTooltip('Abrir menu')));
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byType(Dialog), matching: find.text('Configurar a Intranet')), findsOneWidget);
  });
}
