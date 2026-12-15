import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/app/rotas.dart';
import 'package:lifera/core/acesso/acesso.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('alterarPerfil troca o perfil da pessoa só na sessão', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    final alvo = s.pessoas.firstWhere((p) => p.perfil == Perfil.colaborador);
    s.alterarPerfil(alvo.id, Perfil.gestor);
    expect(s.pessoa(alvo.id)!.perfil, Perfil.gestor);
    expect(SessaoDemo(empresa: Exemplos.construtora).pessoa(alvo.id)!.perfil, Perfil.colaborador);
  });

  test('há aniversariante hoje e tempo de casa no mês nos dados de exemplo', () {
    final s = SessaoDemo(empresa: Exemplos.construtora);
    final hoje = Exemplos.hoje;
    expect(s.pessoas.any((p) => p.nascimento.month == hoje.month && p.nascimento.day == hoje.day), isTrue);
    expect(s.pessoas.any((p) => p.ingresso.month == hoje.month && p.ingresso.year < hoje.year), isTrue);
  });

  test('rotas da intranet ficam abertas para o colaborador; Conheça e Administração não', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    // R0b2: campos da Intranet redirecionam para o modal `/intranet/...`.
    expect(redirecionar('/diretorio', s), '/intranet/diretorio');
    expect(redirecionar('/diretorio/horizonte-3', s), '/intranet/diretorio/horizonte-3');
    expect(redirecionar('/aniversariantes', s), '/intranet/aniversariantes');
    expect(redirecionar('/humorometro', s), isNull);
    expect(redirecionar('/sobre', s), '/intranet/sobre');
    expect(redirecionar('/biblioteca', s), '/intranet/biblioteca');
    expect(redirecionar('/galeria', s), '/intranet/galeria');
    expect(redirecionar('/agenda', s), '/intranet/agenda');
    expect(redirecionar('/tarefas', s), isNull);
    expect(redirecionar('/admin/usuarios', s), '/inicio');
    expect(redirecionar('/conheca/vagas', s), '/inicio');
  });

  testWidgets('colaborador não vê Matrícula na ficha', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/diretorio/horizonte-3'));
    await tester.pumpAndSettle();
    expect(find.text('Matrícula'), findsNothing);
  });

  testWidgets('colaborador não vê Por departamento no Humorômetro', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/humorometro'));
    await tester.pumpAndSettle();
    expect(find.text('Humor por departamento'), findsNothing);
    expect(find.text('Muito ruim'), findsOneWidget);
    // V3 (aprovada em 2026-12-01): o voto não mostra o modo; o aviso fica só na visão da gestão.
    expect(find.text('O RH vê a sua resposta, para poder ajudar quando precisar.'), findsNothing);
  });

  testWidgets('Diretório em 1280 px seleciona no painel sem mudar a rota', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    final lista = [...s.pessoas]..sort((a, b) => a.nome.compareTo(b.nome));
    final alvo = lista[1];
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/diretorio'));
    await tester.pumpAndSettle();
    expect(find.text('Ficha completa'), findsOneWidget);
    await tester.ensureVisible(find.text(alvo.nome).first);
    await tester.tap(find.text(alvo.nome).first);
    await tester.pumpAndSettle();
    expect(find.text(alvo.email), findsWidgets);
    expect(find.text('Ficha completa'), findsOneWidget);
    expect(find.textContaining('encontre e fale com qualquer colega'), findsOneWidget);
  });

  testWidgets('Diretório em 800 px abre a ficha ao tocar', (tester) async {
    tester.view.physicalSize = const Size(800, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    final lista = [...s.pessoas]..sort((a, b) => a.nome.compareTo(b.nome));
    final alvo = lista[1];
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/diretorio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(alvo.nome).first);
    await tester.pumpAndSettle();
    expect(find.text('Ficha completa'), findsNothing);
    expect(find.text('Matrícula'), findsOneWidget);
    expect(find.textContaining('encontre e fale com qualquer colega'), findsNothing);
  });

  testWidgets('prévia do Novo comunicado muda ao digitar o título', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/comunicacao/novo'));
    await tester.pumpAndSettle();
    expect(find.text('Título do comunicado'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Campanha de vacinação 2026');
    await tester.pump();
    expect(find.text('Campanha de vacinação 2026'), findsWidgets);
    expect(find.text('Título do comunicado'), findsNothing);
  });

  testWidgets('colaborador não vê Confirmação de leitura no Comunicado', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    final c = s.comunicados.firstWhere((x) => x.exigeConfirmacao);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/comunicacao/${c.id}'));
    await tester.pumpAndSettle();
    expect(find.text('Confirmação de leitura'), findsNothing);
  });

  testWidgets('Módulos mostra Conheça → só em módulo não contratado', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.admin);
    final vendidos = Modulo.values.where((m) => m.produto != Produto.nucleo);
    final naoContratados = vendidos.where((m) => !Acesso.contratado(m, s.empresa)).length;
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/admin/modulos'));
    await tester.pumpAndSettle();
    expect(find.text('Conheça →'), findsNWidgets(naoContratados));
    expect(find.text('Contratado'), findsWidgets);
  });
}
