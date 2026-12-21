import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/design_system/lf_tokens.dart';
import 'dica_g.dart';
import 'graficos_comum.dart';

export 'graficos_comum.dart';

/// Linha com área, ponteiro no hover e valor no fim.
class LinhaG extends StatefulWidget {
  const LinhaG({
    super.key,
    required this.rotulosX,
    required this.valores,
    required this.formato,
    this.cor = LfCores.primaria,
    this.nome = 'Valor',
    this.altura = 130,
    this.minY,
    this.maxY,
  });
  final List<String> rotulosX;
  final List<double> valores;
  final String Function(double) formato;
  final Color cor;
  final String nome;
  final double altura;
  final double? minY;
  final double? maxY;

  @override
  State<LinhaG> createState() => _LinhaGState();
}

class _LinhaGState extends State<LinhaG> {
  int? _h;
  double _larg = 300;

  String get _resumo {
    if (widget.valores.isEmpty) return 'Gráfico de linha ${widget.nome} sem dados.';
    final ultimo = widget.formato(widget.valores.last);
    final maior = widget.formato(widget.valores.reduce(math.max));
    return 'Gráfico de linha ${widget.nome}: último $ultimo, maior $maior.';
  }

  @override
  Widget build(BuildContext context) {
    const esq = 34.0;
    const dir = 40.0;
    final n = widget.valores.length;
    final passo = n < 2 ? 1.0 : (_larg - esq - dir) / (n - 1);
    Widget? dica;
    if (_h != null && n > 0) {
      final i = _h!;
      dica = Positioned(
        left: (esq + passo * i - 70).clamp(0, math.max(0, _larg - 150)).toDouble(),
        top: 0,
        child: IgnorePointer(
          child: DicaG(
            titulo: i < widget.rotulosX.length ? widget.rotulosX[i] : widget.nome,
            linhas: [
              (widget.cor, widget.nome, widget.formato(widget.valores[i])),
            ],
          ),
        ),
      );
    }
    return Semantics(
      label: _resumo,
      child: MouseRegion(
        onHover: (e) {
          if (n == 0) return;
          final larg = (context.size?.width ?? _larg);
          final ps = n < 2 ? 1.0 : (larg - esq - dir) / (n - 1);
          final i = n < 2 ? 0 : ((e.localPosition.dx - esq) / ps).round();
          final novo = (i >= 0 && i < n) ? i : null;
          if (novo != _h || larg != _larg) {
            setState(() {
              _h = novo;
              _larg = larg;
            });
          }
        },
        onExit: (_) => setState(() => _h = null),
        child: SizedBox(
          height: widget.altura,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(painter: _LinhaPainter(widget, _h, esq, dir)),
              ),
              ?dica,
            ],
          ),
        ),
      ),
    );
  }
}

class _LinhaPainter extends CustomPainter {
  _LinhaPainter(this.w, this.hover, this.esq, this.dir);
  final LinhaG w;
  final int? hover;
  final double esq;
  final double dir;

  @override
  void paint(Canvas c, Size size) {
    final v = w.valores;
    final n = v.length;
    const baixo = 18.0;
    final area = Rect.fromLTRB(esq, 6, size.width - dir, size.height - baixo);
    if (n == 0 || area.width <= 0) return;
    final mn = w.minY ??
        v.reduce(math.min) - (v.reduce(math.max) - v.reduce(math.min)) * 0.25 - 0.001;
    final mx = w.maxY ??
        v.reduce(math.max) + (v.reduce(math.max) - v.reduce(math.min)) * 0.25 + 0.001;
    final faixa = (mx - mn) == 0 ? 1.0 : (mx - mn);
    double y(double x) => area.bottom - area.height * (x - mn) / faixa;
    double x(int i) => n == 1 ? area.left + area.width / 2 : area.left + area.width * i / (n - 1);
    final grade = Paint()
      ..color = LfCores.regra
      ..strokeWidth = 1;
    for (final t in [0.0, 0.5, 1.0]) {
      final yy = area.bottom - area.height * t;
      c.drawLine(Offset(area.left, yy), Offset(area.right, yy), grade);
      pintarTexto(
        c,
        w.formato(mn + faixa * t),
        Offset(esq - 6, yy - 6),
        alinhar: TextAlign.right,
        larg: esq - 6,
      );
    }
    final caminho = Path()..moveTo(x(0), y(v[0]));
    for (var i = 1; i < n; i++) {
      caminho.lineTo(x(i), y(v[i]));
    }
    final areaP = Path.from(caminho)
      ..lineTo(x(n - 1), area.bottom)
      ..lineTo(x(0), area.bottom)
      ..close();
    c.drawPath(areaP, Paint()..color = w.cor.withValues(alpha: 0.08));
    c.drawPath(
      caminho,
      Paint()
        ..color = w.cor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round,
    );
    for (var i = 0; i < n && i < w.rotulosX.length; i++) {
      pintarTexto(
        c,
        w.rotulosX[i],
        Offset(x(i), area.bottom + 4),
        alinhar: TextAlign.center,
        larg: 48,
      );
    }
    if (hover != null && hover! < n) {
      final i = hover!;
      c.drawLine(
        Offset(x(i), area.top),
        Offset(x(i), area.bottom),
        Paint()
          ..color = LfCores.borda
          ..strokeWidth = 1,
      );
      c.drawCircle(Offset(x(i), y(v[i])), 6, Paint()..color = LfCores.superficie);
      c.drawCircle(Offset(x(i), y(v[i])), 4, Paint()..color = w.cor);
    }
    final u = Offset(x(n - 1), y(v[n - 1]));
    c.drawCircle(u, 5, Paint()..color = LfCores.superficie);
    c.drawCircle(u, 4, Paint()..color = w.cor);
    pintarTexto(
      c,
      w.formato(v[n - 1]),
      Offset(u.dx + 8, u.dy - 7),
      estilo: LfTexto.rotulo.copyWith(
        color: LfCores.texto,
        fontWeight: FontWeight.w700,
        fontFeatures: tabFig,
      ),
      larg: dir - 8,
    );
  }

  @override
  bool shouldRepaint(covariant _LinhaPainter o) => o.hover != hover || o.w != w;
}
