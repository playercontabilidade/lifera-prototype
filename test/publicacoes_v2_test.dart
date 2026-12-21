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
import 'package:lifera/modulos/intranet/publicacoes/publicacoes_tela.dart';

SessaoDemo _sessao(Perfil p) => SessaoDemo(empresa: Exemplos.construtora, perfil: p);

Future<void> _abrir(WidgetTester tester, SessaoDemo s, String rota, {Size tamanho = const Size(1440, 2400)}) async {
  tester.view.physicalSize = tamanho;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  // I1: desmonta o modal anterior; a chave fixa 'intranet-modal' reaproveitaria a rota interna.
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(LiferaApp(key: ValueKey('${identityHashCode(s)}-$rota-${tamanho.width}'), sessao: s, inicial: rota));
  await tester.pumpAndSettle();
}

Finder _aba(String r) => find.descendant(of: find.byType(LfAbas<String>), matching: find.text(r));

PublicacaoProgramada _rascunho(String titulo) => PublicacaoProgramada(
      id: '',
      tipo: TipoPublicacao.aviso,
      titulo: titulo,
      texto: 'Texto de teste',
      autorId: '',
      status: StatusPublicacao.rascunho,
    );

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('(a) programar para amanhã cai no grupo Amanhã', () {
    final s = _sessao(Perfil.rh);
    final h = Exemplos.hoje;
    final amanha = DateTime(h.year, h.month, h.day + 1, 9);
    final p = s.programar(_rascunho('Teste de amanhã').copiaCom(quando: amanha));
    expect(p, isNotNull);
    expect(p!.status, StatusPublicacao.programada);
    expect(grupoDaPublicacao(s.publicacaoProgramada(p.id)!), 'Amanhã');
  });

  testWidgets('(a) na tela: a publicação programada aparece em Programadas › Amanhã', (tester) async {
    final s = _sessao(Perfil.rh);
    final h = Exemplos.hoje;
    s.programar(_rascunho('Reunião geral de amanhã').copiaCom(quando: DateTime(h.year, h.month, h.day + 1, 9)));
    await _abrir(tester, s, '/publicacoes');
    final grupo = find.byKey(const ValueKey('grupo-Amanhã'));
    expect(find.descendant(of: grupo, matching: find.text('Reunião geral de amanhã')), findsOneWidget);
  });

  testWidgets('(b) Publicar agora move para Publicadas e entra no mural de notícias', (tester) async {
    final s = _sessao(Perfil.rh);
    final alvo = s.publicacoesProgramadas.firstWhere((p) => p.status == StatusPublicacao.programada && p.noMural);
    expect(s.publicacoesNoMuralNoticias.any((p) => p.id == alvo.id), isFalse);
    await _abrir(tester, s, '/publicacoes');
    final linha = find.byKey(ValueKey('pub-${alvo.id}'));
    await tester.tap(find.descendant(of: linha, matching: find.byTooltip('Publicar agora')));
    await tester.pumpAndSettle();
    expect(s.publicacaoProgramada(alvo.id)!.status, StatusPublicacao.publicada);
    expect(s.publicacoesNoMuralNoticias.any((p) => p.id == alvo.id), isTrue);

    await tester.tap(_aba('Publicadas'));
    await tester.pumpAndSettle();
    expect(find.text(alvo.titulo), findsOneWidget);

    // O mural mostra uma notícia por vez: o total "1 de N" sobe 1 em relação a uma sessão sem a publicação.
    String total() => tester.widget<Text>(find.byKey(const Key('mural-contador'))).data!.split(' de ').last.split(' ').first;
    // I1: o mural de notícias ficou no Início da Intranet.
    await _abrir(tester, _sessao(Perfil.rh), '/intranet');
    final antes = int.parse(total());
    await _abrir(tester, s, '/intranet');
    expect(int.parse(total()), antes + 1, reason: 'mural de notícias do Início');
  });

  testWidgets('(c) gestor só publica para a equipe; colaborador não vê Publicações', (tester) async {
    expect(redirecionar('/publicacoes', _sessao(Perfil.colaborador)), '/inicio');
    expect(redirecionar('/publicacoes', _sessao(Perfil.gestor)), '/intranet/publicacoes');
    final s = _sessao(Perfil.gestor);
    await _abrir(tester, s, '/publicacoes/nova');
    expect(find.text('Minha equipe · ${s.eu.departamento}'), findsOneWidget);
    expect(find.text('Toda a empresa'), findsNothing);
    expect(find.text('Mostrar no mural de notícias do Início'), findsNothing);
  });

  testWidgets('(d) pular um aniversariante muda o selo na aba e em Aniversariantes', (tester) async {
    final s = _sessao(Perfil.rh);
    final h = Exemplos.hoje;
    final futuros = s.proximosAniversarios.where((p) => p.nascimento.day > h.day).toList();
    if (futuros.isEmpty) return; // fim do mês sem aniversário à frente
    final p = futuros.first;
    await _abrir(tester, s, '/publicacoes');
    await tester.ensureVisible(_aba('Aniversários automáticos'));
    await tester.tap(_aba('Aniversários automáticos'));
    await tester.pumpAndSettle();
    final linha = find.byKey(ValueKey('aniv-${p.id}'));
    expect(find.descendant(of: linha, matching: find.textContaining('Programado')), findsOneWidget);
    await tester.tap(find.descendant(of: linha, matching: find.text('Pular')));
    await tester.pumpAndSettle();
    expect(find.descendant(of: linha, matching: find.text('Não publicar')), findsOneWidget);
    expect(s.pulouAniversario(p.id), isTrue);

    await _abrir(tester, s, '/aniversariantes');
    expect(find.text('Não publicar'), findsWidgets);
  });

  testWidgets('(e) data no passado mostra erro e não programa', (tester) async {
    final s = _sessao(Perfil.rh);
    final antes = s.publicacoesProgramadas.length;
    await _abrir(tester, s, '/publicacoes/nova');
    final campos = find.byType(TextField);
    await tester.enterText(campos.at(0), 'Aviso de teste');
    await tester.enterText(campos.at(1), 'Texto do aviso');
    final data = find.descendant(of: find.byType(LfCampoData), matching: find.byType(EditableText));
    await tester.enterText(data, '01/01/2020');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Programar').last);
    await tester.tap(find.text('Programar').last);
    await tester.pumpAndSettle();
    expect(find.text('Escolha uma data no futuro'), findsOneWidget);
    expect(s.publicacoesProgramadas.length, antes);
  });

  test('cancelar programação volta para rascunho; duplicar cria rascunho', () {
    final s = _sessao(Perfil.rh);
    final alvo = s.publicacoesProgramadas.firstWhere((p) => p.status == StatusPublicacao.programada);
    s.cancelarProgramacao(alvo.id);
    expect(s.publicacaoProgramada(alvo.id)!.status, StatusPublicacao.rascunho);
    final copia = s.duplicar(alvo.id);
    expect(copia!.status, StatusPublicacao.rascunho);
    expect(copia.titulo, endsWith('(cópia)'));
  });

  group('Aniversariantes · mensagem (item 9)', () {
    final hoje = _sessao(Perfil.colaborador)
        .pessoas
        .where((p) => p.nascimento.month == Exemplos.hoje.month && p.nascimento.day == Exemplos.hoje.day)
        .toList();

    testWidgets('frase pronta preenche o campo; enviar mostra a mensagem', (tester) async {
      if (hoje.isEmpty) return;
      final s = _sessao(Perfil.colaborador);
      final p = hoje.first;
      await _abrir(tester, s, '/aniversariantes');
      expect(find.text('Deseje algo a ${p.primeiroNome}'), findsOneWidget);
      expect(find.text('Dar parabéns'), findsOneWidget);
      await tester.tap(find.text('Parabéns, ${p.primeiroNome}!'));
      await tester.pumpAndSettle();
      final esperado = 'Parabéns, ${p.primeiroNome}! Muita saúde, alegria e um dia especial.';
      expect(find.text(esperado), findsOneWidget, reason: 'o campo foi preenchido');
      expect(find.text('Enviar parabéns'), findsOneWidget);
      await tester.tap(find.text('Enviar parabéns'));
      await tester.pumpAndSettle();
      expect(find.text('Parabéns enviado'), findsOneWidget);
      expect(find.text('“$esperado”'), findsOneWidget);
      expect(find.text('Você e mais 5 pessoas deram parabéns'), findsOneWidget);
    });

    testWidgets('enviar com o campo vazio manda o parabéns sem texto', (tester) async {
      if (hoje.isEmpty) return;
      final s = _sessao(Perfil.colaborador);
      await _abrir(tester, s, '/aniversariantes');
      await tester.tap(find.text('Dar parabéns'));
      await tester.pumpAndSettle();
      expect(find.text('Parabéns enviado'), findsOneWidget);
      expect(s.mensagemParabens(hoje.first.id), isNull);
    });
  });

  for (final rota in ['/publicacoes', '/publicacoes/nova']) {
    for (final tam in const [Size(375, 2400), Size(1440, 2400)]) {
      testWidgets('sem overflow em $rota ${tam.width.toInt()}', (tester) async {
        final erros = <FlutterErrorDetails>[];
        final antigo = FlutterError.onError;
        FlutterError.onError = erros.add;
        await _abrir(tester, _sessao(Perfil.rh), rota, tamanho: tam);
        FlutterError.onError = antigo;
        // O topo da casca em 375 é a pendência C10 (fora da V2).
        final daFase = [
          for (final e in erros)
            if (!e.toString(minLevel: DiagnosticLevel.info).contains('lf_casca.dart')) e.toString(minLevel: DiagnosticLevel.info)
        ];
        expect(daFase, isEmpty);
      });
    }
  }
}
