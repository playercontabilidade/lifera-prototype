import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/modulos/chat_ia/chat_ia_camada.dart';

final _bola = find.byKey(const ValueKey('chat-ia-bola'));

Future<void> _abrir(WidgetTester t, [Perfil perfil = Perfil.admin]) async {
  t.view.physicalSize = const Size(1440, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(LiferaApp(key: ValueKey(perfil), sessao: SessaoDemo(perfil: perfil), inicial: '/inicio'));
  await t.pumpAndSettle();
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
}
