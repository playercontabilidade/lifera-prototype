import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/design_system/lf.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';
import 'package:lifera/dados/modelos.dart';
import 'package:lifera/dados/ponto/espelho_abas.dart';
import 'package:lifera/modulos/espelho/espelho_tela.dart';

SessaoDemo _sessao(Perfil p) => SessaoDemo(empresa: Exemplos.construtora, perfil: p);

Future<void> _abrir(WidgetTester tester, SessaoDemo s, {Size tamanho = const Size(1440, 3200)}) async {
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
  await tester.pumpWidget(LiferaApp(key: UniqueKey(), sessao: s, inicial: '/espelho'));
  await tester.pumpAndSettle();
}

Finder _campo(String rotulo) => find.descendant(
      of: find.byType(EspelhoTela),
      matching: find.byWidgetPredicate((w) => w is LfSelecao && w.rotulo == rotulo),
    );

List<Pessoa> _opcoesAdmin(SessaoDemo s) =>
    [for (final p in s.pessoas) if (p.controlePonto) p]..sort((a, b) => a.nome.compareTo(b.nome));

List<InconsistenciaDia> _mes(SessaoDemo s, List<Pessoa> pessoas) {
  final hoje = Exemplos.hoje;
  return inconsistenciasDoPeriodo(
    pessoas: pessoas,
    inicio: DateTime(hoje.year, hoje.month, 1),
    fim: DateTime(hoje.year, hoje.month + 1, 0),
    hoje: hoje,
    escalas: s.escalas,
    vigencias: s.vigenciasEscala,
    feriados: s.feriados,
    marcacoes: s.marcacoes,
    ciencias: s.ciencias,
  );
}

Future<void> _escolherUsuario(WidgetTester tester, String nome) async {
  await tester.tap(find.descendant(of: _campo('Usuário'), matching: find.text('Todos')));
  await tester.pumpAndSettle();
  await tester.enterText(find.widgetWithText(TextField, 'Buscar'), nome);
  await tester.pumpAndSettle();
  await tester.tap(find.descendant(of: _campo('Usuário'), matching: find.byWidgetPredicate((w) => w is Text && w.data == nome)).last);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('6. Colaborador: sem Inconsistências, Sincronização e Ciências', (tester) async {
    await _abrir(tester, _sessao(Perfil.colaborador));
    expect(find.text('Inconsistências'), findsNothing);
    expect(find.text('Sincronização'), findsNothing);
    expect(find.text('Ciências'), findsNothing);
  });

  testWidgets('7. Admin em Inconsistências: filtro e sem Próximo mockup', (tester) async {
    await _abrir(tester, _sessao(Perfil.admin));
    await tester.tap(find.text('Inconsistências'));
    await tester.pumpAndSettle();
    expect(find.text('Colaborador'), findsWidgets);
    expect(find.text('Departamento'), findsOneWidget);
    expect(find.text('Todos'), findsWidgets);
    expect(find.text('Próximo mockup'), findsNothing);
    expect(find.text('DIA ABERTO'), findsOneWidget);
  });

  testWidgets('8. Departamento só muda a lista depois de Filtrar', (tester) async {
    final s = _sessao(Perfil.admin);
    final pessoas = _opcoesAdmin(s);
    final lista = _mes(s, pessoas);
    expect(lista, isNotEmpty);
    final departamentos = <String>[];
    for (final p in pessoas) {
      if (!departamentos.contains(p.departamento)) departamentos.add(p.departamento);
    }
    final alvo = departamentos.firstWhere((d) => lista.any((i) => i.pessoa.departamento != d));
    final deFora = lista.firstWhere((i) => i.pessoa.departamento != alvo).pessoa.nome;

    await _abrir(tester, s);
    await tester.tap(find.text('Inconsistências'));
    await tester.pumpAndSettle();
    expect(find.text(deFora), findsWidgets);

    await tester.tap(find.descendant(of: _campo('Departamento'), matching: find.text('Todos')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(alvo).last);
    await tester.pumpAndSettle();
    expect(find.text(deFora), findsWidgets);

    await tester.tap(find.text('Filtrar'));
    await tester.pumpAndSettle();
    expect(find.text(deFora), findsNothing);
  });

  testWidgets('9. Toque num dia mostra Dia aberto e AUSENTE ou OK', (tester) async {
    await _abrir(tester, _sessao(Perfil.admin));
    await tester.tap(find.text('Inconsistências'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Referência').first);
    await tester.pumpAndSettle();
    expect(find.text('DIA ABERTO'), findsOneWidget);
    expect(find.text('AUSENTE').evaluate().isNotEmpty || find.text('OK').evaluate().isNotEmpty, isTrue);
  });

  testWidgets('10. Sincronização continua Próximo mockup', (tester) async {
    await _abrir(tester, _sessao(Perfil.admin));
    await tester.tap(find.text('Sincronização'));
    await tester.pumpAndSettle();
    expect(find.text('Próximo mockup'), findsOneWidget);
    expect(find.text('Voltar ao Espelho'), findsOneWidget);
  });

  testWidgets('11. Ciências: Usuário, Inconsistências de ponto e comprovante com hash abreviado', (tester) async {
    await _abrir(tester, _sessao(Perfil.admin));
    await tester.tap(find.text('Ciências'));
    await tester.pumpAndSettle();
    expect(_campo('Usuário'), findsOneWidget);
    expect(find.text('Próximo mockup'), findsNothing);
    expect(find.text('Inconsistências de ponto'), findsWidgets);

    await tester.tap(find.text('Inconsistências de ponto').first);
    await tester.pumpAndSettle();
    expect(find.text('COMPROVANTE'), findsOneWidget);
    expect(find.textContaining('a1b2c3d4e5f6'), findsOneWidget);
    expect(find.textContaining('345678'), findsOneWidget);
  });

  testWidgets('12. Ciências: gestor não vê quem não é da equipe', (tester) async {
    final s = _sessao(Perfil.gestor);
    final daEquipe = [
      s.eu,
      for (final p in s.pessoas)
        if (p.id != s.eu.id && p.gestorId == s.eu.id && p.controlePonto) p,
    ];
    final foraComCiencia = [
      for (final c in s.ciencias)
        if (!daEquipe.any((p) => p.id == c.pessoaId)) s.pessoa(c.pessoaId)!,
    ];
    expect(foraComCiencia, isNotEmpty, reason: 'o teste precisa de uma ciência fora da equipe');
    final fora = foraComCiencia.first;

    await _abrir(tester, s);
    await tester.tap(find.text('Ciências'));
    await tester.pumpAndSettle();
    // O nome do usuário logado aparece no topo da casca: a checagem fica dentro do Espelho.
    expect(find.descendant(of: find.byType(EspelhoTela), matching: find.text(fora.nome)), findsNothing);

    await tester.tap(find.descendant(of: _campo('Usuário'), matching: find.text('Todos')));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Buscar'), fora.nome);
    await tester.pumpAndSettle();
    // find.text também casa com o campo de busca (EditableText): checa só os itens da lista.
    expect(
      find.descendant(of: _campo('Usuário'), matching: find.byWidgetPredicate((w) => w is Text && w.data == fora.nome)),
      findsNothing,
    );
  });

  testWidgets('13. Limpar devolve Todos nos dois seletores de Ciências', (tester) async {
    final s = _sessao(Perfil.admin);
    final alvo = s.pessoa(s.ciencias.first.pessoaId)!;
    await _abrir(tester, s);
    await tester.tap(find.text('Ciências'));
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(of: _campo('Departamento'), matching: find.text('Todos')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(alvo.departamento).last);
    await tester.pumpAndSettle();
    await _escolherUsuario(tester, alvo.nome);

    await tester.tap(find.text('Filtrar'));
    await tester.pumpAndSettle();
    expect(find.descendant(of: _campo('Usuário'), matching: find.text(alvo.nome)), findsOneWidget);
    expect(find.descendant(of: _campo('Departamento'), matching: find.text(alvo.departamento)), findsOneWidget);

    await tester.tap(find.text('Limpar'));
    await tester.pumpAndSettle();
    expect(find.descendant(of: _campo('Usuário'), matching: find.text('Todos')), findsOneWidget);
    expect(find.descendant(of: _campo('Departamento'), matching: find.text('Todos')), findsOneWidget);
  });
}
