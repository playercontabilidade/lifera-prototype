import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/design_system/lf.dart';

/// Bola com um arco claro percorrendo a borda, como o ponteiro de um relógio,
/// enquanto o fundo respira. Fica parada quando o sistema pede menos movimento.
class BolaLira extends StatefulWidget {
  const BolaLira({super.key, required this.tamanho, this.agitada = false, this.icone});
  final double tamanho;
  final bool agitada;
  final IconData? icone;

  @override
  State<BolaLira> createState() => _BolaLiraState();
}

class _BolaLiraState extends State<BolaLira> with SingleTickerProviderStateMixin {
  static const _passoMs = 33;
  static const _voltaMs = 8000;
  static const _respiroMs = 4000;

  final _volta = ValueNotifier<double>(0);
  final _respiro = ValueNotifier<double>(0);
  Timer? _relogio;
  late final _agitacao = AnimationController(vsync: this, duration: const Duration(milliseconds: 500), value: widget.agitada ? 1 : 0);
  bool _sobre = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _relogio?.cancel();
      _relogio = null;
    } else {
      // Soma o avanço a cada passo: mudar a velocidade não faz o arco saltar.
      _relogio ??= Timer.periodic(const Duration(milliseconds: _passoMs), (_) {
        final velocidade = 1 + 5 * _agitacao.value;
        _volta.value = (_volta.value + _passoMs / _voltaMs * velocidade) % 1;
        _respiro.value = (_respiro.value + _passoMs / _respiroMs) % 1;
      });
    }
  }

  void _ajustar() => _agitacao.animateTo(widget.agitada ? 1 : (_sobre ? 0.4 : 0), curve: Curves.easeOut);

  @override
  void didUpdateWidget(BolaLira old) {
    super.didUpdateWidget(old);
    if (old.agitada != widget.agitada) _ajustar();
  }

  @override
  void dispose() {
    _relogio?.cancel();
    _volta.dispose();
    _respiro.dispose();
    _agitacao.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
        onEnter: (_) {
          _sobre = true;
          _ajustar();
        },
        onExit: (_) {
          _sobre = false;
          _ajustar();
        },
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _PintorLira(_volta, _respiro),
            child: SizedBox.square(
              dimension: widget.tamanho,
              child: widget.icone == null ? null : Icon(widget.icone, size: 24, color: LfCores.superficie),
            ),
          ),
        ),
      );
}

class _PintorLira extends CustomPainter {
  _PintorLira(this.volta, this.respiro) : super(repaint: Listenable.merge([volta, respiro]));
  final ValueListenable<double> volta;
  final ValueListenable<double> respiro;

  @override
  void paint(Canvas canvas, Size size) {
    final folego = 0.5 - 0.5 * math.cos(respiro.value * 2 * math.pi);
    final c = size.center(Offset.zero);
    final r = size.width / 2 * (0.86 + 0.03 * folego);
    final caixa = Rect.fromCircle(center: c, radius: r);

    canvas.drawShadow(Path()..addOval(caixa), LfCores.moldura, r * 0.22, false);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.4),
          radius: 1.0 + 0.25 * folego,
          colors: const [LfCores.primaria2, LfCores.primaria, LfCores.moldura2],
          stops: const [0, 0.55, 1],
        ).createShader(caixa),
    );
    // Contorno claro: separa a bola de fundos azuis, como o mural.
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.05
        ..color = LfCores.sobreCapaPontoInativo,
    );

    // Trilha e arco, começando no topo como num relógio.
    final raioArco = r * 0.84;
    final traco = math.max(1.6, r * 0.09);
    final trilho = Rect.fromCircle(center: c, radius: raioArco);
    canvas.drawCircle(
      c,
      raioArco,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = traco
        ..color = LfCores.sobreCapaFaixa,
    );

    const comprimento = math.pi * 0.6;
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(volta.value * 2 * math.pi - math.pi / 2 - comprimento);
    canvas.translate(-c.dx, -c.dy);
    canvas.drawArc(
      trilho,
      0,
      comprimento,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = traco
        ..shader = SweepGradient(
          endAngle: comprimento,
          colors: [LfCores.superficie.withValues(alpha: 0), LfCores.sobreCapaTexto],
        ).createShader(trilho),
    );
    // Ponta arredondada do arco.
    canvas.drawCircle(
      c + Offset(math.cos(comprimento), math.sin(comprimento)) * raioArco,
      traco * 0.85,
      Paint()..color = LfCores.superficie,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PintorLira old) => false;
}
