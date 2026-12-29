import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/design_system/lf.dart';
import 'bola_agua.dart';

/// Camada do Chat IA sobre a área abaixo do topo da casca.
/// Só a bola recebe toques; o resto passa para a tela de baixo.
class ChatIaCamada extends StatefulWidget {
  const ChatIaCamada({super.key});

  @override
  State<ChatIaCamada> createState() => _ChatIaCamadaState();
}

class _ChatIaCamadaState extends State<ChatIaCamada> {
  static const _bola = 68.0;
  static const _margem = 20.0;

  /// Posição relativa (0 a 1) dentro da área livre, para sobreviver ao redimensionamento.
  Offset _pos = const Offset(1, 1);
  bool _arrastando = false;
  bool _teclado = false;
  final _focoBola = FocusNode();

  @override
  void dispose() {
    _focoBola.dispose();
    super.dispose();
  }

  void _mover(Offset d, Size livre) => setState(() {
        _pos = Offset(
          (_pos.dx + d.dx / math.max(1, livre.width)).clamp(0.0, 1.0),
          (_pos.dy + d.dy / math.max(1, livre.height)).clamp(0.0, 1.0),
        );
      });

  KeyEventResult _tecla(KeyEvent e, Size livre) {
    if (e is KeyUpEvent) return KeyEventResult.ignored;
    if (!_teclado) setState(() => _teclado = true);
    final d = {
      LogicalKeyboardKey.arrowLeft: const Offset(-40, 0),
      LogicalKeyboardKey.arrowRight: const Offset(40, 0),
      LogicalKeyboardKey.arrowUp: const Offset(0, -40),
      LogicalKeyboardKey.arrowDown: const Offset(0, 40),
    }[e.logicalKey];
    if (d == null) return KeyEventResult.ignored;
    _mover(d, livre);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, c) {
          final area = Rect.fromLTRB(_margem, _margem, c.maxWidth - _margem, c.maxHeight - _margem);
          final livre = Size(area.width - _bola, area.height - _bola);
          final bola = Rect.fromLTWH(area.left + _pos.dx * livre.width, area.top + _pos.dy * livre.height, _bola, _bola);

          return Stack(
            children: [
              Positioned.fromRect(
                rect: bola,
                child: Focus(
                  focusNode: _focoBola,
                  onKeyEvent: (_, e) => _tecla(e, livre),
                  // Nesta fase o foco só chega pelo Tab: mostra o anel.
                  onFocusChange: (tem) => setState(() => _teclado = tem),
                  child: Semantics(
                    button: true,
                    label: 'Abrir Chat IA. Arraste ou use as setas para mover.',
                    child: MouseRegion(
                      cursor: _arrastando ? SystemMouseCursors.grabbing : SystemMouseCursors.click,
                      child: GestureDetector(
                        key: const ValueKey('chat-ia-bola'),
                        behavior: HitTestBehavior.opaque,
                        dragStartBehavior: DragStartBehavior.down,
                        onPanStart: (_) => setState(() => _arrastando = true),
                        onPanUpdate: (d) => _mover(d.delta, livre),
                        onPanEnd: (_) => setState(() => _arrastando = false),
                        onPanCancel: () => setState(() => _arrastando = false),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: _focoBola.hasFocus && _teclado ? Border.all(color: LfCores.texto, width: 2) : null,
                          ),
                          child: BolaAgua(tamanho: _bola, agitada: _arrastando, icone: Icons.chat_bubble_outline),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      );
}
