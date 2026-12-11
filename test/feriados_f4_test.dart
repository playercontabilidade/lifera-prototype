import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/app/rotas.dart';
import 'package:lifera/core/acesso/acesso.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/design_system/lf.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';

SessaoDemo _sessao(Perfil p, {Empresa? empresa}) => SessaoDemo(empresa: empresa ?? Exemplos.construtora, perfil: p);

Future<void> _abrir(WidgetTester tester, SessaoDemo s, String rota, {Size tamanho = const Size(1440, 2400)}) async {
  // physicalSize (e não setSurfaceSize) para o MediaQuery também ver a largura.
  tester.view.physicalSize = tamanho;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(LiferaApp(sessao: s, inicial: rota));
  await tester.pumpAndSettle();
}

/// Rótulo dentro das abas (o menu lateral também tem "Feriados").
Finder _aba(String r) => find.descendant(of: find.byType(LfAbas<String>), matching: find.text(r));

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('1. só Admin e RH acessam /feriados; Gestor e Colaborador vão para /inicio', () {
    expect(redirecionar('/feriados', _sessao(Perfil.admin)), isNull);
    expect(redirecionar('/feriados', _sessao(Perfil.rh)), isNull);
    expect(redirecionar('/feriados', _sessao(Perfil.gestor)), '/inicio');
    expect(redirecionar('/feriados', _sessao(Perfil.colaborador)), '/inicio');
  });

  testWidgets('2. RH vê "8 feriados e 2 lembretes" e as abas com 10/8/2', (tester) async {
    final semantica = tester.ensureSemantics();
    await _abrir(tester, _sessao(Perfil.rh), '/feriados');
    expect(find.text('8 feriados e 2 lembretes em ${Exemplos.hoje.year}'), findsOneWidget);
    expect(find.bySemanticsLabel('Todos, 10'), findsOneWidget);
    expect(find.bySemanticsLabel('Feriados, 8'), findsOneWidget);
    expect(find.bySemanticsLabel('Lembretes, 2'), findsOneWidget);
    semantica.dispose();
  });

  testWidgets('3. aba Lembretes mostra 2 e aba Feriados mostra 8', (tester) async {
    await _abrir(tester, _sessao(Perfil.rh), '/feriados');
    await tester.tap(_aba('Lembretes'));
    await tester.pumpAndSettle();
    expect(find.text('Entregar atestados do mês'), findsOneWidget);
    expect(find.text('Revisar escala de dezembro'), findsOneWidget);
    expect(find.text('Tiradentes'), findsNothing);
    expect(find.byIcon(Icons.edit_outlined), findsNWidgets(2));

    await tester.tap(_aba('Feriados'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.edit_outlined), findsNWidgets(8));
    expect(find.text('Entregar atestados do mês'), findsNothing);
  });

  testWidgets('4. busca "tira" filtra para Tiradentes (sem acento e sem maiúscula)', (tester) async {
    await _abrir(tester, _sessao(Perfil.rh), '/feriados');
    await tester.enterText(find.widgetWithText(TextField, 'Pesquisar').first, 'TIRA');
    await tester.pumpAndSettle();
    expect(find.text('Tiradentes'), findsOneWidget);
    expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Pesquisar').first, 'confraternizacao');
    await tester.pumpAndSettle();
    expect(find.text('Confraternização Universal'), findsOneWidget);
  });

  testWidgets('5. LfCalendarioMes: mês de hoje, seta avança e 25/12 tem marca de feriado', (tester) async {
    final hoje = DateTime.now();
    final nomes = ['Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho', 'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro'];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: LfCalendarioMes(marcas: {
            DateTime(hoje.year, 12, 25): {LfMarca.feriado},
            DateTime(hoje.year, 12, 17): {LfMarca.lembrete},
          }),
        ),
      ),
    ));
    expect(find.text('${nomes[hoje.month - 1]} de ${hoje.year}'), findsOneWidget);
    var mes = DateTime(hoje.year, hoje.month);
    while (mes.month != 12) {
      await tester.tap(find.byTooltip('Próximo mês'));
      await tester.pump();
      mes = DateTime(mes.year, mes.month + 1);
      if (mes.year != hoje.year) break;
    }
    expect(find.text('Dezembro de ${hoje.year}'), findsOneWidget);
    expect(find.byKey(Key('lf-marca-${hoje.year}-12-25-feriado')), findsOneWidget);
    expect(find.byKey(Key('lf-marca-${hoje.year}-12-17-lembrete')), findsOneWidget);
    expect(find.text('Feriado'), findsOneWidget, reason: 'legenda');
    expect(find.text('Férias'), findsNothing, reason: 'legenda só com marcas que existem');
    await tester.tap(find.byTooltip('Próximo mês'));
    await tester.pump();
    expect(find.text('Janeiro de ${hoje.year + 1}'), findsOneWidget);
  });

  testWidgets('6. modal de feriado: vazio mostra os dois erros; com dados avisa que nada foi salvo', (tester) async {
    await _abrir(tester, _sessao(Perfil.rh), '/feriados');
    await tester.tap(find.text('Novo feriado'));
    await tester.pumpAndSettle();
    expect(find.text('Novo feriado'), findsWidgets);
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Descrição é obrigatória'), findsOneWidget);
    expect(find.text('Data é obrigatória'), findsOneWidget);

    final campos = find.byType(TextFormField);
    await tester.enterText(campos.at(0), 'Feriado de teste');
    await tester.enterText(campos.at(1), '10/10/2026');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Protótipo: nada foi salvo'), findsOneWidget);
  });

  testWidgets('7. modal de lembrete: dois destinatários marcados mostram "2 selecionados"', (tester) async {
    final s = _sessao(Perfil.rh);
    await _abrir(tester, s, '/feriados');
    await tester.tap(find.text('Novo lembrete'));
    await tester.pumpAndSettle();
    expect(find.text('0 selecionados'), findsOneWidget);
    await tester.tap(find.byKey(ValueKey('dest-${s.pessoas[0].id}')));
    await tester.pumpAndSettle();
    expect(find.text('1 selecionado'), findsOneWidget);
    await tester.tap(find.byKey(ValueKey('dest-${s.pessoas[1].id}')));
    await tester.pumpAndSettle();
    expect(find.text('2 selecionados'), findsOneWidget);
  });

  group('8. Agenda da Intranet lê os feriados', () {
    final hoje = Exemplos.hoje;
    final doMes = _sessao(Perfil.colaborador).feriados.where((f) => f.ativo && f.data.month == hoje.month).toList();

    testWidgets('com o Ponto contratado mostra o feriado do dia', (tester) async {
      if (doMes.isEmpty) return;
      final f = doMes.first;
      await _abrir(tester, _sessao(Perfil.colaborador), '/agenda');
      final ponto = find.byKey(ValueKey('agenda-feriado-${f.data.day}'));
      expect(ponto, findsOneWidget);
      await tester.tap(find.ancestor(of: ponto, matching: find.byType(InkWell)).first);
      await tester.pumpAndSettle();
      expect(find.text(f.descricao), findsOneWidget);
      expect(find.text('Feriado'), findsOneWidget);
    });

    testWidgets('sem Modulo.feriados contratado a Agenda não mostra feriado', (tester) async {
      if (doMes.isEmpty) return;
      final base = Exemplos.construtora;
      final semPonto = Empresa(
        id: base.id,
        nome: base.nome,
        unidades: base.unidades,
        contratados: {...base.contratados}..remove(Modulo.feriados),
      );
      Exemplos.empresas.add(semPonto);
      addTearDown(() => Exemplos.empresas.remove(semPonto));
      await _abrir(tester, _sessao(Perfil.colaborador, empresa: semPonto), '/agenda');
      expect(find.byKey(ValueKey('agenda-feriado-${doMes.first.data.day}')), findsNothing);
      expect(find.text('Feriado'), findsNothing);
    });
  });

  for (final tam in const [Size(375, 2400), Size(1440, 2400)]) {
    testWidgets('9. sem overflow em ${tam.width.toInt()}', (tester) async {
      final erros = <FlutterErrorDetails>[];
      final antigo = FlutterError.onError;
      FlutterError.onError = erros.add;
      await _abrir(tester, _sessao(Perfil.rh), '/feriados', tamanho: tam);
      await tester.tap(find.text('Novo feriado'));
      await tester.pumpAndSettle();
      FlutterError.onError = antigo;
      // O topo da casca em 375 é a pendência C10 (fora da F4): fica de fora desta checagem.
      final daFase = [
        for (final e in erros)
          if (!e.toString(minLevel: DiagnosticLevel.info).contains('lf_casca.dart')) e.toString(minLevel: DiagnosticLevel.info)
      ];
      expect(daFase, isEmpty);
    });
  }
}
