import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/app/rotas.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/casca/lf_casca.dart';
import 'package:lifera/core/design_system/lf.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/core/util/formatos.dart';
import 'package:lifera/dados/exemplos.dart';
import 'package:lifera/modulos/pessoas/pessoas_moldura.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('1 acesso/rotas', () {
    final admin = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    expect(redirecionar('/pessoas', admin), '/pessoas/colaboradores');
    expect(redirecionar('/pessoas/locais', admin), isNull);

    for (final perfil in [Perfil.gestor, Perfil.colaborador]) {
      final s = SessaoDemo(empresa: Exemplos.construtora, perfil: perfil);
      expect(redirecionar('/pessoas/colaboradores/novo', s), '/inicio');
    }
  });

  testWidgets('2 abas na ordem e Locais', (tester) async {
    await _abrir(tester, SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin), const Size(1440, 900),
        rota: '/pessoas/colaboradores');
    expect(find.text('Colaboradores'), findsWidgets);
    expect(find.text('Departamentos'), findsOneWidget);
    expect(find.text('Locais de trabalho'), findsOneWidget);
    expect(find.text('Motivos de desligamento'), findsOneWidget);
    expect(find.text('Campos personalizados'), findsOneWidget);
    expect(find.text('Auditoria'), findsNothing);

    final labels = ['Colaboradores', 'Departamentos', 'Locais de trabalho', 'Motivos de desligamento', 'Campos personalizados'];
    final xs = [for (final t in labels) tester.getTopLeft(find.text(t).first).dx];
    for (var i = 1; i < xs.length; i++) {
      expect(xs[i], greaterThan(xs[i - 1]));
    }

    await tester.tap(find.text('Locais de trabalho'));
    await tester.pumpAndSettle();
    expect(GoRouter.of(tester.element(find.byType(LfCasca))).state.uri.path, '/pessoas/locais');
  });

  test('3b Fmt.casa', () {
    expect(Fmt.casa('ines', ['Inês']), isTrue);
    expect(Fmt.casa('', ['x']), isTrue);
    expect(Fmt.casa('z', ['abc', null]), isFalse);
  });

  testWidgets('3b busca em Locais, Departamentos, Motivos e Campos', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    await _abrir(tester, s, const Size(1440, 900), rota: '/pessoas/locais');

    await tester.enterText(find.byType(TextField).first, 'Industrial');
    await tester.pumpAndSettle();
    expect(find.text('Canteiro Jardim América'), findsWidgets);
    expect(find.text('Sede Goiânia'), findsNothing);
    expect(find.byKey(const Key('painel-local')), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'zzzz');
    await tester.pumpAndSettle();
    expect(find.text('Nenhum local encontrado'), findsOneWidget);
    expect(find.byKey(const Key('painel-local')), findsNothing);

    GoRouter.of(tester.element(find.byType(LfCasca))).go('/pessoas/departamentos');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Obras');
    await tester.pumpAndSettle();
    expect(find.text('Obras'), findsWidgets);
    expect(find.text('Marketing'), findsNothing);

    GoRouter.of(tester.element(find.byType(LfCasca))).go('/pessoas/motivos');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'oportunidade');
    await tester.pumpAndSettle();
    expect(find.textContaining('oportunidade'), findsWidgets);

    GoRouter.of(tester.element(find.byType(LfCasca))).go('/pessoas/campos');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'uniforme');
    await tester.pumpAndSettle();
    expect(find.text('Tamanho do uniforme'), findsWidgets);
    expect(find.text('Nenhum campo encontrado'), findsNothing);
    // "Possui CNH" pode aparecer na prévia lateral; na lista filtrada some o nome inativo da grade.
    expect(find.widgetWithText(ReorderableListView, 'Possui CNH'), findsNothing);
  });

  testWidgets('4 locais Horizonte e Rede Vida', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    await _abrir(tester, s, const Size(1440, 900), rota: '/pessoas/locais');
    expect(find.text('2 locais com raio de 50 a 150 metros'), findsOneWidget);
    expect(find.text('Sede Goiânia'), findsWidgets);
    expect(find.text('Canteiro Jardim América'), findsWidgets);

    await tester.ensureVisible(find.text('Canteiro Jardim América').first);
    await tester.tap(find.text('Canteiro Jardim América').first);
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: find.byKey(const Key('painel-local')), matching: find.text('Canteiro Jardim América')),
      findsOneWidget,
    );
    expect(find.text('150 metros'), findsWidgets);

    await tester.ensureVisible(find.text('Novo local'));
    await tester.tap(find.text('Novo local'));
    await tester.pumpAndSettle();
    expect(find.text('Novo local de trabalho'), findsOneWidget);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    s.trocarEmpresa(Exemplos.redeVida);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(LfCasca))).go('/inicio');
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(LfCasca))).go('/pessoas/locais');
    await tester.pumpAndSettle();
    expect(find.text('Loja Centro'), findsWidgets);
    expect(find.text('Sede Goiânia'), findsNothing);
  });

  testWidgets('8 tela inteira Locais em 1920 e 2560', (tester) async {
    for (final largura in [1920.0, 2560.0]) {
      await _abrir(tester, SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin), Size(largura, 1000),
          rota: '/pessoas/locais');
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

  testWidgets('9 alinhamento Locais lista × painel', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    final id = s.locais.first.id;
    await _abrir(tester, s, const Size(1440, 900), rota: '/pessoas/locais');
    final lista = tester.getTopLeft(find.byKey(Key('cartao-local-$id')));
    final painel = tester.getTopLeft(find.byKey(const Key('painel-local')));
    expect((lista.dy - painel.dy).abs(), lessThanOrEqualTo(1));
  });

  testWidgets('LfCampoData máscara e calendário', (tester) async {
    final ctrl = TextEditingController();
    await tester.pumpWidget(MaterialApp(
      theme: lfTema(),
      locale: const Locale('pt', 'BR'),
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('pt', 'BR')],
      home: Scaffold(body: LfCampoData(rotulo: 'Data de nascimento', controlador: ctrl, obrigatorio: true)),
    ));
    await tester.enterText(find.byType(TextFormField), '01011990');
    expect(ctrl.text, '01/01/1990');
    expect(LfCampoData.ler('01/01/1990'), DateTime(1990, 1, 1));

    await tester.tap(find.byTooltip('Abrir calendário'));
    await tester.pumpAndSettle();
    expect(find.text('Selecione a data'), findsOneWidget);
    expect(find.text('Confirmar'), findsOneWidget);
  });
}

Future<void> _abrir(WidgetTester tester, SessaoDemo s, Size tamanho, {String rota = '/pessoas/locais'}) async {
  tester.view.physicalSize = tamanho;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(LiferaApp(sessao: s, inicial: rota));
  await tester.pumpAndSettle();
}
