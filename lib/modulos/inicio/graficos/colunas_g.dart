import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/design_system/lf_tokens.dart';
import 'dica_g.dart';
import 'graficos_comum.dart';

export 'graficos_comum.dart';

/// Colunas empilhadas, agrupadas ou simples, com meta tracejada.
class ColunasG extends StatefulWidget {
  const ColunasG({
    super.key,
    required this.rotulosX,
    required this.series,
    required this.valores,
    required this.max,
    this.empilhado = true,
    this.formato,
    this.meta,
    this.metaRotulo,
    this.altura = 150,
    this.passoRotulo = 1,
    this.titulosDica,
  });
  final List<String> rotulosX;
  final List<SerieG> series;
  final List<List<double>> valores;
  final double max;
  final bool empilhado;
  final String Function(double)? formato;
  final double? meta;
  final String? metaRotulo;
  final double altura;
  final int passoRotulo;
  final List<String>? titulosDica;

  @override
  State<ColunasG> createState() => _ColunasGState();
}

class _ColunasGState extends State<ColunasG> {
  int? _h;
  double _larg = 300;

  String get _resumo {
    if (widget.rotulosX.isEmpty || widget.series.isEmpty) {
      return 'Gráfico de colunas sem dados.';
    }
    final nomes = widget.series.map((s) => s.nome).join(', ');
    var maior = 0.0;
    for (final serie in widget.valores) {
      for (final v in serie) {
        if (v > maior) maior = v;
      }
    }
    final f = widget.formato ?? (v) => fmtNum(v);
    return 'Gráfico de colunas: $nomes. Maior valor ${f(maior)}.';
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.rotulosX.length;
    const esq = 30.0;
    final slot = n == 0 ? 1.0 : (_larg - esq) / n;
    final f = widget.formato ?? (v) => fmtNum(v);
    Widget? dica;
    if (_h != null && n > 0) {
      final i = _h!;
      dica = Positioned(
        left: (esq + slot * (i + 0.5) - 78).clamp(0, math.max(0, _larg - 160)).toDouble(),
        top: 0,
        child: IgnorePointer(
          child: DicaG(
            titulo: widget.titulosDica?[i] ?? widget.rotulosX[i],
            linhas: [
              for (var s = 0; s < widget.series.length; s++)
                (
                  widget.series[s].cor,
                  widget.series[s].nome,
                  f(s < widget.valores.length && i < widget.valores[s].length ? widget.valores[s][i] : 0),
                ),
            ],
          ),
        ),
      );
    }
    // Sem LayoutBuilder: o bloco fica dentro de IntrinsicHeight. A largura vem da caixa no hover.
    return Semantics(
      label: _resumo,
      child: MouseRegion(
        onHover: (e) {
          if (n == 0) return;
          final larg = (context.size?.width ?? _larg);
          final sl = (larg - esq) / n;
          final i = ((e.localPosition.dx - esq) / sl).floor();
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
                child: CustomPaint(painter: _ColunasPainter(widget, _h, esq)),
              ),
              ?dica,
            ],
          ),
        ),
      ),
    );
  }
}

class _ColunasPainter extends CustomPainter {
  _ColunasPainter(this.w, this.hover, this.esq);
  final ColunasG w;
  final int? hover;
  final double esq;

  @override
  void paint(Canvas c, Size size) {
    final n = w.rotulosX.length;
    const baixo = 18.0;
    final area = Rect.fromLTRB(esq, 4, size.width, size.height - baixo);
    if (n == 0 || area.width <= 0) return;
    final slot = area.width / n;
    final grade = Paint()
      ..color = LfCores.regra
      ..strokeWidth = 1;
    for (final t in [0.0, 0.5, 1.0]) {
      final y = area.bottom - area.height * t;
      c.drawLine(Offset(area.left, y), Offset(area.right, y), grade);
      pintarTexto(
        c,
        (w.max * t).round().toString(),
        Offset(esq - 6, y - 6),
        alinhar: TextAlign.right,
        larg: esq - 6,
      );
    }
    final nSer = w.series.length;
    for (var i = 0; i < n; i++) {
      final cx = area.left + slot * (i + 0.5);
      if (hover == i) {
        c.drawRect(
          Rect.fromLTWH(area.left + slot * i, area.top, slot, area.height),
          Paint()..color = LfCores.primaria50.withValues(alpha: 0.6),
        );
      }
      final larg = math.min(
        slot * (w.empilhado ? 0.62 : 0.78),
        w.empilhado ? 22.0 : 30.0,
      );
      if (w.empilhado) {
        var base = area.bottom;
        for (var s = 0; s < nSer; s++) {
          final valor = s < w.valores.length && i < w.valores[s].length ? w.valores[s][i] : 0.0;
          final h = w.max == 0 ? 0.0 : area.height * valor / w.max;
          if (h <= 0) continue;
          final topo = s == nSer - 1 ||
              w.valores.skip(s + 1).every((v) => i >= v.length || v[i] <= 0);
          final r = Rect.fromLTWH(
            cx - larg / 2,
            base - h,
            larg,
            math.max(0, h - (s == 0 ? 0 : 2)),
          );
          c.drawRRect(
            RRect.fromRectAndCorners(
              r,
              topLeft: topo ? const Radius.circular(3) : Radius.zero,
              topRight: topo ? const Radius.circular(3) : Radius.zero,
            ),
            Paint()..color = w.series[s].cor,
          );
          base -= h;
        }
      } else {
        final gl = nSer == 0 ? larg : (larg - 2 * (nSer - 1)) / nSer;
        for (var s = 0; s < nSer; s++) {
          final valor = s < w.valores.length && i < w.valores[s].length ? w.valores[s][i] : 0.0;
          final h = w.max == 0 ? 0.0 : area.height * valor / w.max;
          final x = cx - larg / 2 + s * (gl + 2);
          c.drawRRect(
            RRect.fromRectAndCorners(
              Rect.fromLTWH(x, area.bottom - h, gl, h),
              topLeft: const Radius.circular(3),
              topRight: const Radius.circular(3),
            ),
            Paint()..color = w.series[s].cor,
          );
        }
      }
      if (i % w.passoRotulo == 0) {
        pintarTexto(
          c,
          w.rotulosX[i],
          Offset(cx, area.bottom + 4),
          alinhar: TextAlign.center,
          larg: slot * w.passoRotulo,
        );
      }
    }
    if (w.meta != null && w.max != 0) {
      final y = area.bottom - area.height * w.meta! / w.max;
      final p = Paint()
        ..color = LfCores.texto2
        ..strokeWidth = 1;
      for (var x = area.left; x < area.right; x += 6) {
        c.drawLine(Offset(x, y), Offset(math.min(x + 3, area.right), y), p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ColunasPainter o) => o.hover != hover || o.w != w;
}
