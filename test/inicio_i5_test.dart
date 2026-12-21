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
import 'package:lifera/modulos/inicio/inicio_tela.dart';
import 'package:lifera/modulos/inicio/mural_ponto_agil.dart';

/// I5: Início do Colaborador. Sem mural; 3 indicadores; jornada, semana, banco, pendências, próximos e humor.

Future<void> _abrirTela(WidgetTester t, SessaoDemo s, double largura) async {
  t.view.physicalSize = Size(largura, 1800);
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

  for (final w in [375.0, 800.0, 1440.0, 2560.0]) {
    testWidgets('Início colaborador sem overflow · ${w.toInt()}', (t) async {
      await _abrirTela(t, _s(Exemplos.construtora, Perfil.colaborador), w);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('Colaborador: sem mural, 3 indicadores e blocos dele', (t) async {
    final s = _s(Exemplos.construtora, Perfil.colaborador);
    await _abrirTela(t, s, 1440);
    expect(find.byType(MuralPontoAgil), findsNothing);
    expect(find.textContaining('NOVIDADES DO PONTO ÁGIL'), findsNothing);
    expect(find.text('Saldo do banco de horas'), findsOneWidget);
    expect(find.text('Horas no mês'), findsOneWidget);
    expect(find.text('151h de 176h'), findsOneWidget);
    expect(find.text('Previsto até hoje: 148h'), findsOneWidget);
    expect(find.text('Atrasos no mês'), findsOneWidget);
    expect(find.text('Absenteísmo do mês'), findsNothing);
    expect(find.text('Minha jornada hoje'), findsOneWidget);
    expect(find.text('Bater ponto'), findsOneWidget);
    expect(find.text('Intervalo'), findsOneWidget);
    expect(find.text('Banco de horas hoje'), findsOneWidget);
    expect(find.text('Minha semana'), findsOneWidget);
    expect(find.text('Banco de horas'), findsOneWidget);
    expect(find.text('Precisa de você'), findsOneWidget);
    expect(find.text('Resolver'), findsNWidgets(3));
    expect(find.text('Próximos no ponto'), findsOneWidget);
    expect(find.text('Como você está hoje?'), findsOneWidget);
    expect(find.text('Voltar ao padrão'), findsOneWidget);
    expect(find.text('Hoje na empresa'), findsNothing);
  });

  testWidgets('Faixa de humor: botões grandes e confirmação ao tocar', (t) async {
    await _abrirTela(t, _s(Exemplos.construtora, Perfil.colaborador), 1440);
    expect(find.text('Ótimo'), findsOneWidget);
    expect(find.text('Bom'), findsOneWidget);
    expect(find.text('Neutro'), findsOneWidget);
    expect(find.text('Ruim'), findsOneWidget);
    expect(find.text('Muito ruim'), findsOneWidget);
    await t.tap(find.text('Bom'));
    await t.pump();
    expect(
      find.text('Obrigado! Sua resposta de hoje (Bom) foi registrada. Você pode mudar até o fim do dia.'),
      findsOneWidget,
    );
  });

  testWidgets('Rede Vida colaborador sem Intranet abre o mesmo Início', (t) async {
    final s = _s(Exemplos.redeVida, Perfil.colaborador);
    t.view.physicalSize = const Size(1440, 1800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(LiferaApp(sessao: s, inicial: '/inicio'));
    await t.pump();
    expect(find.byType(InicioTela), findsOneWidget);
    expect(find.byType(MuralPontoAgil), findsNothing);
    expect(find.text('Bater ponto'), findsOneWidget);
    expect(find.text('Minha jornada hoje'), findsOneWidget);
  });

  testWidgets('Aumentar, limite mínimo e Voltar ao padrão no Início do colaborador', (t) async {
    await _abrirTela(t, _s(Exemplos.construtora, Perfil.colaborador), 1440);
    final g = await t.createGesture(kind: PointerDeviceKind.mouse);
    await g.addPointer(location: Offset.zero);
    addTearDown(g.removePointer);
    final bloco = find.ancestor(of: find.text('Minha jornada hoje'), matching: find.byType(LfBlocoRedim)).first;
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
      t.getSize(find.ancestor(of: find.text('Minha jornada hoje'), matching: find.byType(LfBlocoRedim)).first).width,
      closeTo(padrao, 1),
    );
  });

  testWidgets('Celular: sem Voltar ao padrão e sem controles de tamanho', (t) async {
    await _abrirTela(t, _s(Exemplos.construtora, Perfil.colaborador), 375);
    expect(find.text('Voltar ao padrão'), findsNothing);
    expect(find.byIcon(Icons.open_in_full), findsNothing);
    expect(find.text('Bater ponto'), findsOneWidget);
  });

  test('faixa de humor some quando o humorômetro não está liberado', () {
    final empresa = Empresa(
      id: Exemplos.construtora.id,
      nome: Exemplos.construtora.nome,
      unidades: Exemplos.construtora.unidades,
      contratados: {...Exemplos.construtora.contratados}..remove(Modulo.humorometro),
    );
    final s = SessaoDemo(empresa: empresa, perfil: Perfil.colaborador);
    final ids = blocosColaborador(s).map((b) => b.id).toList();
    expect(ids, isNot(contains('humorhoje')));
    expect(ids, contains('jornada'));
  });
}
