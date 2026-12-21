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
import 'package:lifera/modulos/intranet/inicio/cartoes_inicio.dart';

SessaoDemo _sessao(Perfil p) => SessaoDemo(empresa: Exemplos.construtora, perfil: p);

Future<void> _abrir(WidgetTester tester, SessaoDemo s, String rota, {Size tamanho = const Size(1440, 2400)}) async {
  tester.view.physicalSize = tamanho;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(LiferaApp(key: ValueKey('${identityHashCode(s)}-$rota-${tamanho.width}'), sessao: s, inicial: rota));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('(a) colaborador posta e vê o post no topo do feed', (tester) async {
    final s = _sessao(Perfil.colaborador);
    // I1: o compositor do feed ficou no Início da Intranet.
    await _abrir(tester, s, '/intranet');
    await tester.enterText(find.byKey(const Key('compositor-texto')), 'Bom dia, pessoal da obra!');
    await tester.tap(find.widgetWithText(LfBotao, 'Publicar'));
    await tester.pumpAndSettle();
    expect(s.feed.first.texto, 'Bom dia, pessoal da obra!');
    expect(s.feed.first.autorId, s.eu.id);
    final primeiro = find.byType(PostInicio).first;
    expect(find.descendant(of: primeiro, matching: find.text('Bom dia, pessoal da obra!')), findsOneWidget);
  });

  test('(a) post só para a equipe: outro departamento não vê', () {
    final s = _sessao(Perfil.colaborador);
    final p = s.postar(texto: 'Só para a equipe', soMinhaEquipe: true);
    expect(p.publico.valor, s.eu.departamento);
    final outro = s.pessoas.firstWhere((x) => x.departamento != s.eu.departamento);
    expect(p.publico.inclui(outro), isFalse);
  });

  testWidgets('(b) comenta e o autor recebe a notificação', (tester) async {
    final s = _sessao(Perfil.colaborador);
    final alvo = s.feed.firstWhere((p) => p.autorId != s.eu.id && p.tipo != TipoPost.enquete);
    final antes = s.comentariosDe(alvo.id).length;
    await _abrir(tester, s, '/inicio/post/${alvo.id}');
    await tester.enterText(find.descendant(of: find.byKey(const Key('comentario-novo')), matching: find.byType(TextField)), 'Que legal!');
    await tester.tap(find.widgetWithText(LfBotao, 'Enviar'));
    await tester.pumpAndSettle();
    expect(s.comentariosDe(alvo.id).length, antes + 1);
    expect(find.text('Que legal!'), findsOneWidget);
    expect(s.avisosMuralDe(alvo.autorId).first.titulo, contains('comentou'));

    // Responder e apagar o próprio comentário.
    final meu = s.comentariosDe(alvo.id).last;
    s.comentar(alvo.id, 'Resposta', respostaDe: s.comentariosDe(alvo.id).first.id);
    s.apagarComentario(meu.id);
    expect(s.comentariosDe(alvo.id).any((c) => c.id == meu.id), isFalse);
    expect(s.comentariosDe(alvo.id).any((c) => c.texto == 'Resposta'), isTrue);
  });

  test('(b) reação avisa o autor', () {
    final s = _sessao(Perfil.colaborador);
    final alvo = s.feed.firstWhere((p) => p.autorId != s.eu.id);
    s.alternarReacao(alvo.id, Reacao.curtir);
    expect(s.avisosMuralDe(alvo.autorId).first.titulo, contains('curtiu'));
  });

  testWidgets('(c) editar o próprio post mostra "editado"', (tester) async {
    final s = _sessao(Perfil.colaborador);
    final p = s.postar(texto: 'Texto antigo');
    await _abrir(tester, s, '/inicio/post/${p.id}/editar');
    await tester.enterText(find.byType(TextField).first, 'Texto novo');
    await tester.tap(find.text('Salvar alterações'));
    await tester.pumpAndSettle();
    expect(s.post(p.id)!.texto, 'Texto novo');
    expect(s.post(p.id)!.editado, isTrue);
    expect(find.textContaining('editado'), findsWidgets);
  });

  test('(c) só o autor edita e apaga', () {
    final s = _sessao(Perfil.colaborador);
    final alheio = s.feed.firstWhere((p) => p.autorId != s.eu.id);
    s.editarPost(alheio.id, texto: 'invasão');
    s.apagarPost(alheio.id);
    expect(s.post(alheio.id)!.texto, isNot('invasão'));
    expect(s.feed.any((p) => p.id == alheio.id), isTrue);
    final meu = s.postar(texto: 'meu');
    s.apagarPost(meu.id);
    expect(s.feed.any((p) => p.id == meu.id), isFalse);
  });

  testWidgets('(d) RH remove com motivo e o autor é avisado', (tester) async {
    final s = _sessao(Perfil.rh);
    final d = s.denuncias.firstWhere((x) => x.estado == EstadoDenuncia.aberta);
    final autor = s.post(d.postId)!.autorId;
    await _abrir(tester, s, '/inicio/denuncias');
    await tester.tap(find.text('Remover com motivo'));
    await tester.pumpAndSettle();
    // Sem motivo não remove.
    await tester.tap(find.widgetWithText(LfBotao, 'Tirar do ar'));
    await tester.pumpAndSettle();
    expect(find.text('Escreva o motivo'), findsOneWidget);
    await tester.enterText(find.descendant(of: find.byKey(const Key('motivo-remocao')), matching: find.byType(TextField)), 'Assunto pessoal não cabe no mural');
    await tester.tap(find.widgetWithText(LfBotao, 'Tirar do ar'));
    await tester.pumpAndSettle();
    expect(s.motivoRemocao(d.postId), 'Assunto pessoal não cabe no mural');
    expect(s.feed.any((p) => p.id == d.postId), isFalse);
    expect(s.avisosMuralDe(autor).first.titulo, contains('Assunto pessoal não cabe no mural'));
    expect(find.text('Nenhuma denúncia aberta'), findsOneWidget);
  });

  test('(d) denunciar entra na fila e manter resolve', () {
    final s = _sessao(Perfil.rh);
    final alvo = s.feed.first;
    s.denunciar(alvo.id, 'Informação falsa');
    final d = s.denuncias.first;
    expect(d.estado, EstadoDenuncia.aberta);
    s.manterDenuncia(d.id);
    expect(s.denuncias.first.estado, EstadoDenuncia.mantida);
    expect(s.feed.any((p) => p.id == alvo.id), isTrue);
  });

  testWidgets('(e) comunicado arquivado sai de Comunicação e entra em Arquivados', (tester) async {
    final s = _sessao(Perfil.rh);
    final c = s.todosComunicados.first;
    await _abrir(tester, s, '/comunicacao/gerir');
    final linha = find.byKey(ValueKey('gerir-${c.id}'));
    await tester.tap(find.descendant(of: linha, matching: find.byTooltip('Arquivar')));
    await tester.pumpAndSettle();
    expect(s.comunicados.any((x) => x.id == c.id), isFalse);
    expect(s.comunicadosArquivados.any((x) => x.id == c.id), isTrue);
    await tester.tap(find.byKey(const ValueKey('gerir-aba-arquivados')));
    await tester.pumpAndSettle();
    expect(find.text(c.titulo), findsOneWidget);
  });

  test('(e) editar publicado mantém quem confirmou; excluir some; fixar alterna', () {
    final s = _sessao(Perfil.rh);
    final c = s.todosComunicados.firstWhere((x) => x.exigeConfirmacao);
    final antes = s.confirmaram(c);
    s.editarComunicado(c.id, titulo: 'Título novo', conteudo: 'Texto novo');
    final depois = s.comunicado(c.id)!;
    expect(depois.editado, isTrue);
    expect(depois.titulo, 'Título novo');
    expect(s.confirmaram(depois), antes);
    s.alternarFixado(c.id);
    expect(s.comunicado(c.id)!.fixado, !c.fixado);
    s.excluirComunicado(c.id);
    expect(s.comunicado(c.id), isNull);
  });

  test('(e) rascunho de comunicado vai para Rascunhos e publica depois', () {
    final s = _sessao(Perfil.rh);
    s.salvarRascunhoComunicado(Comunicado(
      id: 'r1',
      titulo: 'Rascunho de teste',
      resumo: 'r',
      conteudo: 'r',
      categoria: CategoriaComunicado.aviso,
      autorId: s.eu.id,
      publicadoEm: DateTime.now(),
    ));
    // Ajustado na comparação com o mockup (2026-12-10): a aba Rascunhos já começa com um rascunho de exemplo.
    expect(s.rascunhosComunicado.first.id, 'r1');
    expect(s.rascunhosComunicado.map((c) => c.id), contains('c-rascunho'));
    expect(s.comunicados.any((c) => c.id == 'r1'), isFalse);
    s.publicarRascunhoComunicado('r1');
    expect(s.rascunhosComunicado.map((c) => c.id), isNot(contains('r1')));
    expect(s.comunicados.any((c) => c.id == 'r1'), isTrue);
  });

  testWidgets('(f) colaborador não vê Denúncias', (tester) async {
    final s = _sessao(Perfil.colaborador);
    expect(redirecionar('/inicio/denuncias', s), '/inicio');
    expect(redirecionar('/comunicacao/gerir', s), '/intranet/comunicacao');
    expect(redirecionar('/inicio/denuncias', _sessao(Perfil.rh)), isNull);
    expect(s.denuncias, isEmpty);
    final alvo = s.feed.firstWhere((p) => p.autorId != s.eu.id && p.tipo != TipoPost.enquete);
    await _abrir(tester, s, '/inicio/post/${alvo.id}');
    expect(find.text('Moderação'), findsNothing);
    expect(find.text('Ver denúncias'), findsNothing);
    expect(find.byTooltip('Tirar do ar'), findsNothing);
  });

  for (final rota in ['/inicio/post/p3', '/inicio/denuncias', '/comunicacao/gerir', '/comunicacao/c1/editar']) {
    for (final tam in const [Size(375, 2400), Size(1440, 2400)]) {
      testWidgets('sem overflow em $rota ${tam.width.toInt()}', (tester) async {
        final erros = <FlutterErrorDetails>[];
        final antigo = FlutterError.onError;
        FlutterError.onError = erros.add;
        await _abrir(tester, _sessao(Perfil.rh), rota, tamanho: tam);
        FlutterError.onError = antigo;
        final daFase = [
          for (final e in erros)
            if (!e.toString(minLevel: DiagnosticLevel.info).contains('lf_casca.dart')) e.toString(minLevel: DiagnosticLevel.info),
        ];
        expect(daFase, isEmpty);
      });
    }
  }
}
