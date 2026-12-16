import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/app/rotas.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/design_system/lf.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';
import 'package:lifera/modulos/substituicoes/substituicao_modal.dart';

SessaoDemo _sessao(Perfil p) => SessaoDemo(empresa: Exemplos.construtora, perfil: p);

Future<void> _abrir(WidgetTester tester, SessaoDemo s, String rota, {Size tamanho = const Size(1440, 2400)}) async {
  tester.view.physicalSize = tamanho;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(LiferaApp(sessao: s, inicial: rota));
  await tester.pumpAndSettle();
}

Finder _indicador(String nome) => find.byKey(ValueKey('ferias-ind-$nome'));

Future<void> _digitarData(WidgetTester tester, int indice, String texto) async {
  final campo = find.descendant(of: find.byType(LfCampoData).at(indice), matching: find.byType(EditableText));
  await tester.enterText(campo, texto);
  await tester.pumpAndSettle();
}

Future<void> _escolher(WidgetTester tester, String rotuloAtual, String opcao) async {
  // Toca no seletor, não num texto igual da lista ou do topo.
  // C8 (2026-12-11): procura dentro do LfSelecao (com ou sem busca), não mais só do DropdownButton.
  await tester.tap(find.descendant(of: find.byWidgetPredicate((w) => w is LfSelecao), matching: find.text(rotuloAtual)).last);
  await tester.pumpAndSettle();
  // Lista longa: digita na busca do popover antes de tocar, como a pessoa faria.
  final busca = find.widgetWithText(TextField, 'Buscar');
  if (busca.evaluate().isNotEmpty) {
    await tester.enterText(busca, opcao);
    await tester.pumpAndSettle();
    // Toca na opção do popover (que fica dentro do LfSelecao), não no texto digitado nem na lista da tela.
    await tester.tap(find.descendant(of: find.byWidgetPredicate((w) => w is LfSelecao), matching: find.byWidgetPredicate((w) => w is Text && w.data == opcao)).last);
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

  testWidgets('1. acesso: RH e Admin entram; Gestor vê cadeado em /ferias e sai de /substituicoes', (tester) async {
    for (final p in [Perfil.admin, Perfil.rh]) {
      expect(redirecionar('/ferias', _sessao(p)), isNull);
      expect(redirecionar('/substituicoes', _sessao(p)), isNull);
    }
    for (final p in [Perfil.gestor, Perfil.colaborador]) {
      expect(redirecionar('/ferias', _sessao(p)), isNull);
      expect(redirecionar('/substituicoes', _sessao(p)), '/inicio');
    }
    await _abrir(tester, _sessao(Perfil.gestor), '/ferias');
    expect(find.text('Só o RH e o Admin acessam esta área'), findsOneWidget);
  });

  testWidgets('2. Férias com RH: indicadores 2, 3, 2, 2 e "Em gozo" aberto', (tester) async {
    await _abrir(tester, _sessao(Perfil.rh), '/ferias');
    for (final (nome, n) in [('pedido', 2), ('aVencer', 3), ('programada', 2), ('emGozo', 2)]) {
      expect(find.descendant(of: _indicador(nome), matching: find.text('$n')), findsOneWidget, reason: nome);
    }
    expect(find.text('EM GOZO'), findsOneWidget, reason: 'título do grupo com o rótulo do indicador');
    expect(find.textContaining('Em gozo · '), findsWidgets);
    expect(find.text('2 pessoas em gozo e 3 com período prestes a vencer'), findsOneWidget);
  });

  testWidgets('3. Solicitações pendentes mostra Aprovar e Recusar; Em gozo não', (tester) async {
    await _abrir(tester, _sessao(Perfil.rh), '/ferias');
    expect(find.text('Aprovar'), findsNothing);
    await tester.tap(_indicador('pedido'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Pedido de '), findsWidgets);
    expect(find.text('Aprovar'), findsOneWidget);
    expect(find.text('Recusar'), findsOneWidget);
    await tester.tap(_indicador('emGozo'));
    await tester.pumpAndSettle();
    expect(find.text('Aprovar'), findsNothing);
    expect(find.text('Recusar'), findsNothing);
  });

  testWidgets('4. modal de férias coletivas: 5 dias, sem departamento e válido', (tester) async {
    final s = _sessao(Perfil.rh);
    await _abrir(tester, s, '/ferias');
    await tester.tap(find.text('Nova férias coletivas'));
    await tester.pumpAndSettle();

    await _digitarData(tester, 0, '01/02/2027');
    await _digitarData(tester, 1, '05/02/2027');
    final ajuda = tester.widget<Text>(find.text('O período não pode ser inferior a 10 dias.'));
    expect(ajuda.style?.color, LfCores.erroTexto);

    await _digitarData(tester, 1, '20/02/2027');
    expect(tester.widget<Text>(find.text('O período não pode ser inferior a 10 dias.')).style?.color, isNot(LfCores.erroTexto));
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Escolha ao menos um departamento'), findsOneWidget);

    await tester.tap(find.text(s.departamentos.first.nome).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Protótipo: nada foi salvo'), findsOneWidget);
  });

  testWidgets('5. Substituições: 3 no período, filtro por pessoa e período vazio', (tester) async {
    final s = _sessao(Perfil.rh);
    await _abrir(tester, s, '/substituicoes');
    expect(find.text('3 registros'), findsOneWidget);

    final primeira = s.substituicoes.first;
    final nome = s.pessoa(primeira.originalId)!.nome;
    await _escolher(tester, 'Todos', nome);
    expect(find.text('3 registros'), findsOneWidget, reason: 'o filtro só vale ao tocar em Filtrar');
    await tester.tap(find.text('Filtrar'));
    await tester.pumpAndSettle();
    expect(find.text('1 registro'), findsWidgets);

    await _escolher(tester, nome, 'Todos');
    await _digitarData(tester, 0, '01/01/2020');
    await _digitarData(tester, 1, '31/01/2020');
    await tester.tap(find.text('Filtrar'));
    await tester.pumpAndSettle();
    expect(find.text('Nenhuma substituição no período'), findsOneWidget);
  });

  testWidgets('6. modal: Troca de turno pede confirmação; mesma pessoa dá erro', (tester) async {
    final s = _sessao(Perfil.rh);
    await _abrir(tester, s, '/substituicoes');
    await tester.tap(find.text('Nova substituição'));
    await tester.pumpAndSettle();
    expect(find.text('Próximo'), findsNothing);

    await _escolher(tester, 'Substituição programada', 'Troca de turno');
    expect(find.text('Próximo'), findsOneWidget);
    await tester.tap(find.text('Próximo'));
    await tester.pumpAndSettle();
    expect(find.textContaining('a jornada de'), findsWidgets);

    await tester.tap(find.text('Voltar'));
    await tester.pumpAndSettle();
    final ativos = [for (final p in s.pessoas) if (p.ativo) p];
    await _escolher(tester, ativos[1].nome, ativos[0].nome);
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Escolha duas pessoas diferentes'), findsOneWidget);
  });

  test('7. jornada pela data: 12x36 usa a jornada-modelo; padrão usa o dia da semana', () {
    final s = _sessao(Perfil.rh);
    final plantao = s.pessoas.firstWhere((p) => s.escalas.any((e) => e.id == p.escalaId && e.tipo.cicloUnico));
    final comercial = s.pessoas.firstWhere((p) => s.escalas.any((e) => e.id == p.escalaId && !e.tipo.cicloUnico));
    final segunda = DateTime(2026, 12, 14);
    final sabado = DateTime(2026, 12, 19);

    final p1 = jornadasDoOriginal(s, plantao.id, segunda);
    final p2 = jornadasDoOriginal(s, plantao.id, sabado);
    expect(p1, isNotEmpty);
    expect(textoJornadas(p1), textoJornadas(p2));

    final c1 = jornadasDoOriginal(s, comercial.id, segunda);
    final c2 = jornadasDoOriginal(s, comercial.id, sabado);
    expect(c1, isNotEmpty);
    expect(c2, isEmpty);
    expect(textoJornadas(c2), 'Nenhuma jornada encontrada para a escala do colaborador.');
  });

  for (final rota in ['/ferias', '/substituicoes']) {
    for (final tam in const [Size(375, 2400), Size(1440, 2400)]) {
      testWidgets('8. sem overflow em $rota ${tam.width.toInt()}', (tester) async {
        final erros = <FlutterErrorDetails>[];
        final antigo = FlutterError.onError;
        FlutterError.onError = erros.add;
        await _abrir(tester, _sessao(Perfil.rh), rota, tamanho: tam);
        FlutterError.onError = antigo;
        // O topo da casca em 375 é a pendência C10 (fora da F5).
        final daFase = [
          for (final e in erros)
            if (!e.toString(minLevel: DiagnosticLevel.info).contains('lf_casca.dart')) e.toString(minLevel: DiagnosticLevel.info)
        ];
        expect(daFase, isEmpty);
      });
    }
  }
}
