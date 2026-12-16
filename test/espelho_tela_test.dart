import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/app/rotas.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/design_system/lf.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';
import 'package:lifera/dados/modelos.dart';
import 'package:lifera/modulos/espelho/espelho_tela.dart';

SessaoDemo _sessao(Perfil p) => SessaoDemo(empresa: Exemplos.construtora, perfil: p);

String _rotuloPessoa(Pessoa p) => '${p.nome} · ${p.cargo} · ${p.departamento}';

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
}
