import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/core/acesso/acesso.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/design_system/lf.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';
import 'package:lifera/dados/modelos.dart';
import 'package:lifera/modulos/intranet/inicio/foto_exemplo.dart';

// C9 (2026-12-11): o menu passou a mostrar contadores ("11", "1"…); procura o texto fora do contador do menu.
Finder _textoForaDoMenu(String t) => find.byElementPredicate(
    (e) => e.widget is Text && (e.widget as Text).data == t && e.findAncestorWidgetOfExactType<LfQtd>() == null);

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('módulos F11 contratados liberados na Horizonte', () {
    expect(Acesso.estado(Modulo.galeria, Perfil.colaborador, Exemplos.construtora), EstadoAcesso.liberado);
    expect(Acesso.estado(Modulo.agenda, Perfil.colaborador, Exemplos.construtora), EstadoAcesso.liberado);
    expect(Acesso.estado(Modulo.tarefas, Perfil.colaborador, Exemplos.construtora), EstadoAcesso.liberado);
    // 31 na F11; +2 no Ponto F4 e F5 (feriados, substituicoes), +1 na Intranet V2 (publicacoes) e +1 na V10 (adminIntranet), que as specs mandam criar.
    expect(Modulo.values.length, 35);
  });

  test('Vou participar soma 1 nos confirmados', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    final e = Exemplos.eventos().firstWhere((x) => x.id == 'e-hoje');
    final antes = s.confirmados(e);
    s.alternarPresenca(e.id);
    expect(s.confirmados(e), antes + 1);
  });

  testWidgets('(a) Galeria: álbum e visualizador', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/galeria'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confraternização de fim de ano 2025'));
    await tester.pumpAndSettle();
    expect(find.text('Galeria'), findsWidgets);
    await tester.tap(find.byType(FotoExemploImagem).first);
    await tester.pumpAndSettle();
    expect(find.textContaining('1 de'), findsOneWidget);
  });

  testWidgets('(b) Agenda: dia mostra eventos', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    final hojeEvt = Exemplos.eventos().firstWhere((x) => x.id == 'e-hoje');
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/agenda'));
    await tester.pumpAndSettle();
    // Seleciona o dia do evento de hoje (não outro dia do mês) e participa dele.
    await tester.tap(_textoForaDoMenu('${hojeEvt.data.day}').first);
    await tester.pumpAndSettle();
    expect(find.text(hojeEvt.titulo), findsWidgets);
    await tester.ensureVisible(find.widgetWithText(LfBotao, 'Vou participar').first);
    await tester.tap(find.widgetWithText(LfBotao, 'Vou participar').first);
    await tester.pumpAndSettle();
    expect(s.confirmados(hojeEvt), greaterThan(9));
  });

  testWidgets('(c) Salas: reservar e cancelar', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/agenda'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salas'));
    await tester.pumpAndSettle();
    final nova = s.novaReserva(salaIdx: 0, dia: DateTime(Exemplos.hoje.year, Exemplos.hoje.month, Exemplos.hoje.day), inicio: 17, fim: 18, assunto: 'Teste widget');
    s.reservar(nova);
    await tester.pumpAndSettle();
    expect(find.text('Teste widget'), findsWidgets);
    await tester.tap(find.text('Cancelar').last);
    await tester.pumpAndSettle();
    expect(find.text('Teste widget'), findsNothing);
  });

  testWidgets('Reservar com assunto vazio não fecha; preenchido reserva', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/agenda'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reservar sala'));
    await tester.pumpAndSettle();
    expect(find.text('Reservar Sala de reunião 1'), findsOneWidget);
    await tester.tap(find.text('Reservar'));
    await tester.pump();
    expect(find.text('Informe o assunto da reunião'), findsOneWidget);
    expect(find.text('Reservar Sala de reunião 1'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Reunião de teste');
    await tester.pump();
    await tester.tap(find.text('Reservar'));
    await tester.pumpAndSettle();
    expect(find.text('Informe o assunto da reunião'), findsNothing);
    expect(find.text('Reunião de teste'), findsWidgets);
  });

  test('(d) Quadro: Começar move para Fazendo', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    final pessoaId = Exemplos.emIntegracao(s.empresa)[1].$1;
    final tarefas = s.tarefasIntegracao(pessoaId);
    final paraComecar = tarefas.firstWhere((t) => s.statusTarefa(t.id, padrao: t.status) == StatusTarefa.aFazer);
    s.mudarTarefa(paraComecar.id, StatusTarefa.fazendo);
    expect(s.statusTarefa(paraComecar.id, padrao: paraComecar.status), StatusTarefa.fazendo);
  });

  testWidgets('(d) Tarefas: concluir aumenta N de M', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    final pessoaId = Exemplos.emIntegracao(s.empresa)[1].$1;
    final tarefas = s.tarefasIntegracao(pessoaId);
    final feitasAntes = tarefas.where((t) => s.statusTarefa(t.id, padrao: t.status) == StatusTarefa.feito).length;
    final pendente = tarefas.firstWhere((t) => t.responsavelId != null && s.statusTarefa(t.id, padrao: t.status) == StatusTarefa.aFazer);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/tarefas'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.bySemanticsLabel(pendente.titulo).first);
    await tester.tap(find.bySemanticsLabel(pendente.titulo).first);
    await tester.pumpAndSettle();
    expect(
      s.tarefasIntegracao(pessoaId).where((t) => s.statusTarefa(t.id, padrao: t.status) == StatusTarefa.feito).length,
      feitasAntes + 1,
    );
  });

  testWidgets('(e) colaborador não vê ações de gestão', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/agenda'));
    await tester.pumpAndSettle();
    expect(find.text('Novo evento'), findsNothing);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/galeria'));
    await tester.pumpAndSettle();
    expect(find.text('Novo álbum'), findsNothing);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/galeria/gal-1'));
    await tester.pumpAndSettle();
    expect(find.text('Aguardando aprovação'), findsNothing);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/tarefas'));
    await tester.pumpAndSettle();
    expect(find.text('Quadro'), findsNothing);
    expect(find.text('Editar modelo'), findsNothing);
  });
}