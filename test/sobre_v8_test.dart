import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/core/util/formatos.dart';
import 'package:lifera/dados/exemplos.dart';

SessaoDemo _sessao(Perfil p) => SessaoDemo(empresa: Exemplos.construtora, perfil: p);

Future<void> _abrir(WidgetTester tester, SessaoDemo s, {Size tamanho = const Size(1440, 3200)}) async {
  await tester.binding.setSurfaceSize(tamanho);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/sobre'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('(a) editar a missão e publicar muda para o colaborador', () {
    final s = _sessao(Perfil.rh);
    final base = s.sobre();
    expect(s.publicarSobre(base.copiaCom(missao: 'Nova missão da empresa.')), isTrue);
    s.trocarPerfil(Perfil.colaborador);
    expect(s.sobre().missao, 'Nova missão da empresa.');
  });

  test('(b) rascunho não aparece para o colaborador nem vira publicação', () {
    final s = _sessao(Perfil.rh);
    final original = s.sobre().missao;
    s.salvarRascunhoSobre(s.sobre().copiaCom(missao: 'Só rascunho'));
    expect(s.rascunhoSobre!.missao, 'Só rascunho');
    s.trocarPerfil(Perfil.colaborador);
    expect(s.rascunhoSobre, isNull);
    expect(s.sobre().missao, original);
    s.salvarRascunhoSobre(s.sobre().copiaCom(missao: 'Invasão'));
    s.trocarPerfil(Perfil.rh);
    expect(s.rascunhoSobre!.missao, 'Só rascunho', reason: 'colaborador não grava rascunho');
    s.descartarRascunhoSobre();
    expect(s.rascunhoSobre, isNull);
  });

  testWidgets('(c) valor novo entra reordenado pela tela e chega ao colaborador', (tester) async {
    final s = _sessao(Perfil.rh);
    final antes = s.sobre().valores.map((v) => v.titulo).toList();
    await _abrir(tester, s);
    await tester.tap(find.text('Editar página'));
    await tester.pumpAndSettle();
    expect(find.text('Nada para publicar'), findsOneWidget);

    await tester.ensureVisible(find.text('Adicionar valor'));
    await tester.tap(find.text('Adicionar valor'));
    await tester.pumpAndSettle();
    final campos = find.byType(TextFormField);
    final iNovo = 4 + antes.length * 2;
    await tester.enterText(campos.at(iNovo), 'Valor novo');
    await tester.enterText(campos.at(iNovo + 1), 'Texto do valor novo');
    await tester.pumpAndSettle();
    expect(find.text('Há alterações ainda não publicadas'), findsOneWidget);

    await tester.ensureVisible(find.byTooltip('Subir').at(antes.length));
    await tester.tap(find.byTooltip('Subir').at(antes.length));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Publicar alterações').last);
    await tester.pumpAndSettle();

    final depois = s.sobre().valores.map((v) => v.titulo).toList();
    expect(depois.length, antes.length + 1);
    expect(depois[antes.length - 1], 'Valor novo');
    expect(depois.last, antes.last);

    s.trocarPerfil(Perfil.colaborador);
    expect(s.sobre().valores.map((v) => v.titulo).toList(), depois);
  });

  test('(d) rodapé mostra autor e data da última publicação', () {
    final s = _sessao(Perfil.rh);
    expect(s.ultimaAlteracaoSobre.por, 'Marina Couto');
    final autor = s.eu.nome;
    s.publicarSobre(s.sobre().copiaCom(tagline: 'Frase nova.'));
    expect(s.ultimaAlteracaoSobre.por, autor);
    expect(s.ultimaAlteracaoSobre.resumo, contains('identidade'));
    expect(Fmt.diaMes(s.ultimaAlteracaoSobre.em), Fmt.diaMes(DateTime.now()));
  });

  testWidgets('(d) o colaborador vê o rodapé "Atualizado em" com o autor', (tester) async {
    final s = _sessao(Perfil.rh);
    s.publicarSobre(s.sobre().copiaCom(missao: 'Missão atualizada.'));
    final autor = s.eu.nome;
    s.trocarPerfil(Perfil.colaborador);
    await _abrir(tester, s);
    final rodape = tester.widget<Text>(find.byKey(const ValueKey('sobre-atualizado')));
    expect(rodape.data, contains(autor));
    expect(rodape.data, contains(Fmt.diaMes(DateTime.now())));
  });

  testWidgets('(e) colaborador não vê Editar página', (tester) async {
    final s = _sessao(Perfil.colaborador);
    await _abrir(tester, s);
    expect(find.text('Editar página'), findsNothing);
  });

  test('missão vazia não publica, sem mudança não publica e colaborador não publica', () {
    final s = _sessao(Perfil.rh);
    expect(s.publicarSobre(s.sobre().copiaCom(missao: '   ')), isFalse);
    expect(s.publicarSobre(s.sobre()), isFalse);
    s.trocarPerfil(Perfil.colaborador);
    expect(s.publicarSobre(s.sobre().copiaCom(missao: 'Tentativa')), isFalse);
  });

  testWidgets('missão vazia mostra o erro no campo e não publica', (tester) async {
    final s = _sessao(Perfil.rh);
    await _abrir(tester, s);
    await tester.tap(find.text('Editar página'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(2), '');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Publicar alterações').last);
    await tester.pumpAndSettle();
    expect(find.text('A missão não pode ficar vazia.'), findsOneWidget);
    expect(s.historicoSobre().length, 3);
  });

  test('desfazer volta à versão anterior e registra no histórico', () {
    final s = _sessao(Perfil.rh);
    final original = s.sobre().missao;
    expect(s.podeDesfazerSobre, isFalse);
    expect(s.desfazerPublicacaoSobre(), isFalse);
    s.publicarSobre(s.sobre().copiaCom(missao: 'Outra missão'));
    expect(s.podeDesfazerSobre, isTrue);
    expect(s.desfazerPublicacaoSobre(), isTrue);
    expect(s.sobre().missao, original);
    expect(s.historicoSobre().first.resumo, contains('Desfez'));
    expect(s.podeDesfazerSobre, isFalse);
  });

  testWidgets('prévia mostra o rascunho sem o botão Editar página', (tester) async {
    final s = _sessao(Perfil.rh);
    await _abrir(tester, s);
    await tester.tap(find.text('Editar página'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(2), 'Missão só na prévia.');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ver prévia'));
    await tester.pumpAndSettle();
    expect(find.text('Missão só na prévia.'), findsOneWidget);
    expect(find.text('Editar página'), findsNothing);
    expect(find.text('Voltar a editar'), findsOneWidget);
    expect(s.sobre().missao, isNot('Missão só na prévia.'));
  });
}
