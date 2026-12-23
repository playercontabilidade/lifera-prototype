import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/app/rotas.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/design_system/lf.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';
import 'package:lifera/dados/modelos.dart';
import 'package:lifera/dados/ponto/espelho_ponto.dart';
import 'package:lifera/dados/ponto/ponto_exemplos.dart';
import 'package:lifera/modulos/espelho/espelho_batida.dart';
import 'package:lifera/modulos/espelho/espelho_tela.dart';

SessaoDemo _sessao(Perfil p) => SessaoDemo(empresa: Exemplos.construtora, perfil: p);

String _rotuloPessoa(Pessoa p) => '${p.nome} · ${p.cargo} · ${p.departamento}';

Future<void> _abrir(WidgetTester tester, SessaoDemo s, {Size tamanho = const Size(1440, 3200), String rota = '/espelho'}) async {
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
  await tester.pumpWidget(LiferaApp(key: UniqueKey(), sessao: s, inicial: rota));
  await tester.pumpAndSettle();
}

/// Seletor "Colaborador" da tela (não os da barra demo).
Finder _campoColaborador() => find.descendant(
      of: find.byType(EspelhoTela),
      matching: find.byWidgetPredicate((w) => w is LfSelecao),
    );

Future<void> _abrirSelecao(WidgetTester tester, String rotuloAtual) async {
  await tester.tap(find.descendant(of: _campoColaborador(), matching: find.text(rotuloAtual)).last);
  await tester.pumpAndSettle();
}

Future<void> _fecharPopover(WidgetTester tester) async {
  await tester.tapAt(const Offset(8, 8));
  await tester.pumpAndSettle();
}

/// Confirma se [opcao] aparece na lista do seletor (usa a busca do popover).
Future<bool> _opcaoVisivel(WidgetTester tester, String rotuloAtual, String opcao) async {
  await _abrirSelecao(tester, rotuloAtual);
  final busca = find.widgetWithText(TextField, 'Buscar');
  expect(busca, findsOneWidget);
  await tester.enterText(busca, opcao);
  await tester.pumpAndSettle();
  final achou = find
      .descendant(
        of: _campoColaborador(),
        matching: find.byWidgetPredicate((w) => w is Text && w.data == opcao),
      )
      .evaluate()
      .isNotEmpty;
  await _fecharPopover(tester);
  return achou;
}

Future<void> _escolher(WidgetTester tester, String rotuloAtual, String opcao) async {
  await _abrirSelecao(tester, rotuloAtual);
  final busca = find.widgetWithText(TextField, 'Buscar');
  if (busca.evaluate().isNotEmpty) {
    await tester.enterText(busca, opcao);
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: _campoColaborador(), matching: find.byWidgetPredicate((w) => w is Text && w.data == opcao)).last);
    await tester.pumpAndSettle();
    return;
  }
  await tester.tap(find.text(opcao).last);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('10. /espelho liberado para os 4 perfis', () {
    for (final p in Perfil.values) {
      expect(redirecionar('/espelho', _sessao(p)), isNull, reason: p.rotulo);
    }
  });

  testWidgets('10b. /espelho abre a tela (não Em construção) nos 4 perfis', (tester) async {
    for (final p in Perfil.values) {
      await _abrir(tester, _sessao(p));
      expect(find.byType(EspelhoTela), findsOneWidget);
      expect(find.text('Em construção'), findsNothing);
      expect(find.text('Espelho de ponto'), findsWidgets);
    }
  });

  testWidgets('11. Colaborador: sem abas, sem Colaborador, herói Meu espelho', (tester) async {
    final s = _sessao(Perfil.colaborador);
    await _abrir(tester, s);
    expect(find.text('Espelho'), findsNothing);
    expect(find.text('Inconsistências'), findsNothing);
    expect(_campoColaborador(), findsNothing);
    expect(find.text('PONTO · MEU ESPELHO'), findsOneWidget);
    expect(find.textContaining(s.eu.primeiroNome), findsWidgets);
  });

  testWidgets('12. Gestor vê só a equipe; RH vê todos com controlePonto', (tester) async {
    final gestor = _sessao(Perfil.gestor);
    await _abrir(tester, gestor);
    expect(find.descendant(of: _campoColaborador(), matching: find.text('Colaborador')), findsOneWidget);

    final daEquipe = [
      gestor.eu,
      for (final p in gestor.pessoas)
        if (p.id != gestor.eu.id && p.gestorId == gestor.eu.id && p.controlePonto) p,
    ];
    final fora = [
      for (final p in gestor.pessoas)
        if (p.controlePonto && !daEquipe.any((e) => e.id == p.id)) p,
    ];
    expect(daEquipe, isNotEmpty);
    expect(fora, isNotEmpty);

    final rotuloEu = _rotuloPessoa(gestor.eu);
    for (final p in daEquipe) {
      expect(await _opcaoVisivel(tester, rotuloEu, _rotuloPessoa(p)), isTrue, reason: 'deveria listar ${p.nome}');
    }
    // Amostra de quem não é da equipe.
    expect(await _opcaoVisivel(tester, rotuloEu, _rotuloPessoa(fora.first)), isFalse, reason: 'não deveria listar ${fora.first.nome}');

    final nGestor = daEquipe.length;

    final rh = _sessao(Perfil.rh);
    await _abrir(tester, rh);
    final comPonto = [for (final p in rh.pessoas) if (p.controlePonto) p]..sort((a, b) => a.nome.compareTo(b.nome));
    expect(comPonto.length, greaterThan(nGestor));
    expect(find.descendant(of: _campoColaborador(), matching: find.text('Colaborador')), findsOneWidget);

    // Padrão do seletor RH = primeira com controlePonto (ordem alfabética).
    final rotuloRh = _rotuloPessoa(comPonto.first);
    expect(await _opcaoVisivel(tester, rotuloRh, _rotuloPessoa(fora.first)), isTrue, reason: 'RH lista quem o gestor não vê');
  });

  testWidgets('13. Filtrar aplica a pessoa; sem Filtrar o herói não muda', (tester) async {
    final s = _sessao(Perfil.rh);
    final comPonto = [for (final p in s.pessoas) if (p.controlePonto) p]..sort((a, b) => a.nome.compareTo(b.nome));
    expect(comPonto.length, greaterThanOrEqualTo(2));
    final primeira = comPonto.first;
    final segunda = comPonto[1];
    await _abrir(tester, s);
    expect(find.text('PONTO · ESPELHO DE ${primeira.primeiroNome.toUpperCase()}'), findsOneWidget);

    await _escolher(tester, _rotuloPessoa(primeira), _rotuloPessoa(segunda));
    expect(find.text('PONTO · ESPELHO DE ${primeira.primeiroNome.toUpperCase()}'), findsOneWidget, reason: 'sem Filtrar o herói fica');

    await tester.tap(find.text('Filtrar'));
    await tester.pumpAndSettle();
    expect(find.text('PONTO · ESPELHO DE ${segunda.primeiroNome.toUpperCase()}'), findsOneWidget);
  });

  testWidgets('14. data inicial depois da final: erro; herói não muda', (tester) async {
    final s = _sessao(Perfil.rh);
    await _abrir(tester, s);
    final heroiAntes = find.textContaining('PONTO · ESPELHO DE');
    expect(heroiAntes, findsOneWidget);
    final textoHeroi = (heroiAntes.evaluate().first.widget as Text).data;

    final datas = find.byType(LfCampoData);
    final ini = find.descendant(of: datas.at(0), matching: find.byType(EditableText));
    final fim = find.descendant(of: datas.at(1), matching: find.byType(EditableText));
    await tester.enterText(ini, '20/12/2026');
    await tester.enterText(fim, '01/12/2026');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Filtrar'));
    await tester.pumpAndSettle();
    expect(find.text('A data inicial precisa ser antes da final'), findsOneWidget);
    expect(find.text(textoHeroi!), findsOneWidget);
  });

  testWidgets('15. tocar numa pílula mostra a hora hh:mm:ss e o NSR no painel', (tester) async {
    final s = _sessao(Perfil.rh);
    await _abrir(tester, s);
    final pessoa = ([for (final p in s.pessoas) if (p.controlePonto) p]..sort((a, b) => a.nome.compareTo(b.nome))).first;
    final hoje = Exemplos.hoje;
    final ini = DateTime(hoje.year, hoje.month, hoje.day).subtract(const Duration(days: 29));
    final doPeriodo = [
      for (final m in s.marcacoes)
        if (m.pessoaId == pessoa.id && !m.quando.isBefore(ini) && !m.quando.isAfter(DateTime(hoje.year, hoje.month, hoje.day, 23, 59, 59))) m,
    ]..sort((a, b) => a.quando.compareTo(b.quando));
    expect(doPeriodo.length, greaterThan(1));
    final alvo = doPeriodo.first; // não é a mais recente (padrão do painel)
    final dica = alvo.ajustada ? 'Inserida por ajuste · NSR ${alvo.nsr}' : 'NSR ${alvo.nsr} · ver detalhes';
    await tester.ensureVisible(find.byTooltip(dica));
    await tester.tap(find.byTooltip(dica));
    await tester.pumpAndSettle();
    final painel = find.byType(EspelhoBatida);
    expect(find.descendant(of: painel, matching: find.text(horaSeg(alvo.quando))), findsOneWidget);
    expect(find.descendant(of: painel, matching: find.text('${alvo.nsr}')), findsOneWidget);
  });

  testWidgets('16. ajustada: pílula com * e selo; comum: selos de validação; sem Image', (tester) async {
    final s = _sessao(Perfil.rh);
    await _abrir(tester, s);
    final ajustada = find.byWidgetPredicate((w) => w is Tooltip && (w.message?.startsWith('Inserida por ajuste') ?? false));
    expect(ajustada, findsWidgets);
    expect(find.descendant(of: ajustada.first, matching: find.textContaining('*')), findsOneWidget);
    await tester.ensureVisible(ajustada.first);
    await tester.tap(ajustada.first);
    await tester.pumpAndSettle();
    final painel = find.byType(EspelhoBatida);
    expect(find.descendant(of: painel, matching: find.text('Inserida por ajuste')), findsOneWidget);
    expect(find.descendant(of: painel, matching: find.text('Rosto confirmado')), findsNothing);
    expect(find.descendant(of: painel, matching: find.byType(Image)), findsNothing);

    final comum = find.byWidgetPredicate((w) => w is Tooltip && (w.message?.contains('ver detalhes') ?? false));
    await tester.ensureVisible(comum.first);
    await tester.tap(comum.first);
    await tester.pumpAndSettle();
    expect(find.descendant(of: painel, matching: find.text('Rosto confirmado')), findsOneWidget);
    expect(find.descendant(of: painel, matching: find.text('Dentro do raio')), findsOneWidget);
    expect(find.descendant(of: painel, matching: find.byType(Image)), findsNothing);
  });

  testWidgets('17. cobertura no RH; pedir ajuste no Colaborador; folga sem ícone', (tester) async {
    final rh = _sessao(Perfil.rh);
    await _abrir(tester, rh);
    final cob = find.byTooltip('Registrar cobertura');
    expect(cob, findsWidgets);
    final linha = find.ancestor(of: cob.first, matching: find.byType(Row)).first;
    final dataLinha = tester
        .widgetList<Text>(find.descendant(of: linha, matching: find.byType(Text)))
        .map((t) => t.data)
        .whereType<String>()
        .firstWhere((t) => RegExp(r'^\d{2}/\d{2}/\d{4}$').hasMatch(t));
    final pessoa = ([for (final p in rh.pessoas) if (p.controlePonto) p]..sort((a, b) => a.nome.compareTo(b.nome))).first;
    await tester.tap(cob.first);
    await tester.pumpAndSettle();
    expect(find.text('Nova substituição'), findsOneWidget);
    expect(find.text('Cobertura por ausência'), findsWidgets);
    expect(find.text(dataLinha), findsWidgets);
    expect(find.text(pessoa.nome), findsWidgets);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    final folga = find.text('Folga').first;
    final linhaFolga = find.ancestor(of: folga, matching: find.byType(Row)).first;
    expect(find.descendant(of: linhaFolga, matching: find.byTooltip('Registrar cobertura')), findsNothing);
    expect(find.descendant(of: linhaFolga, matching: find.byTooltip('Pedir ajuste de ponto')), findsNothing);

    final colab = _sessao(Perfil.colaborador);
    await _abrir(tester, colab);
    expect(find.byTooltip('Registrar cobertura'), findsNothing);
    final ajuste = find.byTooltip('Pedir ajuste de ponto');
    expect(ajuste, findsWidgets);
    final linhaAj = find.ancestor(of: ajuste.first, matching: find.byType(Row)).first;
    final dataAj = tester
        .widgetList<Text>(find.descendant(of: linhaAj, matching: find.byType(Text)))
        .map((t) => t.data)
        .whereType<String>()
        .firstWhere((t) => RegExp(r'^\d{2}/\d{2}/\d{4}$').hasMatch(t));
    await tester.tap(ajuste.first);
    await tester.pumpAndSettle();
    expect(find.text('No app, abre "Pedir ajuste de ponto" com a data $dataAj.'), findsOneWidget);

    final folgaC = find.text('Folga').first;
    final linhaFolgaC = find.ancestor(of: folgaC, matching: find.byType(Row)).first;
    expect(find.descendant(of: linhaFolgaC, matching: find.byTooltip('Pedir ajuste de ponto')), findsNothing);
    expect(find.descendant(of: linhaFolgaC, matching: find.byTooltip('Registrar cobertura')), findsNothing);
  });

  testWidgets('18. Desconsiderar só na gestão; confirmar mostra o aviso', (tester) async {
    await _abrir(tester, _sessao(Perfil.colaborador));
    expect(find.text('Desconsiderar marcação'), findsNothing);
    expect(find.text('Só para a gestão'), findsNothing);

    await _abrir(tester, _sessao(Perfil.rh));
    expect(find.text('Só para a gestão'), findsOneWidget);
    await tester.ensureVisible(find.text('Desconsiderar marcação'));
    await tester.tap(find.text('Desconsiderar marcação'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Desconsiderar a marcação de'), findsOneWidget);
    await tester.tap(find.text('Desconsiderar'));
    await tester.pumpAndSettle();
    expect(find.text('Protótipo: nada foi salvo'), findsOneWidget);
  });

  testWidgets('21. Substituições abre Nova substituição com Substituição programada', (tester) async {
    await _abrir(tester, _sessao(Perfil.rh), rota: '/substituicoes');
    await tester.tap(find.text('Nova substituição'));
    await tester.pumpAndSettle();
    expect(find.text('Nova substituição'), findsWidgets);
    expect(find.text('Substituição programada'), findsWidgets);
  });

  testWidgets('19. Imprimir folha abre a prévia; Baixar PDF mostra o aviso', (tester) async {
    final s = _sessao(Perfil.admin);
    await _abrir(tester, s);
    final primeira = ([...s.pessoas.where((p) => p.controlePonto)]..sort((a, b) => a.nome.compareTo(b.nome))).first;
    final hoje = Exemplos.hoje;
    final inicio = DateTime(hoje.year, hoje.month, hoje.day).subtract(const Duration(days: 29));
    final fim = DateTime(hoje.year, hoje.month, hoje.day);
    final resumo = calcularEspelho(
      pessoa: primeira,
      inicio: inicio,
      fim: fim,
      hoje: hoje,
      escalas: s.escalas,
      vigencias: s.vigenciasEscala,
      feriados: s.feriados,
      marcacoes: s.marcacoes,
      saldoAnterior: PontoExemplos.saldoBancoAnterior,
    );
    final escalas = resumo.escalasPeriodo.length;

    await tester.tap(find.text('Imprimir folha'));
    await tester.pumpAndSettle();
    expect(find.text('FOLHA INDIVIDUAL DE PRESENÇA'), findsOneWidget);
    // Tabelas da folha: uma por escala, mais horário e totais.
    expect(find.descendant(of: find.byType(Dialog), matching: find.byType(Table)), findsNWidgets(escalas + 2));
    for (final par in resumo.escalasPeriodo) {
      expect(find.textContaining('${par.$2.nome} ·'), findsWidgets);
    }

    await tester.tap(find.text('Baixar PDF'));
    await tester.pumpAndSettle();
    expect(find.text('No protótipo o PDF não é gerado; o app real baixa o arquivo.'), findsOneWidget);
  });

  testWidgets('20. Sem overflow em 375, 1440, 2560 e com a prévia em 1440', (tester) async {
    // A fonte de teste alarga as letras. Com DM Sans, a linha de hoje fica igual ao mockup
    // e passa 5,1 px da coluna DIA de 132. Levi, 2026-12-21: manter o mockup e registrar esse estouro.
    Future<void> fonte(String familia, String arquivo) async {
      final bytes = File('test/fonts/$arquivo').readAsBytesSync();
      final loader = FontLoader(familia)..addFont(Future.value(ByteData.sublistView(Uint8List.fromList(bytes))));
      await loader.load();
    }

    await fonte('DMSans_regular', 'DMSans-Regular.ttf');
    await fonte('DMSans_600', 'DMSans-SemiBold.ttf');
    await fonte('DMSans_700', 'DMSans-Bold.ttf');

    final erros = <String>[];
    final antigo = FlutterError.onError;
    // O estouro de 5,1 px volta a ser reportado no dispose, depois do expect.
    FlutterError.onError = (d) => erros.add(d.exceptionAsString());
    addTearDown(() => FlutterError.onError = antigo);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Future<void> abrir(Size tamanho) async {
      tester.view.physicalSize = tamanho;
      tester.view.devicePixelRatio = 1;
      // Sem este pump, a primeira medida ainda usa a largura anterior e acusa overflow falso.
      await tester.pump();
      await tester.pumpWidget(LiferaApp(key: UniqueKey(), sessao: _sessao(Perfil.admin), inicial: '/espelho'));
      await tester.pumpAndSettle();
    }

    final vistos = <String, List<String>>{};
    for (final largura in [375.0, 1440.0, 2560.0]) {
      erros.clear();
      await abrir(Size(largura, 3200));
      vistos['$largura'] = [...erros];
    }
    // A spec-base (C10) já mediu: os 63 px do topo azul em 375 são da fonte de teste; no navegador o topo cabe.
    const topoTeste = 'A RenderFlex overflowed by 63 pixels on the right.';
    const diaHoje = 'A RenderFlex overflowed by 5.1 pixels on the right.';
    for (final e in vistos.entries) {
      final resto = e.value.where((m) => m != diaHoje && !(e.key == '375.0' && m == topoTeste)).toList();
      if (e.key == '375.0') expect(e.value.where((m) => m == topoTeste).length, lessThanOrEqualTo(1));
      expect(resto, isEmpty, reason: 'overflow em ${e.key}: ${e.value}');
    }

    erros.clear();
    await abrir(const Size(1440, 3200));
    await tester.tap(find.text('Imprimir folha'));
    await tester.pumpAndSettle();
    expect(find.text('FOLHA INDIVIDUAL DE PRESENÇA'), findsOneWidget);
    expect(erros.where((m) => m != diaHoje), isEmpty, reason: 'overflow com a prévia: $erros');
  });
}
