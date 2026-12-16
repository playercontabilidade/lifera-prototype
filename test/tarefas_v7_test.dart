import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/app/rotas.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/casca/lf_casca.dart';
import 'package:lifera/core/design_system/lf.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';
import 'package:lifera/dados/modelos.dart';
import 'package:lifera/dados/ponto/enums_ponto.dart';

DateTime _hoje() => DateTime(Exemplos.hoje.year, Exemplos.hoje.month, Exemplos.hoje.day);

Future<void> _abrir(WidgetTester tester, SessaoDemo s, String rota, {Size tamanho = const Size(1440, 1000)}) async {
  await tester.binding.setSurfaceSize(tamanho);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(LiferaApp(sessao: s, inicial: rota));
  await tester.pumpAndSettle();
}

String _digitos(DateTime d) => '${d.day.toString().padLeft(2, '0')}${d.month.toString().padLeft(2, '0')}${d.year}';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('(a) cadastrar pessoa nova cria o checklist com os prazos certos', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    final cargo = '${s.cargos.first.nome} (${s.departamentos.firstWhere((d) => d.id == s.cargos.first.departamentoId).nome})';
    final local = s.locais.first.apelido;
    final escala = s.escalas.firstWhere((e) => e.ativa).nome;
    final entrada = _hoje().add(const Duration(days: 10));

    await _abrir(tester, s, '/pessoas/colaboradores/novo', tamanho: const Size(1440, 1100));
    final p1 = find.byType(TextFormField);
    await tester.enterText(p1.at(0), '123.456.789-00');
    await tester.enterText(p1.at(1), 'Ana Teste');
    await tester.enterText(p1.at(2), '01011990');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Próximo'));
    await tester.pumpAndSettle();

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

    await tester.tap(find.text(CanalPonto.aplicativoMobile.rotulo));
    await tester.pumpAndSettle();
    final p3 = find.byType(TextFormField);
    await tester.enterText(p3.at(0), _digitos(entrada));
    await tester.enterText(p3.at(1), _digitos(entrada));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Próximo'));
    await tester.tap(find.text('Próximo'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Finalizar'));
    await tester.tap(find.text('Finalizar'));
    await tester.pumpAndSettle();

    final novos = s.pessoasEmIntegracao().where((id) => id.contains('novo')).toList();
    expect(novos, hasLength(1));
    final tarefas = s.tarefasIntegracao(novos.first);
    expect(tarefas, hasLength(s.modeloChecklist.total));
    expect(tarefas, hasLength(11));
    // prazo = entrada + dias relativos do modelo (negativo = antes).
    final modelo = [for (final f in s.modeloChecklist.fases) ...f.tarefas];
    for (final (i, t) in tarefas.indexed) {
      expect(t.prazoDia, entrada.add(Duration(days: modelo[i].prazoDias)), reason: t.titulo);
      expect(t.titulo, modelo[i].titulo);
    }
    expect(tarefas.first.prazoDia, entrada.subtract(const Duration(days: 3)));
    expect(tarefas.where((t) => t.doIntegrante), hasLength(3));
    expect(s.avisosTarefasDe('${s.empresa.id}-1').any((n) => n.titulo.contains('Ana Teste')), isTrue);
  });

  testWidgets('(a) tela do checklist gerado mostra datas, quem faz o quê e plural', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.rh);
    final entrada = _hoje().add(const Duration(days: 7));
    final nova = s.gerarChecklist(nome: 'Bruno Lima', cargo: 'Pedreiro', entrada: entrada);
    await _abrir(tester, s, '/tarefas/gerado/${nova.id}');
    expect(find.text('Checklist de integração criado para Bruno Lima'), findsOneWidget);
    expect(find.text('Quem faz o quê'), findsOneWidget);
    expect(find.text('Avisos enviados agora'), findsOneWidget);
    expect(find.text('TI: 1 tarefa para você'), findsOneWidget);
    expect(find.text('RH: 2 tarefas para você'), findsOneWidget);
    expect(find.textContaining('11 tarefas'), findsWidgets);
  });

  testWidgets('(b) responsável conclui com comentário e o progresso sobe', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.rh);
    final nova = s.gerarChecklist(nome: 'Bruno Lima', cargo: 'Pedreiro', entrada: _hoje().add(const Duration(days: 1)));
    final antes = {for (final id in s.pessoasEmIntegracao()) id: s.progressoDe(id).feitas};
    await _abrir(tester, s, '/tarefas/minhas');
    final alvo = s.minhasTarefas().where((t) => !t.feita && t.pessoaId == nova.id && t.responsavelId == s.eu.id).first;
    final botao = find.bySemanticsLabel('Concluir ${alvo.titulo}');
    // Vários colaboradores têm tarefa com o mesmo título: abre a de Bruno Lima.
    await tester.ensureVisible(botao.first);
    await tester.tap(botao.first);
    await tester.pumpAndSettle();
    expect(find.text('Concluir tarefa'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Entregue na recepção');
    await tester.pump();
    await tester.tap(find.widgetWithText(LfBotao, 'Concluir'));
    await tester.pumpAndSettle();
    final feitas = [for (final t in s.todasTarefas()) if (t.feita && t.comentario == 'Entregue na recepção') t];
    expect(feitas, hasLength(1));
    expect(feitas.first.concluidaPor, s.eu.id);
    expect(feitas.first.concluidaEm, isNotNull);
    for (final id in antes.keys) {
      expect(s.progressoDe(id).feitas, antes[id]! + (id == feitas.first.pessoaId ? 1 : 0), reason: id);
    }
    expect(find.text('Tarefa concluída'), findsOneWidget);
  });

  test('(b) concluir fecha a integração e avisa o RH', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    final nova = s.gerarChecklist(nome: 'Bruno Lima', cargo: 'Pedreiro', entrada: _hoje());
    expect(s.integracaoConcluida(nova.id), isFalse);
    for (final t in s.tarefasIntegracao(nova.id)) {
      expect(s.concluirTarefa(t.id, comentario: '  '), isTrue);
    }
    expect(s.integracaoConcluida(nova.id), isTrue);
    expect(s.tarefasIntegracao(nova.id).every((t) => t.comentario == null && t.concluidaPor == s.eu.id), isTrue);
    expect(s.avisosTarefasDe('${s.empresa.id}-1').any((n) => n.titulo.contains('Integração concluída')), isTrue);
  });

  testWidgets('(c) tarefa atrasada aparece com selo e avisa o RH', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.rh);
    final nova = s.gerarChecklist(nome: 'Bruno Lima', cargo: 'Pedreiro', entrada: _hoje().subtract(const Duration(days: 10)));
    final atrasadas = s.tarefasIntegracao(nova.id).where((t) => t.atrasada).toList();
    expect(atrasadas, isNotEmpty);
    // atrasada = prazo passou e status diferente de feito
    expect(atrasadas.every((t) => t.prazoDia!.isBefore(_hoje()) && !t.feita), isTrue);
    final rh = s.avisosTarefasDe('${s.empresa.id}-1');
    expect(rh.where((n) => n.titulo.startsWith('Tarefa atrasada')).length, greaterThanOrEqualTo(atrasadas.length));
    // concluir tira a tarefa das atrasadas
    s.mudarTarefa(atrasadas.first.id, StatusTarefa.feito);
    expect(s.tarefasIntegracao(nova.id).where((t) => t.atrasada), hasLength(atrasadas.length - 1));

    await _abrir(tester, s, '/tarefas/minhas');
    expect(find.text('ATRASADAS'), findsOneWidget);
    expect(find.textContaining('atrasada há'), findsWidgets);
  });

  testWidgets('(c) detalhe da integração mostra o selo Atrasada', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.rh);
    s.gerarChecklist(nome: 'Bruno Lima', cargo: 'Pedreiro', entrada: _hoje().subtract(const Duration(days: 10)));
    await _abrir(tester, s, '/tarefas');
    await tester.tap(find.text('Bruno Lima').last);
    await tester.pumpAndSettle();
    expect(find.text('Atrasada'), findsWidgets);
  });

  test('(d) editar o modelo não muda a integração em andamento', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.rh);
    final nova = s.gerarChecklist(nome: 'Bruno Lima', cargo: 'Pedreiro', entrada: _hoje().add(const Duration(days: 5)));
    final antes = [for (final t in s.tarefasIntegracao(nova.id)) (t.id, t.titulo, t.prazoDia, t.responsavelId)];
    final seed = s.tarefasIntegracao('${s.empresa.id}-9').length;

    final novo = s.modeloChecklist.copia();
    novo.fases.first.tarefas.removeAt(0);
    novo.fases[1].tarefas.first.titulo = 'Título alterado';
    novo.fases[1].tarefas.first.prazoDias = 3;
    s.salvarModeloChecklist(novo);

    expect([for (final t in s.tarefasIntegracao(nova.id)) (t.id, t.titulo, t.prazoDia, t.responsavelId)], antes);
    expect(s.tarefasIntegracao('${s.empresa.id}-9'), hasLength(seed));
    final outra = s.gerarChecklist(nome: 'Outra Pessoa', cargo: 'Pedreiro', entrada: _hoje());
    expect(s.tarefasIntegracao(outra.id), hasLength(10));
    expect(s.tarefasIntegracao(outra.id).any((t) => t.titulo == 'Título alterado'), isTrue);
  });

  testWidgets('(d) editor do modelo: reordenar, obrigatória e salvar', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.rh);
    await _abrir(tester, s, '/tarefas/modelo', tamanho: const Size(1920, 1400));
    expect(find.text('Modelo de checklist'), findsWidgets);
    expect(find.text('PRÉVIA'), findsOneWidget);
    expect(find.textContaining('integrações em andamento ficam como estão'), findsOneWidget);
    final primeira = s.modeloChecklist.fases.first.tarefas.first.titulo;
    final segunda = s.modeloChecklist.fases.first.tarefas[1].titulo;
    await tester.tap(find.byTooltip('Descer').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar modelo'));
    await tester.pumpAndSettle();
    expect(s.modeloChecklist.fases.first.tarefas.first.titulo, segunda);
    expect(s.modeloChecklist.fases.first.tarefas[1].titulo, primeira);
    expect(GoRouter.of(tester.element(find.byType(LfCasca))).state.uri.path, '/tarefas');
  });

  testWidgets('(e) colaborador não vê tarefas de outro nem edita o modelo', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    s.gerarChecklist(nome: 'Bruno Lima', cargo: 'Pedreiro', entrada: _hoje());
    final todas = s.todasTarefas();
    final alheia = todas.firstWhere((t) => !t.feita && t.responsavelId != null && t.responsavelId != s.eu.id);
    expect(s.minhasTarefas().every((t) => t.responsavelId == s.eu.id || (t.doIntegrante && t.pessoaId == s.eu.id)), isTrue);
    expect(s.minhasTarefas().any((t) => t.id == alheia.id), isFalse);
    expect(s.concluirTarefa(alheia.id), isFalse);
    expect(s.tarefasIntegracao(alheia.pessoaId!).firstWhere((t) => t.id == alheia.id).feita, isFalse);
    expect(redirecionar('/tarefas/modelo', s), '/tarefas');

    await _abrir(tester, s, '/tarefas');
    expect(find.text('Minhas tarefas'), findsWidgets);
    expect(find.text('Editar modelo'), findsNothing);
    expect(find.text('Nova tarefa'), findsNothing);
    expect(find.text('Quem espera por você'), findsNothing);
    expect(find.text(alheia.titulo), findsNothing);
  });

  testWidgets('RH cria nova tarefa para uma pessoa em integração', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.rh);
    final nova = s.gerarChecklist(nome: 'Bruno Lima', cargo: 'Pedreiro', entrada: _hoje().add(const Duration(days: 2)));
    await _abrir(tester, s, '/tarefas/minhas');
    await tester.tap(find.text('Nova tarefa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Criar tarefa'));
    await tester.pumpAndSettle();
    expect(find.text('Informe o título da tarefa'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Entregar crachá');
    await tester.pump();
    await tester.tap(find.text('Criar tarefa'));
    await tester.pumpAndSettle();
    final todas = [for (final id in s.pessoasEmIntegracao()) ...s.tarefasIntegracao(id)];
    final criada = todas.where((t) => t.titulo == 'Entregar crachá').toList();
    expect(criada, hasLength(1));
    expect(criada.first.prazoDia, s.entradaDe(criada.first.pessoaId!).add(const Duration(days: 1)));
    expect(s.tarefasIntegracao(nova.id).length + s.tarefasIntegracao('${s.empresa.id}-5').length, greaterThan(0));
    expect(find.text('Tarefa criada e responsável avisado'), findsOneWidget);
  });
}
