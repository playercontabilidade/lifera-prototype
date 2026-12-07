import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/app/rotas.dart';
import 'package:lifera/core/acesso/acesso.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/casca/lf_casca.dart';
import 'package:lifera/core/design_system/lf.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';
import 'package:lifera/modulos/pessoas/departamentos_tela.dart';
import 'package:lifera/modulos/pessoas/pessoas_moldura.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });
  test('1 acesso: Pessoas no RH para Admin e RH, oculto para Gestor e Colaborador', () {
    for (final perfil in [Perfil.admin, Perfil.rh]) {
      final s = SessaoDemo(empresa: Exemplos.construtora, perfil: perfil);
      final rh = itensDoMenu(s).firstWhere((g) => g.$1 == GrupoMenu.rh).$2;
      expect(rh.first.$1, Modulo.pessoas);
      expect(rh.first.$2, EstadoAcesso.liberado);
    }

    for (final perfil in [Perfil.gestor, Perfil.colaborador]) {
      final s = SessaoDemo(empresa: Exemplos.construtora, perfil: perfil);
      final modulos = itensDoMenu(s).expand((g) => g.$2.map((i) => i.$1));
      expect(modulos, isNot(contains(Modulo.pessoas)));
      expect(redirecionar('/pessoas/departamentos', s), '/inicio');
    }

    final rede = SessaoDemo(empresa: Exemplos.redeVida, perfil: Perfil.admin);
    final rhRede = itensDoMenu(rede).firstWhere((g) => g.$1 == GrupoMenu.rh).$2;
    expect(rhRede.firstWhere((i) => i.$1 == Modulo.pessoas).$2, EstadoAcesso.liberado);
  });

  test('2 redirecionamento: /pessoas vai para departamentos', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    expect(redirecionar('/pessoas', s), '/pessoas/departamentos');
  });

  testWidgets('3 departamentos na Horizonte', (tester) async {
    await _abrir(tester, SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin), const Size(1440, 900));
    expect(find.text('5 departamentos ativos e 24 cargos'), findsOneWidget);
    expect(find.text('Todos os departamentos ativos têm coordenador.'), findsOneWidget);
    expect(find.text('Administrativo'), findsWidgets);
    expect(find.text('Obras'), findsWidgets);
    expect(find.text('Marketing'), findsWidgets);
    expect(find.text('Sem coordenador'), findsWidgets);
    expect(find.text('Inativo'), findsWidgets);

    await tester.ensureVisible(find.text('Obras'));
    await tester.tap(find.text('Obras'));
    await tester.pumpAndSettle();
    expect(find.text('Engenheiro de obras'), findsWidgets);
    expect(find.text('Ricardo Alves'), findsWidgets);

    await tester.ensureVisible(find.text('Novo cargo'));
    await tester.tap(find.text('Novo cargo'));
    await tester.pumpAndSettle();
    expect(find.text('Novo cargo'), findsWidgets);
    expect(find.textContaining('Nome do cargo'), findsOneWidget);
  });

  testWidgets('6 trocar para a Rede Vida mostra Lojas e esconde Obras', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    await _abrir(tester, s, const Size(1440, 900));
    s.trocarEmpresa(Exemplos.redeVida);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(DepartamentosTela))).go('/inicio');
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(LfCasca))).go('/pessoas/departamentos');
    await tester.pumpAndSettle();
    expect(find.text('Lojas'), findsWidgets);
    expect(find.text('Obras'), findsNothing);
  });

  testWidgets('7 tela inteira em 1920 e 2560', (tester) async {
    for (final largura in [1920.0, 2560.0]) {
      await _abrir(tester, SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin), Size(largura, 1000));
      expect(tester.getSize(find.byType(LfLayoutLateral)).width, largura - 228 - 2 * 32);
      final caixas = tester.widgetList<ConstrainedBox>(
        find.descendant(of: find.byType(PessoasMoldura), matching: find.byType(ConstrainedBox)),
      );
      expect(
        caixas.where((b) => b.constraints.maxWidth.isFinite && b.constraints.minWidth == 0),
        isEmpty,
      );
    }
  });

  testWidgets('8a alinhamento dos departamentos: cartão da lista e cartão do painel', (tester) async {
    await _abrir(tester, SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin), const Size(1440, 900));
    final lista = tester.getTopLeft(find.byKey(const Key('cartao-horizonte-dep-0')));
    final painel = tester.getTopLeft(find.byKey(const Key('painel-departamento')));
    expect((lista.dy - painel.dy).abs(), lessThanOrEqualTo(1));
  });

  testWidgets('4 motivos na Horizonte', (tester) async {
    await _abrir(tester, SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin), const Size(1440, 900),
        rota: '/pessoas/motivos');
    expect(find.text('13 motivos ativos de 13'), findsOneWidget);
    expect(find.byType(Switch), findsNWidgets(13));
    expect(find.text('Marcos Freitas'), findsOneWidget);
    expect(find.text('Nova oportunidade de trabalho'), findsWidgets);

    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(find.text('12 motivos ativos de 13'), findsOneWidget);
    expect(find.text('Inativo'), findsWidgets);

    await tester.tap(find.text('Voluntários'));
    await tester.pumpAndSettle();
    expect(find.text('Baixo desempenho'), findsNothing);
  });

  testWidgets('8 alinhamento dos motivos: lista e Desligamentos recentes', (tester) async {
    await _abrir(tester, SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin), const Size(1440, 900),
        rota: '/pessoas/motivos');
    final lista = tester.getTopLeft(find.byKey(const Key('caixa-voluntarios')));
    final painel = tester.getTopLeft(find.byKey(const Key('cartao-desligamentos-recentes')));
    expect((lista.dy - painel.dy).abs(), lessThanOrEqualTo(1));
  });

  testWidgets('5 campos personalizados na Horizonte', (tester) async {
    await _abrir(tester, SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin), const Size(1440, 900),
        rota: '/pessoas/campos');
    expect(find.text('Tamanho do uniforme'), findsWidgets);
    expect(find.text('Possui CNH'), findsWidgets);
    expect(find.text('Data do último exame'), findsWidgets);
    expect(find.text('2 campos ativos no perfil do colaborador'), findsOneWidget);

    final previa = find.byKey(const Key('previa-cadastro'));
    expect(find.descendant(of: previa, matching: find.text('P')), findsOneWidget);

    await tester.tap(find.byType(Switch).at(2));
    await tester.pumpAndSettle();
    expect(find.text('3 campos ativos no perfil do colaborador'), findsOneWidget);
    expect(
      find.descendant(of: previa, matching: find.textContaining('Data do último exame')),
      findsWidgets,
    );
  });

  test('9 grep: sem Color(0x nem widget cru em pessoas', () async {
    final dir = Directory('lib/modulos/pessoas');
    final proibidos = RegExp(
      r"Color\(0x|ElevatedButton|FilledButton|TextButton\(|AlertDialog|ListTile|PopupMenuItem|SnackBar\(",
    );
    for (final f in dir.listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      final texto = await f.readAsString();
      expect(proibidos.hasMatch(texto), isFalse, reason: f.path);
    }
  });
}

Future<void> _abrir(WidgetTester tester, SessaoDemo s, Size tamanho, {String rota = '/pessoas/departamentos'}) async {
  tester.view.physicalSize = tamanho;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(LiferaApp(sessao: s, inicial: rota));
  await tester.pumpAndSettle();
}
