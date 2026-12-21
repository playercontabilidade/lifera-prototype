import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/core/design_system/lf.dart';
import 'package:lifera/modulos/inicio/graficos/barras_h_g.dart';
import 'package:lifera/modulos/inicio/graficos/calor_g.dart';
import 'package:lifera/modulos/inicio/graficos/colunas_g.dart';
import 'package:lifera/modulos/inicio/graficos/dica_g.dart';
import 'package:lifera/modulos/inicio/graficos/kpi_g.dart';
import 'package:lifera/modulos/inicio/graficos/legenda_g.dart';
import 'package:lifera/modulos/inicio/graficos/linha_g.dart';
import 'package:lifera/modulos/inicio/graficos/pendencias_idade_g.dart';

/// I3: cada gráfico do Início renderiza sem overflow nas 4 larguras e mostra a dica no hover.
/// Os blocos da tela entram só na I4/I5.

const _larguras = [375.0, 800.0, 1440.0, 2560.0];

Future<void> _abrir(WidgetTester t, double largura, Widget filho) async {
  t.view.physicalSize = Size(largura, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      theme: lfTema(),
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: filho,
        ),
      ),
    ),
  );
  await t.pump();
}

Widget get _colunas => ColunasG(
      rotulosX: const ['1', '2', '3', '4'],
      series: const [
        SerieG('Atrasos', LfCores.primaria),
        SerieG('Faltas', LfCores.aviso),
      ],
      valores: const [
        [4, 6, 3, 5],
        [2, 1, 3, 2],
      ],
      max: 12,
      meta: 8,
      metaRotulo: 'Meta 8%',
      titulosDica: const ['Dia 1', 'Dia 2', 'Dia 3', 'Dia 4'],
    );

Widget get _linha => LinhaG(
      rotulosX: const ['S1', 'S2', 'S3', 'S4', 'S5', 'S6'],
      valores: const [62, 64, 61, 70, 68, 72],
      formato: (v) => fmtPct(v),
      nome: 'Positivas',
    );

Widget get _barras => BarrasHG(
      itens: const [('Obras', 12.0), ('Adm', 6.0), ('RH', 4.0)],
      max: 14,
      formato: (v) => '${fmtNum(v, casas: 1)} h',
      limite: 10,
    );

Widget get _calor => CalorG(
      linhas: const ['Obras', 'Adm'],
      colunas: const ['Jan', 'Fev', 'Mar'],
      valores: const [
        [0.10, 0.28, 0.18],
        [0.08, 0.12, 0.22],
      ],
      limite: 0.25,
    );

Widget get _pend => PendenciasIdadeG(const [
      PendenciaIdade('Ajustes', Icons.edit_calendar_outlined, [2, 3, 1]),
      PendenciaIdade('Férias', Icons.beach_access_outlined, [1, 0, 2]),
    ]);

Widget get _kpi => const KpiG(
      rotulo: 'Absenteísmo do mês',
      valor: '4,2%',
      variacao: '−0,4 p.p. vs. novembro',
      bom: true,
      serie: [5.1, 4.8, 4.6, 4.2],
    );

void main() {
  setUp(() => GoogleFonts.config.allowRuntimeFetching = false);

  final pecas = <String, Widget Function()>{
    'ColunasG': () => _colunas,
    'LinhaG': () => _linha,
    'BarrasHG': () => _barras,
    'CalorG': () => _calor,
    'PendenciasIdadeG': () => _pend,
    'KpiG': () => _kpi,
    'LegendaG': () => const LegendaG([
          SerieG('Atrasos', LfCores.primaria),
          SerieG('Faltas', LfCores.aviso),
        ]),
  };

  for (final nome in pecas.keys) {
    for (final w in _larguras) {
      testWidgets('$nome sem overflow · ${w.toInt()}', (t) async {
        await _abrir(t, w, pecas[nome]!());
        expect(t.takeException(), isNull);
      });
    }
  }

  testWidgets('ColunasG: hover mostra a dica com os valores', (t) async {
    await _abrir(t, 800, _colunas);
    final g = await t.createGesture(kind: PointerDeviceKind.mouse);
    await g.addPointer(location: Offset.zero);
    addTearDown(g.removePointer);
    await g.moveTo(t.getCenter(find.byType(ColunasG)));
    await t.pump();
    expect(find.byType(DicaG), findsOneWidget);
    expect(find.textContaining('Atrasos'), findsWidgets);
  });

  testWidgets('LinhaG: hover mostra a dica com o valor', (t) async {
    await _abrir(t, 800, _linha);
    final g = await t.createGesture(kind: PointerDeviceKind.mouse);
    await g.addPointer(location: Offset.zero);
    addTearDown(g.removePointer);
    await g.moveTo(t.getCenter(find.byType(LinhaG)));
    await t.pump();
    expect(find.byType(DicaG), findsOneWidget);
    expect(find.textContaining('Positivas'), findsOneWidget);
  });

  testWidgets('BarrasHG: a dica traz o nome e o valor', (t) async {
    await _abrir(t, 800, _barras);
    expect(find.byTooltip('Obras: 12,0 h'), findsOneWidget);
  });

  testWidgets('CalorG: a dica da célula traz o percentual', (t) async {
    await _abrir(t, 800, _calor);
    expect(find.byTooltip('Obras · Jan: 10% de férias'), findsOneWidget);
  });

  testWidgets('PendenciasIdadeG: a dica da faixa traz a quantidade', (t) async {
    await _abrir(t, 800, _pend);
    expect(find.byTooltip('Ajustes · 0 a 2 dias: 2'), findsOneWidget);
  });

  testWidgets('gráficos vazios não quebram', (t) async {
    await _abrir(
      t,
      800,
      Column(
        children: [
          ColunasG(
            rotulosX: const [],
            series: const [SerieG('A', LfCores.primaria)],
            valores: const [[]],
            max: 10,
          ),
          LinhaG(rotulosX: const [], valores: const [], formato: fmtNum),
          const BarrasHG(itens: [], max: 10, formato: fmtNum),
          const CalorG(linhas: [], colunas: [], valores: [], limite: 0.25),
          const PendenciasIdadeG([]),
        ],
      ),
    );
    expect(t.takeException(), isNull);
  });

  testWidgets('cada gráfico expõe Semantics com resumo', (t) async {
    await _abrir(t, 800, _colunas);
    expect(
      t.getSemantics(find.byType(ColunasG)).label,
      contains('Atrasos'),
    );
    await _abrir(t, 800, _linha);
    expect(t.getSemantics(find.byType(LinhaG)).label, contains('Positivas'));
    await _abrir(t, 800, _kpi);
    expect(find.text('Absenteísmo do mês'), findsOneWidget);
    expect(find.text('4,2%'), findsOneWidget);
    expect(find.textContaining('vs. novembro'), findsOneWidget);
  });
}
