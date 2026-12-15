import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/app/rotas.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';
import 'package:lifera/dados/modelos.dart';

Future<void> _abrir(WidgetTester tester, SessaoDemo s, String rota, {Size tamanho = const Size(1440, 1400)}) async {
  await tester.binding.setSurfaceSize(tamanho);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(LiferaApp(sessao: s, inicial: rota));
  await tester.pumpAndSettle();
}

ConfigQuiz _quizDeTres() => ConfigQuiz(
      notaMinima: 70,
      tentativas: 2,
      perguntas: [
        for (var i = 1; i <= 3; i++) PerguntaQuiz(texto: 'Pergunta $i?', alternativas: ['A$i', 'B$i', 'C$i'], certa: 1),
      ],
    );

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('(a) RH cria um quiz de 3 perguntas e o colaborador responde', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.rh);
    final antes = s.conteudosBiblioteca().length;
    final c = s.criarConteudo(
      tipo: TipoConteudoBiblioteca.quiz,
      titulo: 'Quiz de teste',
      categoria: 'Segurança',
      naTrilha: true,
      etapa: 3,
      obrigatorio: true,
      prazoDias: 3,
      quiz: _quizDeTres(),
    );
    expect(c, isNotNull);
    expect(s.conteudosBiblioteca().length, antes + 1);
    expect(s.trilhaCompleta()[2].conteudo.id, c!.id);
    expect(s.trilhaCompleta()[2].etapa.obrigatoria, isTrue);

    s.trocarPerfil(Perfil.colaborador);
    final r = s.responderQuiz(c.id, [1, 1, 1]);
    expect(r, isNotNull);
    expect(r!.pct, 100);
    expect(r.passou, isTrue);
    expect(s.conteudoConcluido(c.id), isTrue);
    expect(s.podeTentarQuiz(c.id), isFalse);
  });

  test('(b) abaixo da nota não dá selo, deixa refazer e, sem tentativas, avisa o RH', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    final errado = [0, 0, 0];
    final r1 = s.responderQuiz('b5', errado)!;
    expect(r1.passou, isFalse);
    expect(s.conteudoConcluido('b5'), isFalse);
    expect(s.temSeloIntegracao, isFalse);
    expect(s.podeTentarQuiz('b5'), isTrue);
    s.responderQuiz('b5', errado);
    s.responderQuiz('b5', errado);
    expect(s.podeTentarQuiz('b5'), isFalse);
    expect(s.responderQuiz('b5', [2, 1, 1]), isNull);

    s.trocarPerfil(Perfil.rh);
    expect(s.avisosBibliotecaDe(s.eu.id).any((n) => n.titulo.contains('sem tentativas')), isTrue);
  });

  test('(c) fechar a trilha obrigatória dá o selo uma vez e avisa o RH', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    expect(s.marcarConcluido('b4'), isTrue);
    expect(s.temSeloIntegracao, isFalse);
    s.responderQuiz('b5', [2, 1, 1]);
    expect(s.integracaoBibConcluida, isTrue);
    expect(s.temSeloIntegracao, isTrue);

    s.trocarPerfil(Perfil.rh);
    final avisos = s.avisosBibliotecaDe(s.eu.id).where((n) => n.titulo.contains('concluiu a trilha')).toList();
    expect(avisos.length, 1);
  });

  testWidgets('(d) quiz sem alternativa certa não publica; com ela publica', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.rh);
    expect(
      s.criarConteudo(
        tipo: TipoConteudoBiblioteca.quiz,
        titulo: 'Sem certa',
        categoria: 'Segurança',
        quiz: ConfigQuiz(perguntas: [PerguntaQuiz(texto: 'P?', alternativas: ['a', 'b'])]),
      ),
      isNull,
    );
    final antes = s.conteudosBiblioteca().length;

    await _abrir(tester, s, '/biblioteca/novo');
    await tester.tap(find.byType(DropdownButton<TipoConteudoBiblioteca>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quiz').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Quiz pela tela');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();

    final campos = find.byType(TextFormField);
    await tester.enterText(campos.at(0), 'Qual é a certa?');
    await tester.enterText(campos.at(1), 'Esta');
    await tester.enterText(campos.at(2), 'Aquela');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Publicar quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Marque a alternativa certa.'), findsOneWidget);
    expect(s.conteudosBiblioteca().length, antes);

    await tester.tap(find.bySemanticsLabel('Marcar alternativa 1 da pergunta 1 como certa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Publicar quiz'));
    await tester.pumpAndSettle();
    expect(s.conteudosBiblioteca().length, antes + 1);
    expect(s.conteudosBiblioteca().last.titulo, 'Quiz pela tela');
    expect(s.quizDe(s.conteudosBiblioteca().last.id)!.perguntas.single.certa, 0);
  });

  testWidgets('(e) RH reordena uma etapa e a nova ordem vale para todos', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.rh);
    final antes = s.trilhaCompleta().map((x) => x.conteudo.id).toList();
    await _abrir(tester, s, '/biblioteca/trilha');
    await tester.tap(find.byTooltip('Descer').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar trilha'));
    await tester.pumpAndSettle();

    final depois = s.trilhaCompleta().map((x) => x.conteudo.id).toList();
    expect(depois[0], antes[1]);
    expect(depois[1], antes[0]);
    s.trocarPerfil(Perfil.colaborador);
    expect(s.trilhaCompleta().map((x) => x.conteudo.id).toList(), depois);
    expect(s.conteudo(antes[0])!.etapaTrilha, 2);
  });

  testWidgets('colaborador faz o quiz pela tela: envia só com tudo respondido e vê a nota', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    await _abrir(tester, s, '/biblioteca/quiz/b5');
    await tester.tap(find.text('2,0 m'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Só o responsável pela área'));
    await tester.pumpAndSettle();
    expect(find.text('Seu resultado'), findsNothing);
    await tester.tap(find.text('Enviar respostas'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Seu resultado'), findsNothing);
    await tester.tap(find.text('Avisar o gestor e não usar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enviar respostas'));
    await tester.pumpAndSettle();
    expect(find.text('Seu resultado'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Aprovado'), findsOneWidget);
    expect(s.conteudoConcluido('b5'), isTrue);
  });

  testWidgets('quiz abaixo da nota oferece Refazer', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    await _abrir(tester, s, '/biblioteca/quiz/b5');
    await tester.tap(find.text('1,0 m'));
    await tester.tap(find.text('Qualquer colega'));
    await tester.tap(find.text('Usar com cuidado'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enviar respostas'));
    await tester.pumpAndSettle();
    expect(find.text('Abaixo da nota'), findsOneWidget);
    expect(find.text('Refazer'), findsOneWidget);
    await tester.tap(find.text('Refazer'));
    await tester.pumpAndSettle();
    expect(find.text('Seu resultado'), findsNothing);
    expect(find.text('Enviar respostas'), findsOneWidget);
  });

  testWidgets('colaborador não vê as ações de gestão e a rota é barrada', (tester) async {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    await _abrir(tester, s, '/biblioteca');
    expect(find.text('Meu progresso'), findsOneWidget);
    expect(find.text('Novo conteúdo'), findsNothing);
    expect(find.text('Editar trilha'), findsNothing);
    expect(find.text('Novos colaboradores'), findsNothing);
    expect(redirecionar('/biblioteca/novo', s), '/intranet/biblioteca');
    expect(redirecionar('/biblioteca/trilha', s), '/intranet/biblioteca');
    s.trocarPerfil(Perfil.rh);
    expect(redirecionar('/biblioteca/novo', s), '/intranet/biblioteca/novo');
  });
}
