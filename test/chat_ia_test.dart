import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/modulos/chat_ia/chat_ia_camada.dart';
import 'package:lifera/modulos/chat_ia/chat_ia_dados.dart';
import 'package:lifera/modulos/espelho/espelho_tela.dart';

final _bola = find.byKey(const ValueKey('chat-ia-bola'));
final _painel = find.byKey(const ValueKey('chat-ia-painel'));
final _campo = find.byKey(const ValueKey('chat-ia-campo'));
final _texto = find.descendant(of: _campo, matching: find.byType(TextField));

Finder _noPainel(String texto) => find.descendant(of: _painel, matching: find.text(texto));

Future<SessaoDemo> _abrir(WidgetTester t, [Perfil perfil = Perfil.admin, Size tela = const Size(1440, 900)]) async {
  t.view.physicalSize = tela;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final s = SessaoDemo(perfil: perfil);
  await t.pump();
  await t.pumpWidget(LiferaApp(key: UniqueKey(), sessao: s, inicial: '/inicio'));
  await t.pumpAndSettle();
  return s;
}

Future<void> _abrirPainel(WidgetTester t) async {
  await t.tap(_bola);
  await t.pumpAndSettle();
}

Future<void> _esperarResposta(WidgetTester t) async {
  await t.pump(const Duration(milliseconds: 1100));
  await t.pumpAndSettle();
}

Future<void> _enviar(WidgetTester t, String texto) async {
  await t.enterText(_texto, texto);
  await t.testTextInput.receiveAction(TextInputAction.send);
  await t.pump();
}

Future<void> _carregarFontes() async {
  Future<void> fonte(String familia, String arquivo) async {
    final bytes = File('test/fonts/$arquivo').readAsBytesSync();
    final loader = FontLoader(familia)..addFont(Future.value(ByteData.sublistView(Uint8List.fromList(bytes))));
    await loader.load();
  }

  await fonte('DMSans_regular', 'DMSans-Regular.ttf');
  await fonte('DMSans_600', 'DMSans-SemiBold.ttf');
  await fonte('DMSans_700', 'DMSans-Bold.ttf');
}

void main() {
  testWidgets('8. /inicio mostra a bola para os quatro perfis', (t) async {
    for (final p in Perfil.values) {
      await _abrir(t, p);
      expect(_bola, findsOneWidget, reason: p.name);
    }
  });

  testWidgets('9. Arrastar move a bola e para a 20 px da borda', (t) async {
    await _abrir(t);
    final inicio = t.getTopLeft(_bola);

    await t.drag(_bola, const Offset(-300, -200));
    await t.pumpAndSettle();
    expect(t.getTopLeft(_bola), offsetMoreOrLessEquals(inicio + const Offset(-300, -200)));
    expect(_painel, findsNothing);

    await t.drag(_bola, const Offset(-3000, -3000));
    await t.pumpAndSettle();
    final camada = t.getRect(find.byType(ChatIaCamada));
    expect(t.getTopLeft(_bola), offsetMoreOrLessEquals(camada.topLeft + const Offset(20, 20)));
  });

  testWidgets('10. Seta para a esquerda move 40 px', (t) async {
    await _abrir(t);
    final inicio = t.getTopLeft(_bola);

    Focus.of(t.element(_bola)).requestFocus();
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await t.pumpAndSettle();
    expect(t.getTopLeft(_bola), offsetMoreOrLessEquals(inicio + const Offset(-40, 0)));
  });

  testWidgets('11. Toque abre, Esc fecha e só a gestão vê o bloco dela', (t) async {
    await _abrir(t, Perfil.gestor);
    await _abrirPainel(t);
    expect(_painel, findsOneWidget);
    expect(_noPainel('Só para a gestão'), findsOneWidget);
    expect(t.widget<TextField>(_texto).focusNode!.hasFocus, isTrue);

    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(_painel, findsNothing);
    expect(Focus.of(t.element(_bola)).hasFocus, isTrue);

    await _abrir(t, Perfil.colaborador);
    await _abrirPainel(t);
    expect(_painel, findsOneWidget);
    expect(_noPainel('Só para a gestão'), findsNothing);
  });

  testWidgets('12. Sugestão mostra a busca e depois a resposta com fonte', (t) async {
    await _abrir(t);
    await _abrirPainel(t);
    await t.tap(_noPainel('Resuma os indicadores da empresa'));
    await t.pump();
    expect(_noPainel('Buscando a resposta…'), findsOneWidget);

    await _esperarResposta(t);
    expect(_noPainel('Buscando a resposta…'), findsNothing);
    expect(_noPainel('Fonte: Início · indicadores'), findsOneWidget);
  });

  testWidgets('13. Trocar de perfil durante a busca descarta a resposta antiga', (t) async {
    final s = await _abrir(t);
    final antiga = perguntasChat(s).first.resposta.texto;
    await _abrirPainel(t);
    await t.tap(_noPainel('Resuma os indicadores da empresa'));
    await t.pump(const Duration(milliseconds: 300));

    s.trocarPerfil(Perfil.colaborador);
    await t.pump();
    await _esperarResposta(t);
    expect(_noPainel(antiga), findsNothing);
    expect(_noPainel('Fonte: Início · indicadores'), findsNothing);
    expect(_noPainel('Só os seus dados'), findsOneWidget);
  });

  testWidgets('14. Conversa sobrevive à navegação e ao redimensionamento', (t) async {
    await _abrir(t);
    await _abrirPainel(t);
    await t.tap(_noPainel('Resuma os indicadores da empresa'));
    await _esperarResposta(t);

    // O Espelho estoura com a fonte de teste (ver espelho_tela_test.dart); estouros do chat continuam falhando.
    final antigo = FlutterError.onError;
    FlutterError.onError = (d) {
      final m = d.toString();
      if (m.contains('overflowed') && !m.contains('modulos/chat_ia/')) return;
      antigo?.call(d);
    };
    addTearDown(() => FlutterError.onError = antigo);

    await t.tap(find.text('Espelho de ponto').first);
    await t.pumpAndSettle();
    expect(find.byType(EspelhoTela), findsOneWidget);
    expect(_noPainel('Fonte: Início · indicadores'), findsOneWidget);

    t.view.physicalSize = const Size(375, 900);
    await t.pumpAndSettle();
    expect(_noPainel('Fonte: Início · indicadores'), findsOneWidget);
  });

  testWidgets('15. Campo e Enviar alinhados no topo e na base', (t) async {
    await _abrir(t);
    await _abrirPainel(t);
    final campo = t.getRect(_campo);
    final enviar = t.getRect(find.descendant(of: _painel, matching: find.byType(IconButton)));
    expect(enviar.top, closeTo(campo.top, 2));
    expect(enviar.bottom, closeTo(campo.bottom, 2));
  });

  testWidgets('16. Sem overflow em 375 e 1440 com todas as respostas', (t) async {
    await _carregarFontes();

    final erros = <String>[];
    final antigo = FlutterError.onError;
    FlutterError.onError = (d) => erros.add(d.exceptionAsString());
    addTearDown(() => FlutterError.onError = antigo);

    for (final largura in [375.0, 1440.0]) {
      for (final perfil in [Perfil.admin, Perfil.colaborador]) {
        erros.clear();
        final s = await _abrir(t, perfil, Size(largura, 900));
        await _abrirPainel(t);
        final textos = [
          for (final p in perguntasChat(s)) p.texto,
          'resumo do time',
          'previsão do tempo',
        ];
        for (final texto in textos) {
          await _enviar(t, texto);
          await _esperarResposta(t);
          expect(_noPainel(responderChat(s, texto).texto), findsWidgets);
        }
        expect(erros, isEmpty, reason: 'overflow em $largura, ${perfil.name}: $erros');
      }
    }
  });

  testWidgets('17. Lira se apresenta ao lado da bola até o chat abrir', (t) async {
    await _carregarFontes();
    final fala = find.text('Oi! Eu sou a Lira, sua parceira de RH aqui no Lifera. Como posso facilitar seu dia hoje?');
    for (final tela in [const Size(1440, 900), const Size(375, 900)]) {
      await _abrir(t, Perfil.colaborador, tela);
      expect(fala, findsOneWidget);
      final balao = t.getRect(find.byKey(const ValueKey('chat-ia-apresentacao')));
      expect(balao.right, lessThanOrEqualTo(t.getRect(_bola).left));
      expect(balao.left, greaterThanOrEqualTo(20));

      await t.tap(fala);
      await t.pumpAndSettle();
      expect(_noPainel('Lira'), findsOneWidget);
      expect(fala, findsNothing);

      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(_painel, findsNothing);
      expect(fala, findsNothing);
    }
  });

  testWidgets('18. Apresentação só no Início e fecha pelo X', (t) async {
    await _carregarFontes();
    final balao = find.byKey(const ValueKey('chat-ia-apresentacao'));
    await _abrir(t);

    await t.tap(find.text('Espelho de ponto').first);
    await t.pumpAndSettle();
    expect(find.byType(EspelhoTela), findsOneWidget);
    expect(balao, findsNothing);

    await t.tap(find.text('Início').first);
    await t.pumpAndSettle();
    expect(balao, findsOneWidget);

    await t.tap(find.byTooltip('Fechar apresentação da Lira'));
    await t.pumpAndSettle();
    expect(balao, findsNothing);
    expect(_painel, findsNothing);
  });
}
