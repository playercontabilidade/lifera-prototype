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
import 'package:lifera/dados/modelos.dart';
import 'package:lifera/dados/ponto/enums_ponto.dart';
import 'package:lifera/modulos/pessoas/colaborador_novo_tela.dart';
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
    // Na F3 a aba não existia; a F6 (spec D1) a acrescenta por último.
    expect(find.text('Auditoria'), findsOneWidget);

    final labels = ['Colaboradores', 'Departamentos', 'Locais de trabalho', 'Motivos de desligamento', 'Campos personalizados'];
    final xs = [for (final t in labels) tester.getTopLeft(find.text(t).first).dx];
    for (var i = 1; i < xs.length; i++) {
      expect(xs[i], greaterThan(xs[i - 1]));
    }

    await tester.tap(find.text('Locais de trabalho'));
    await tester.pumpAndSettle();
    expect(GoRouter.of(tester.element(find.byType(LfCasca))).state.uri.path, '/pessoas/locais');
  });

  testWidgets('3 colaboradores lista de gestão', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    final ativos = s.pessoas.where((p) => p.cadastro == SituacaoCadastro.ativo).length;
    await _abrir(tester, s, const Size(1440, 900), rota: '/pessoas/colaboradores');
    expect(find.text(Fmt.plural(ativos, 'colaborador ativo', 'colaboradores ativos')), findsOneWidget);
    expect(find.text('COLABORADOR'), findsOneWidget);
    expect(find.text('PONTO'), findsWidgets);
    expect(find.text('Pendências do cadastro'), findsOneWidget);
    expect(find.text('Sem escala'), findsWidgets);
    expect(find.text('Sem canal: ponto bloqueado'), findsOneWidget);
    expect(find.text('Sem local de trabalho'), findsOneWidget);
    expect(find.text('Por departamento'), findsOneWidget);

    await tester.tap(find.text('Inativos'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: find.byKey(const Key('caixa-colaboradores')), matching: find.text('Marcos Freitas')),
      findsWidgets,
    );
    expect(
      find.descendant(of: find.byKey(const Key('caixa-colaboradores')), matching: find.text('Inativo')),
      findsWidgets,
    );
    expect(
      find.descendant(of: find.byKey(const Key('caixa-colaboradores')), matching: find.text('Marina Couto')),
      findsNothing,
    );

    await tester.tap(find.text('Ativos'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Camila Duarte').first);
    await tester.tap(find.text('Camila Duarte').first);
    await tester.pumpAndSettle();
    expect(GoRouter.of(tester.element(find.byType(LfCasca))).state.uri.path, '/pessoas/colaboradores/horizonte-5');

    GoRouter.of(tester.element(find.byType(LfCasca))).go('/pessoas/colaboradores');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Filtrar por campo'));
    await tester.tap(find.text('Filtrar por campo'));
    await tester.pumpAndSettle();
    expect(find.text('Filtrar colaboradores'), findsOneWidget);
    await tester.tap(find.text('Aplicar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('filtro por campo ainda não muda a lista'), findsOneWidget);
  });

  test('3b Fmt.casa', () {
    expect(Fmt.casa('ines', ['Inês']), isTrue);
    expect(Fmt.casa('', ['x']), isTrue);
    expect(Fmt.casa('z', ['abc', null]), isFalse);
  });

  testWidgets('3b busca em Colaboradores, Locais, Departamentos, Motivos e Campos', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    await _abrir(tester, s, const Size(1440, 900), rota: '/pessoas/colaboradores');

    await tester.enterText(find.byType(TextField).first, 'engenheiro');
    await tester.pumpAndSettle();
    expect(find.text('Ricardo Alves'), findsWidgets);
    expect(find.text('Camila Duarte'), findsNothing);

    await tester.enterText(find.byType(TextField).first, 'sonia');
    await tester.pumpAndSettle();
    expect(find.text('Sônia Batista'), findsWidgets);

    await tester.enterText(find.byType(TextField).first, 'zzzzinexistente');
    await tester.pumpAndSettle();
    expect(find.text('Nenhum colaborador encontrado'), findsOneWidget);

    GoRouter.of(tester.element(find.byType(LfCasca))).go('/pessoas/locais');
    await tester.pumpAndSettle();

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

  testWidgets('5 novo colaborador passo 1', (tester) async {
    await _abrir(tester, SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin), const Size(1440, 900),
        rota: '/pessoas/colaboradores/novo');
    expect(find.text('Dados pessoais'), findsWidgets);
    expect(find.byIcon(Icons.calendar_today_outlined), findsOneWidget);

    await tester.tap(find.text('Próximo'));
    await tester.pumpAndSettle();
    expect(find.text('CPF é obrigatório'), findsOneWidget);
    expect(find.text('Nome é obrigatório'), findsOneWidget);
    expect(find.text('Data de nascimento é obrigatória'), findsOneWidget);
    expect(find.text('Dados pessoais'), findsWidgets);

    final campos = find.byType(TextFormField);
    await tester.enterText(campos.at(2), '01011990');
    await tester.pumpAndSettle();
    expect(find.text('01/01/1990'), findsOneWidget);

    await tester.tap(find.byTooltip('Abrir calendário'));
    await tester.pumpAndSettle();
    expect(find.text('Selecione a data'), findsOneWidget);
    await tester.tap(find.text('15').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();

    await tester.enterText(campos.at(1), 'Ana Teste da Silva');
    await tester.pumpAndSettle();
    expect(find.text('Ana Teste da Silva'), findsWidgets);

    await tester.enterText(campos.at(0), '123.456.789-00');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Próximo'));
    await tester.pumpAndSettle();
    expect(find.text('Vínculo e ponto'), findsWidgets);
    expect(find.text('Realiza controle de ponto?'), findsOneWidget);
  });

  test('6 sugestaoSistema e sugestaoExterna', () {
    Pessoa p({required String matricula, String? matriculaExterna}) => Pessoa(
          id: matricula,
          nome: 'X',
          cargo: 'Y',
          departamento: 'Z',
          unidade: 'U',
          turno: 'T',
          email: 'a@b.c',
          ramal: '1',
          matricula: matricula,
          ingresso: DateTime(2020),
          nascimento: DateTime(1990),
          situacao: SituacaoPonto.presente,
          perfil: Perfil.colaborador,
          matriculaExterna: matriculaExterna,
        );
    expect(ColaboradorNovoTela.sugestaoSistema([p(matricula: 'HZ01159'), p(matricula: 'HZ01001')]), 'HZ01160');
    expect(ColaboradorNovoTela.sugestaoExterna([p(matricula: 'HZ00001'), p(matricula: 'HZ00002', matriculaExterna: '2005')]), '2006');
    expect(ColaboradorNovoTela.sugestaoExterna([p(matricula: 'HZ00001')]), '1001');
  });

  testWidgets('6 novo colaborador passos 2 a 4', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    final sugSis = ColaboradorNovoTela.sugestaoSistema(s.pessoas);
    final sugExt = ColaboradorNovoTela.sugestaoExterna(s.pessoas);
    final cargo = '${s.cargos.first.nome} (${s.departamentos.firstWhere((d) => d.id == s.cargos.first.departamentoId).nome})';
    final local = s.locais.first.apelido;
    final escala = s.escalas.firstWhere((e) => e.ativa).nome;

    await _abrir(tester, s, const Size(1440, 1100), rota: '/pessoas/colaboradores/novo');

    await tester.tap(find.text('Campos adicionais'));
    await tester.pumpAndSettle();
    expect(find.text('CPF'), findsWidgets);

    final p1 = find.byType(TextFormField);
    await tester.enterText(p1.at(0), '123.456.789-00');
    await tester.enterText(p1.at(1), 'Ana Teste');
    await tester.enterText(p1.at(2), '01011990');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Próximo'));
    await tester.pumpAndSettle();
    expect(find.text('Vínculo e ponto'), findsWidgets);

    await tester.tap(find.text('Próximo'));
    await tester.pumpAndSettle();
    expect(find.text('Cargo é obrigatório'), findsOneWidget);
    expect(find.text('Salário é obrigatório'), findsOneWidget);
    expect(find.text('Local de trabalho é obrigatório'), findsOneWidget);
    expect(find.text('Escala é obrigatória'), findsOneWidget);
    expect(find.text('Email é obrigatório'), findsOneWidget);
    expect(find.text('Login é obrigatório'), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('Local de trabalho é obrigatório'), findsNothing);
    expect(find.text('Escala é obrigatória'), findsNothing);
    expect(find.text('Escala e local de trabalho ficam opcionais'), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('Exige escala e local de trabalho'), findsOneWidget);

    // C8 (2026-12-11): seleção com mais de 7 opções abre popover com busca; toca na seta do LfSelecao, que serve aos dois tipos.
    await tester.tap(find.descendant(of: find.byWidgetPredicate((w) => w is LfSelecao<String>).at(0), matching: find.byIcon(Icons.expand_more)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(cargo).last);
    await tester.pumpAndSettle();

    final p2 = find.byType(TextFormField);
    await tester.enterText(p2.at(0), '3500');
    await tester.enterText(p2.at(1), 'ana@teste.com');
    await tester.enterText(p2.at(2), 'ana.teste');
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(of: find.byWidgetPredicate((w) => w is LfSelecao<String>).at(1), matching: find.byIcon(Icons.expand_more)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(local).last);
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(of: find.byWidgetPredicate((w) => w is LfSelecao<String>).at(2), matching: find.byIcon(Icons.expand_more)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(escala).last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Próximo'));
    await tester.pumpAndSettle();
    expect(find.text('Contrato e canais'), findsWidgets);
    expect(find.text(sugSis), findsWidgets);
    expect(find.textContaining('Sugerir $sugExt'), findsOneWidget);
    expect(find.textContaining('Controle de ponto'), findsOneWidget);
    expect(find.textContaining('Sem canal'), findsOneWidget);

    await tester.tap(find.textContaining('Sugerir'));
    await tester.pumpAndSettle();
    expect(find.text(sugExt), findsWidgets);

    await tester.tap(find.text(CanalPonto.aplicativoMobile.rotulo));
    await tester.pumpAndSettle();
    expect(find.text('O colaborador pode bater o ponto por 1 canal.'), findsOneWidget);
    expect(find.text('Sem canal: ponto bloqueado'), findsNothing);

    await tester.ensureVisible(find.textContaining('Data de admissão'));
    final p3 = find.byType(TextFormField);
    expect(p3, findsAtLeastNWidgets(2));
    await tester.enterText(p3.at(0), '01012024');
    await tester.enterText(p3.at(1), '15032024');
    await tester.pumpAndSettle();
    expect(find.text('01/01/2024'), findsOneWidget);
    expect(find.text('15/03/2024'), findsOneWidget);

    await tester.ensureVisible(find.text('Próximo'));
    await tester.tap(find.text('Próximo'));
    await tester.pumpAndSettle();
    expect(find.text('Data de admissão é obrigatória'), findsNothing);
    expect(find.textContaining('Tamanho do uniforme'), findsOneWidget);
    expect(find.textContaining('Possui CNH'), findsOneWidget);

    await tester.tap(find.text('Finalizar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('o colaborador não foi criado'), findsOneWidget);
    expect(GoRouter.of(tester.element(find.byType(LfCasca))).state.uri.path, '/pessoas/colaboradores');
  });

  testWidgets('7 perfil e hist modificações', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    final comAlt = s.pessoas.firstWhere((p) => p.ativo && s.alteracoesDe(p.id).isNotEmpty);
    final semAlt = s.pessoas.firstWhere((p) => p.ativo && s.alteracoesDe(p.id).isEmpty);
    final alts = s.alteracoesDe(comAlt.id);

    await _abrir(tester, s, const Size(1440, 1100), rota: '/pessoas/colaboradores/${comAlt.id}');
    expect(find.text(comAlt.nome), findsWidgets);
    expect(find.text('Informações pessoais'), findsOneWidget);
    expect(find.text('Informações contratuais'), findsOneWidget);
    expect(find.text('Registro de ponto'), findsOneWidget);
    expect(find.text('Só para a gestão'), findsOneWidget);
    expect(find.text('Escala'), findsWidgets);
    expect(find.text('Ações do RH'), findsOneWidget);
    expect(find.text('Resetar senha'), findsOneWidget);
    expect(find.text('Alterar departamento'), findsOneWidget);
    expect(find.text('Alterar cargo'), findsOneWidget);

    await tester.ensureVisible(find.text('Editar'));
    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();
    expect(find.text('Salvar'), findsOneWidget);
    expect(find.text('Cancelar'), findsOneWidget);
    expect(find.byType(LfCampo), findsWidgets);
    expect(find.byType(LfCampoData), findsWidgets);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('Editar'), findsOneWidget);

    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('nada foi salvo'), findsOneWidget);

    await tester.tap(find.text('Hist. modificações'));
    await tester.pumpAndSettle();
    expect(find.text('${alts.length}'), findsWidgets);
    expect(find.text(alts.first.tipo), findsWidgets);
    expect(find.text(alts.first.descricao), findsOneWidget);

    GoRouter.of(tester.element(find.byType(LfCasca))).go('/pessoas/colaboradores/${semAlt.id}');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hist. modificações'));
    await tester.pumpAndSettle();
    expect(find.text('Nenhuma modificação registrada'), findsOneWidget);

    GoRouter.of(tester.element(find.byType(LfCasca))).go('/pessoas/colaboradores/id-inexistente');
    await tester.pumpAndSettle();
    expect(GoRouter.of(tester.element(find.byType(LfCasca))).state.uri.path, '/pessoas/colaboradores');
  });

  testWidgets('8 tela inteira Colaboradores Locais e Novo em 1920 e 2560', (tester) async {
    for (final rota in ['/pessoas/colaboradores', '/pessoas/locais', '/pessoas/colaboradores/novo']) {
      for (final largura in [1920.0, 2560.0]) {
        await _abrir(tester, SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin), Size(largura, 1000),
            rota: rota);
        expect(tester.getSize(find.byType(LfLayoutLateral)).width, largura - 228 - 2 * 32);
        if (rota == '/pessoas/colaboradores/novo') {
          final caixas = tester.widgetList<ConstrainedBox>(
            find.descendant(of: find.byType(ColaboradorNovoTela), matching: find.byType(ConstrainedBox)),
          );
          expect(
            caixas.where((b) => b.constraints.maxWidth.isFinite && b.constraints.minWidth == 0),
            isEmpty,
          );
        } else {
          final caixas = tester.widgetList<ConstrainedBox>(
            find.descendant(of: find.byType(PessoasMoldura), matching: find.byType(ConstrainedBox)),
          );
          expect(
            caixas.where((b) => b.constraints.maxWidth.isFinite && b.constraints.minWidth == 0),
            isEmpty,
          );
        }
      }
    }
  });

  testWidgets('9 alinhamento Locais e Colaboradores lista × painel', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    final id = s.locais.first.id;
    await _abrir(tester, s, const Size(1440, 900), rota: '/pessoas/locais');
    final lista = tester.getTopLeft(find.byKey(Key('cartao-local-$id')));
    final painel = tester.getTopLeft(find.byKey(const Key('painel-local')));
    expect((lista.dy - painel.dy).abs(), lessThanOrEqualTo(1));

    GoRouter.of(tester.element(find.byType(LfCasca))).go('/pessoas/colaboradores');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('caixa-colaboradores')), findsOneWidget);
    final caixa = tester.getTopLeft(find.byKey(const Key('caixa-colaboradores')));
    final pend = tester.getTopLeft(find.byKey(const Key('painel-pendencias')));
    expect((caixa.dy - pend.dy).abs(), lessThanOrEqualTo(1));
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
