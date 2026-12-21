import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';
import 'package:lifera/dados/modelos.dart';

SessaoDemo _sessao(Perfil p) => SessaoDemo(empresa: Exemplos.construtora, perfil: p);

Future<void> _abrir(WidgetTester tester, SessaoDemo s, String rota) async {
  tester.view.physicalSize = const Size(1440, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(LiferaApp(key: ValueKey('${identityHashCode(s)}-$rota'), sessao: s, inicial: rota));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('V9 · Reconhecimento pelo Compositor', () {
    test('reconhecer: 1 a 3 colegas, avisa cada um, entra no topo do feed', () {
      final s = _sessao(Perfil.colaborador);
      final outros = s.pessoas.where((p) => p.id != s.eu.id).take(4).map((p) => p.id).toList();
      expect(s.reconhecer(alvoIds: const [], valor: 'X', texto: 'oi'), isNull);
      expect(s.reconhecer(alvoIds: outros, valor: 'X', texto: 'oi'), isNull, reason: 'no máximo 3');
      expect(s.reconhecer(alvoIds: outros.take(1).toList(), valor: 'X', texto: '  '), isNull);
      final p = s.reconhecer(alvoIds: outros.take(2).toList(), valor: 'Segurança', texto: 'Obrigado pela ajuda!')!;
      expect(s.feed.first.id, p.id);
      expect(p.tipo, TipoPost.reconhecimento);
      for (final id in outros.take(2)) {
        expect(s.avisosMuralDe(id).first.titulo, contains('reconheceu você'));
      }
    });

    testWidgets('modal: sem colega mostra erro; com colega e mensagem publica', (tester) async {
      final s = _sessao(Perfil.colaborador);
      // I1: o compositor do feed ficou no Início da Intranet.
      await _abrir(tester, s, '/intranet');
      await tester.tap(find.text('Reconhecimento'));
      await tester.pumpAndSettle();
      expect(find.text('Reconhecer colegas'), findsOneWidget);
      await tester.tap(find.text('Reconhecer'));
      await tester.pumpAndSettle();
      expect(find.text('Escolha ao menos um colega'), findsOneWidget);
      await tester.tap(find.text('Adicionar'));
      await tester.pumpAndSettle();
      await tester.enterText(find.descendant(of: find.byKey(const Key('reconhecer-texto')), matching: find.byType(TextField)), 'Valeu pela força!');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reconhecer'));
      await tester.pumpAndSettle();
      expect(s.feed.first.tipo, TipoPost.reconhecimento);
      expect(s.feed.first.texto, 'Valeu pela força!');
      expect(find.text('"Valeu pela força!"'), findsOneWidget);
    });
  });

  group('V10 · arte do parabéns automático no mural de notícias', () {
    final s0 = _sessao(Perfil.colaborador);
    final h = Exemplos.hoje;
    final hoje = s0.pessoas.where((p) => p.nascimento.month == h.month && p.nascimento.day == h.day).toList();

    testWidgets('segue a hora da configuração; desligado some do mural', (tester) async {
      if (hoje.isEmpty) return;
      final s = _sessao(Perfil.rh);
      s.alterarConfigAniversarios(s.configAniversarios.copiaCom(hora: '09:00'));
      // I1: o mural de notícias ficou no Início da Intranet.
      await _abrir(tester, s, '/intranet');
      expect(find.text('ANIVERSÁRIO · PUBLICADO ÀS 09:00 PELO RH'), findsOneWidget);
      s.alterarConfigAniversarios(s.configAniversarios.copiaCom(ligado: false));
      await _abrir(tester, s, '/intranet');
      expect(find.textContaining('PUBLICADO ÀS 09:00'), findsNothing);
    });

    testWidgets('quem foi pulado não sai no mural', (tester) async {
      if (hoje.isEmpty) return;
      final s = _sessao(Perfil.rh);
      s.pularAniversario(hoje.first.id);
      // I1: o mural de notícias ficou no Início da Intranet.
      await _abrir(tester, s, '/intranet');
      expect(find.text('Parabéns, ${hoje.first.primeiroNome}!'), findsNothing);
    });
  });
}
