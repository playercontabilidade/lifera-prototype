import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/core/acesso/acesso.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/design_system/lf.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';
import 'package:lifera/modulos/inicio/blocos_inicio.dart';
import 'package:lifera/modulos/inicio/graficos/colunas_g.dart';
import 'package:lifera/modulos/inicio/graficos/dica_g.dart';
import 'package:lifera/modulos/inicio/inicio_tela.dart';
import 'package:lifera/modulos/inicio/mural_ponto_agil.dart';
import 'package:lifera/modulos/intranet/inicio/mural_noticias.dart';

/// I4: Início de Admin, RH e Gestor. Colaborador fica para a I5 (só o cabeçalho).

Future<void> _abrirTela(WidgetTester t, SessaoDemo s, double largura) async {
  t.view.physicalSize = Size(largura, 1600);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    SessaoEscopo(
      sessao: s,
      child: MaterialApp(
        theme: lfTema(),
        home: const Scaffold(body: InicioTela()),
      ),
    ),
  );
  await t.pump();
}

SessaoDemo _s(Empresa e, Perfil p) => SessaoDemo(empresa: e, perfil: p);

void main() {
  setUp(() => GoogleFonts.config.allowRuntimeFetching = false);

  for (final perfil in [Perfil.admin, Perfil.rh, Perfil.gestor]) {
    for (final w in [375.0, 800.0, 1440.0, 2560.0]) {
      testWidgets('Início gestão sem overflow · ${perfil.name} · ${w.toInt()}', (t) async {
        await _abrirTela(t, _s(Exemplos.construtora, perfil), w);
        expect(t.takeException(), isNull);
      });
    }
  }

  testWidgets('Admin e RH veem mural, 5 indicadores e blocos da empresa', (t) async {
    await _abrirTela(t, _s(Exemplos.construtora, Perfil.rh), 1440);
    expect(find.byType(MuralPontoAgil), findsOneWidget);
    expect(find.textContaining('NOVIDADES DO PONTO ÁGIL'), findsWidgets);
    expect(find.byIcon(Icons.close), findsNothing);
    expect(find.text('Absenteísmo do mês'), findsOneWidget);
    expect(find.text('Atrasos no mês'), findsOneWidget);
    expect(find.text('Horas extras no mês'), findsOneWidget);
    expect(find.text('Saldo do banco de horas'), findsOneWidget);
    expect(find.text('Inconsistências abertas'), findsOneWidget);
    expect(find.text('Hoje na empresa'), findsOneWidget);
    expect(find.text('Férias nos próximos 6 meses'), findsOneWidget);
    expect(find.text('Entradas e saídas'), findsOneWidget);
    expect(find.text('Como você está hoje?'), findsNothing);
    expect(find.text('Voltar ao padrão'), findsOneWidget);
    expect(find.byType(MuralNoticias), findsNothing);
  });

  testWidgets('Gestor vê o time, pessoas nos atrasos e a faixa de humor', (t) async {
    await _abrirTela(t, _s(Exemplos.construtora, Perfil.gestor), 1440);
    expect(find.text('Equipe agora'), findsOneWidget);
    expect(find.text('Atrasos e faltas do time nos últimos 14 dias úteis'), findsOneWidget);
    expect(find.text('Pessoas do time por dia'), findsOneWidget);
    expect(find.text('Férias nos próximos 6 meses'), findsNothing);
    expect(find.text('Entradas e saídas'), findsNothing);
    expect(find.text('Como você está hoje?'), findsOneWidget);
    expect(find.text('Horas extras por pessoa'), findsOneWidget);
    expect(find.byType(MuralPontoAgil), findsNothing);
    expect(find.textContaining('NOVIDADES DO PONTO ÁGIL'), findsNothing);
  });

  testWidgets('Colaborador ainda não vê o mural da gestão', (t) async {
    await _abrirTela(t, _s(Exemplos.construtora, Perfil.colaborador), 1440);
    expect(find.byType(MuralPontoAgil), findsNothing);
    expect(find.textContaining('NOVIDADES DO PONTO ÁGIL'), findsNothing);
  });

  testWidgets('Rede Vida sem Intranet abre o mesmo Início de gestão', (t) async {
    final s = _s(Exemplos.redeVida, Perfil.admin);
    t.view.physicalSize = const Size(1440, 1600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(LiferaApp(sessao: s, inicial: '/inicio'));
    await t.pump();
    expect(find.byType(InicioTela), findsOneWidget);
    expect(find.byType(MuralPontoAgil), findsOneWidget);
    expect(find.text('Absenteísmo do mês'), findsOneWidget);
    expect(find.text('Hoje na empresa'), findsOneWidget);
  });

  testWidgets('Aumentar, limite mínimo e Voltar ao padrão no Início', (t) async {
    await _abrirTela(t, _s(Exemplos.construtora, Perfil.rh), 1440);
    final g = await t.createGesture(kind: PointerDeviceKind.mouse);
    await g.addPointer(location: Offset.zero);
    addTearDown(g.removePointer);
    final bloco = find.ancestor(of: find.text('Hoje na empresa'), matching: find.byType(LfBlocoRedim)).first;
    final padrao = t.getSize(bloco).width;

    Future<void> sobre() async {
      await g.moveTo(t.getTopLeft(bloco) + const Offset(80, 20));
      await t.pump(const Duration(milliseconds: 200));
    }

    await sobre();
    await t.tap(find.descendant(of: bloco, matching: find.byIcon(Icons.open_in_full)));
    await t.pump();
    expect(t.getSize(bloco).width, greaterThan(padrao + 40));
    await sobre();
    await t.tap(find.descendant(of: bloco, matching: find.byIcon(Icons.close_fullscreen)));
    await t.pump();
    await sobre();
    await t.tap(find.descendant(of: bloco, matching: find.byIcon(Icons.close_fullscreen)));
    await t.pump();
    expect(find.text('Esse é o menor tamanho'), findsOneWidget);
    await sobre();
    await t.tap(find.descendant(of: bloco, matching: find.byIcon(Icons.open_in_full)));
    await t.pump();
    await t.tap(find.text('Voltar ao padrão'));
    await t.pump();
    expect(
      t.getSize(find.ancestor(of: find.text('Hoje na empresa'), matching: find.byType(LfBlocoRedim)).first).width,
      closeTo(padrao, 1),
    );
  });

  testWidgets('Celular: sem Voltar ao padrão e sem controles de tamanho', (t) async {
    await _abrirTela(t, _s(Exemplos.construtora, Perfil.rh), 375);
    expect(find.text('Voltar ao padrão'), findsNothing);
    expect(find.byIcon(Icons.open_in_full), findsNothing);
  });

  testWidgets('Hover no gráfico de colunas mostra a dica', (t) async {
    await _abrirTela(t, _s(Exemplos.construtora, Perfil.rh), 1440);
    final g = await t.createGesture(kind: PointerDeviceKind.mouse);
    await g.addPointer(location: Offset.zero);
    addTearDown(g.removePointer);
    final graf = find.byType(ColunasG).first;
    await g.moveTo(t.getCenter(graf));
    await t.pump();
    expect(find.byType(DicaG), findsOneWidget);
  });

  test('bloco de humor some quando o módulo não está liberado', () {
    final empresa = Empresa(
      id: Exemplos.construtora.id,
      nome: Exemplos.construtora.nome,
      unidades: Exemplos.construtora.unidades,
      contratados: {...Exemplos.construtora.contratados}..remove(Modulo.humorometro),
    );
    final s = SessaoDemo(empresa: empresa, perfil: Perfil.rh);
    final ids = blocosGestao(s).map((b) => b.id).toList();
    expect(ids, isNot(contains('humor')));
    expect(ids, contains('presenca'));
  });
}
