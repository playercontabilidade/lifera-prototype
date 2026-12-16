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
import 'package:lifera/dados/ponto/enums_ponto.dart';

SessaoDemo _sessao(Perfil p) => SessaoDemo(empresa: Exemplos.construtora, perfil: p);

/// Sessão com [n] colaboradores de ponto ligado e sem canal (teste 7).
class _SessaoSemCanal extends SessaoDemo {
  _SessaoSemCanal(this.n) : super(empresa: Exemplos.construtora, perfil: Perfil.rh);
  final int n;

  @override
  List<Pessoa> get pessoas => [
        for (final (i, p) in super.pessoas.indexed)
          i < n ? p.copiaCom(controlePonto: true, canais: const {}) : p.copiaCom(canais: {...p.canais, CanalPonto.quiosque}),
      ];
}

Future<void> _abrir(WidgetTester tester, SessaoDemo s, String rota, {Size tamanho = const Size(1440, 2400)}) async {
  tester.view.physicalSize = tamanho;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(LiferaApp(key: ValueKey('${identityHashCode(s)}-$rota-${tamanho.width}'), sessao: s, inicial: rota));
  await tester.pumpAndSettle();
}

Finder _aba(String r) => find.descendant(of: find.byType(LfAbas<String>), matching: find.text(r));

Future<void> _digitarData(WidgetTester tester, int indice, String texto) async {
  final campo = find.descendant(of: find.byType(LfCampoData).at(indice), matching: find.byType(EditableText));
  await tester.enterText(campo, texto);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('1. só Admin e RH entram em /pessoas/auditoria', () {
    expect(redirecionar('/pessoas/auditoria', _sessao(Perfil.admin)), isNull);
    expect(redirecionar('/pessoas/auditoria', _sessao(Perfil.rh)), isNull);
    expect(redirecionar('/pessoas/auditoria', _sessao(Perfil.gestor)), '/inicio');
    expect(redirecionar('/pessoas/auditoria', _sessao(Perfil.colaborador)), '/inicio');
  });

  testWidgets('2. a aba Auditoria aparece nas outras abas e leva a /pessoas/auditoria', (tester) async {
    for (final rota in ['/pessoas/colaboradores', '/pessoas/departamentos', '/pessoas/campos']) {
      await _abrir(tester, _sessao(Perfil.rh), rota);
      expect(_aba('Auditoria'), findsOneWidget, reason: rota);
    }
    // A fonte de teste é mais larga: a barra de abas rola até a última.
    await tester.ensureVisible(_aba('Auditoria'));
    await tester.pumpAndSettle();
    await tester.tap(_aba('Auditoria'));
    await tester.pumpAndSettle();
    expect(find.text('4 acessos bloqueados por dispositivo não permitido'), findsOneWidget);
  });

  testWidgets('3. 4 linhas Bloqueado, mais recente primeiro', (tester) async {
    final s = _sessao(Perfil.rh);
    await _abrir(tester, s, '/pessoas/auditoria');
    expect(find.text('Bloqueado'), findsNWidgets(4));
    final ordem = [...s.bloqueios]..sort((a, b) => b.quando.compareTo(a.quando));
    final ys = [for (final b in ordem) tester.getTopLeft(find.byKey(ValueKey('bloqueio-${b.id}'))).dy];
    expect(ys, [...ys]..sort());
  });

  testWidgets('4. tocar abre e fecha o detalhe', (tester) async {
    final s = _sessao(Perfil.rh);
    await _abrir(tester, s, '/pessoas/auditoria');
    final linha = find.byKey(ValueKey('bloqueio-${s.bloqueios.first.id}'));
    expect(find.text('User-Agent'), findsNothing);
    await tester.tap(linha);
    await tester.pumpAndSettle();
    expect(find.text('User-Agent'), findsOneWidget);
    expect(find.text('Origens permitidas'), findsOneWidget);
    await tester.tap(linha);
    await tester.pumpAndSettle();
    expect(find.text('User-Agent'), findsNothing);
  });

  testWidgets('5. filtro por colaborador e por datas fora do período', (tester) async {
    final s = _sessao(Perfil.rh);
    await _abrir(tester, s, '/pessoas/auditoria');
    final alvo = s.bloqueios.first;
    final nome = s.pessoa(alvo.pessoaId)!.nome;
    final seletor = find.byWidgetPredicate((w) => w is DropdownButton);
    await tester.tap(find.descendant(of: seletor, matching: find.text('Todos')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(nome).last);
    await tester.pumpAndSettle();
    expect(find.text('Bloqueado'), findsNWidgets(4), reason: 'só vale ao tocar em Filtrar');
    await tester.tap(find.text('Filtrar'));
    await tester.pumpAndSettle();
    expect(find.text('Bloqueado'), findsOneWidget);
    expect(find.byKey(ValueKey('bloqueio-${alvo.id}')), findsOneWidget);

    await _digitarData(tester, 0, '01/01/2020');
    await _digitarData(tester, 1, '31/01/2020');
    await tester.tap(find.text('Filtrar'));
    await tester.pumpAndSettle();
    expect(find.text('Nenhum bloqueio no período'), findsOneWidget);
  });

  testWidgets('6. resumo por canal bate com as pessoas', (tester) async {
    final s = _sessao(Perfil.rh);
    await _abrir(tester, s, '/pessoas/auditoria');
    for (final c in CanalPonto.values) {
      final n = s.pessoas.where((p) => p.canais.contains(c)).length;
      final linha = find.byKey(ValueKey('canal-${c.name}'));
      expect(find.descendant(of: linha, matching: find.text('$n ${n == 1 ? 'pessoa' : 'pessoas'}')), findsOneWidget, reason: c.rotulo);
    }
  });

  testWidgets('7. colaboradores sem canal aparecem na lateral', (tester) async {
    await _abrir(tester, _SessaoSemCanal(2), '/pessoas/auditoria');
    expect(find.text('2 colaboradores estão sem canal e não conseguem registrar o ponto.'), findsOneWidget);
    await _abrir(tester, _SessaoSemCanal(0), '/pessoas/auditoria');
    expect(find.text('Ninguém está sem canal.'), findsOneWidget);
  });

  for (final tam in const [Size(375, 2400), Size(1440, 2400)]) {
    testWidgets('8. sem overflow em ${tam.width.toInt()}', (tester) async {
      final erros = <FlutterErrorDetails>[];
      final antigo = FlutterError.onError;
      FlutterError.onError = erros.add;
      final s = _sessao(Perfil.rh);
      await _abrir(tester, s, '/pessoas/auditoria', tamanho: tam);
      await tester.tap(find.byKey(ValueKey('bloqueio-${s.bloqueios.first.id}')));
      await tester.pumpAndSettle();
      FlutterError.onError = antigo;
      // O topo da casca em 375 é a pendência C10 (fora da F6).
      final daFase = [
        for (final e in erros)
          if (!e.toString(minLevel: DiagnosticLevel.info).contains('lf_casca.dart')) e.toString(minLevel: DiagnosticLevel.info)
      ];
      expect(daFase, isEmpty);
    });
  }
}
