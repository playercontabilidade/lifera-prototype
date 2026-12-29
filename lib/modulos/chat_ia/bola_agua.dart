import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/design_system/lf.dart';

/// Bola com contorno que ondula e água balançando por dentro.
/// Fica parada quando o sistema pede menos movimento.
class BolaAgua extends StatefulWidget {
  const BolaAgua({super.key, required this.tamanho, this.agitada = false, this.icone});
  final double tamanho;
  final bool agitada;
  final IconData? icone;

  @override
  State<BolaAgua> createState() => _BolaAguaState();
}

class _BolaAguaState extends State<BolaAgua> with SingleTickerProviderStateMixin {
  static const _passoMs = 33;
  static const _cicloMs = 6000;

  final _ciclo = ValueNotifier<double>(0);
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
      _relogio ??= Timer.periodic(const Duration(milliseconds: _passoMs), (t) {
        _ciclo.value = (t.tick * _passoMs % _cicloMs) / _cicloMs;
      });
    }
  }

  void _ajustar() => _agitacao.animateTo(widget.agitada ? 1 : (_sobre ? 0.5 : 0), curve: Curves.easeOut);

  @override
  void didUpdateWidget(BolaAgua old) {
    super.didUpdateWidget(old);
    if (old.agitada != widget.agitada) _ajustar();
  }

  @override
  void dispose() {
    _relogio?.cancel();
    _ciclo.dispose();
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
            painter: _PintorAgua(_ciclo, _agitacao),
            child: SizedBox.square(
              dimension: widget.tamanho,
              child: widget.icone == null ? null : Icon(widget.icone, size: 24, color: LfCores.superficie),
            ),
          ),
        ),
      );
}

class _PintorAgua extends CustomPainter {
  _PintorAgua(this.ciclo, this.agitacao) : super(repaint: Listenable.merge([ciclo, agitacao]));
  final ValueListenable<double> ciclo;
  final Animation<double> agitacao;

  @override
  void paint(Canvas canvas, Size size) {
    final t = ciclo.value * 2 * math.pi;
    final a = agitacao.value;
    final r = size.width / 2 * 0.84;
    final c = size.center(Offset.zero) + Offset(0, math.sin(t * 2) * r * 0.04);

    // Contorno: soma de ondas inteiras para o ciclo fechar sem salto.
    final amp = 0.06 + 0.05 * a;
    final forma = Path();
    const n = 72;
    for (var i = 0; i <= n; i++) {
      final ang = i / n * 2 * math.pi;
      final d = math.sin(2 * ang + 2 * t) * 0.6 + math.sin(3 * ang - 3 * t) * 0.4 + math.sin(5 * ang + 4 * t) * 0.15 * (1 + a);
      final p = c + Offset(math.cos(ang), math.sin(ang)) * (r * (1 + amp * d));
      i == 0 ? forma.moveTo(p.dx, p.dy) : forma.lineTo(p.dx, p.dy);
    }
    forma.close();

    canvas.drawShadow(forma, LfCores.moldura, r * 0.22, false);
    final caixa = Rect.fromCircle(center: c, radius: r * 1.15);
    canvas.drawPath(
      forma,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.45),
          radius: 1.0,
          colors: [LfCores.primaria2, LfCores.primaria, LfCores.moldura2],
          stops: [0, 0.5, 1],
        ).createShader(caixa),
    );

    canvas.save();
    canvas.clipPath(forma);

    // Água balançando: duas camadas inclinadas em sentidos opostos.
    void agua(double nivel, double fase, double inclinacao, Color cor, {bool crista = false}) {
      final inclina = math.sin(2 * t + fase) * inclinacao * (1 + a);
      final altura = r * (0.07 + 0.08 * a);
      double y(double x) => c.dy + r * nivel + x * r * inclina + math.sin(x * 3.2 + 4 * t + fase) * altura;
      final linha = Path();
      for (var i = 0; i <= 30; i++) {
        final x = -1.2 + 2.4 * i / 30;
        final px = c.dx + x * r;
        i == 0 ? linha.moveTo(px, y(x)) : linha.lineTo(px, y(x));
      }
      final cheio = Path.from(linha)
        ..lineTo(c.dx + 1.2 * r, c.dy + 1.3 * r)
        ..lineTo(c.dx - 1.2 * r, c.dy + 1.3 * r)
        ..close();
      canvas.drawPath(cheio, Paint()..color = cor);
      if (crista) {
        canvas.drawPath(
          linha,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = r * 0.05
            ..color = LfCores.sobreCapaPontoInativo,
        );
      }
    }

    agua(-0.42, 0, 0.28, LfCores.sobreCapaFaixa);
    agua(0.42, 1.8, 0.32, LfCores.barreiraLeve, crista: true);

    // Bolhas subindo.
    for (var i = 0; i < 4; i++) {
      final f = (ciclo.value * 2 + i * 0.27) % 1;
      final x = c.dx + r * ([-0.55, 0.5, -0.2, 0.25][i] + math.sin(f * 6 + i) * 0.06);
      final y = c.dy + r * (0.95 - f * 1.1);
      canvas.drawCircle(
        Offset(x, y),
        r * (0.05 + 0.02 * (i % 2)),
        Paint()..color = LfCores.superficie.withValues(alpha: 0.55 * math.sin(f * math.pi)),
      );
    }

    // Reflexo de baixo e brilho de cima.
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r * 0.8),
      0.35,
      1.1,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = r * 0.08
        ..color = LfCores.sobreCapaEtiqueta,
    );
    canvas.restore();
    // Contorno claro: separa a bola de fundos azuis, como o mural.
    canvas.drawPath(
      forma,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.06
        ..color = LfCores.sobreCapaPontoInativo,
    );

    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r * 0.74),
      math.pi * 1.08 + math.sin(2 * t) * 0.08,
      0.75,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = r * 0.13
        ..color = LfCores.sobreCapaPontoInativo,
    );
    canvas.drawCircle(
      c + Offset(math.cos(math.pi * 1.42), math.sin(math.pi * 1.42)) * r * 0.74,
      r * 0.06,
      Paint()..color = LfCores.sobreCapaPontoInativo,
    );
  }

  @override
  bool shouldRepaint(_PintorAgua old) => false;
}
