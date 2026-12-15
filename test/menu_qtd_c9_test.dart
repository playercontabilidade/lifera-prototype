import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/design_system/lf.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';
import 'package:lifera/dados/modelos.dart';

void main() {
  setUp(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<SessaoDemo> abrir(WidgetTester tester, Perfil perfil) async {
    tester.view.physicalSize = const Size(1440, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: perfil);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/inicio'));
    await tester.pumpAndSettle();
    return s;
  }

  testWidgets('(a) LfQtd mostra o número e 99+ acima de 99', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Row(children: [LfQtd(qtd: 7), LfQtd(qtd: 120)])));
    expect(find.text('7'), findsOneWidget);
    expect(find.text('99+'), findsOneWidget);
  });

  testWidgets('(b) Admin: Ajustes e justificativas tem 7 e o rótulo inteiro', (tester) async {
    final s = await abrir(tester, Perfil.admin);
    expect(s.pendenciasDoMenu(Modulo.ajustes), 7);
    final rotulo = find.text(Modulo.ajustes.rotuloMenu);
    expect(rotulo, findsOneWidget);
    final item = find.ancestor(of: rotulo, matching: find.byType(Row)).first;
    expect(find.descendant(of: item, matching: find.text('7')), findsOneWidget);
    // A fonte de teste desenha cada letra como um quadrado largo, então o corte real ("…") se confere no print
    // do navegador (prints-c9). Aqui: o rótulo aceita 2 linhas e o contador não rouba a largura toda.
    expect(tester.widget<Text>(rotulo).maxLines, 2);
    expect(tester.getSize(rotulo).width, greaterThan(100));
  });

  testWidgets('(c) módulo bloqueado (Avaliação) não tem contador', (tester) async {
    final s = await abrir(tester, Perfil.admin);
    expect(s.pendenciasDoMenu(Modulo.avaliacao), 0);
    final rotulo = find.text(Modulo.avaliacao.rotuloMenu);
    final item = find.ancestor(of: rotulo, matching: find.byType(Row)).first;
    expect(find.descendant(of: item, matching: find.byType(LfQtd)), findsNothing);
    expect(find.descendant(of: item, matching: find.byIcon(Icons.lock_outline)), findsOneWidget);
  });

  testWidgets('(d) colaborador: confirmar a leitura zera o contador de Comunicação', (tester) async {
    final s = await abrir(tester, Perfil.colaborador);
    // R0b2: módulos da Intranet no modal; menu vem recolhido.
    await tester.tap(find.text('Intranet'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.byTooltip('Abrir menu')));
    await tester.pumpAndSettle();
    // Na Horizonte o colaborador já confirmou os comunicados do exemplo; publica um novo que pede confirmação.
    s.publicar(Comunicado(
      id: 'c-teste-c9',
      titulo: 'Novo regulamento interno',
      resumo: 'Leia e confirme.',
      conteudo: 'Leia e confirme a leitura, por favor.',
      categoria: CategoriaComunicado.rh,
      autorId: s.pessoas.first.id,
      publicadoEm: Exemplos.hoje,
      exigeConfirmacao: true,
    ));
    await tester.pumpAndSettle();
    expect(s.pendenciasDoMenu(Modulo.comunicacao), 1);
    // Menu do modal usa o rótulo curto "Comunicação" (não o rotuloMenu longo do módulo).
    final rotuloCom = find.descendant(of: find.byType(Dialog), matching: find.text('Comunicação'));
    final itemAntes = find.ancestor(of: rotuloCom, matching: find.byType(Row)).first;
    expect(find.descendant(of: itemAntes, matching: find.text('1')), findsOneWidget);
    for (final c in s.comunicados.where((c) => c.exigeConfirmacao && !s.confirmou(c)).toList()) {
      s.confirmarLeitura(c.id);
    }
    await tester.pumpAndSettle();
    expect(s.pendenciasDoMenu(Modulo.comunicacao), 0);
    final item = find.ancestor(of: rotuloCom, matching: find.byType(Row)).first;
    expect(find.descendant(of: item, matching: find.byType(LfQtd)), findsNothing);
  });

  testWidgets('(e) leitor de tela: "Ajustes e justificativas, 7 pendentes"', (tester) async {
    final h = tester.ensureSemantics();
    await abrir(tester, Perfil.admin);
    expect(find.bySemanticsLabel('${Modulo.ajustes.rotulo}, 7 pendentes'), findsOneWidget);
    h.dispose();
  });
}
