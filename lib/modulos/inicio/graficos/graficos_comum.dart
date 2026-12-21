import 'package:flutter/material.dart';

import '../../../core/design_system/lf_tokens.dart';

/// Série de um gráfico: nome visível na legenda e na dica, cor só por token.
class SerieG {
  const SerieG(this.nome, this.cor);
  final String nome;
  final Color cor;
}

const tabFig = [FontFeature.tabularFigures()];

String fmtPct(double v, {int casas = 0}) =>
    '${v.toStringAsFixed(casas).replaceAll('.', ',')}%';

String fmtNum(double v, {int casas = 0}) =>
    v.toStringAsFixed(casas).replaceAll('.', ',');

void pintarTexto(
  Canvas c,
  String t,
  Offset o, {
  TextStyle? estilo,
  TextAlign alinhar = TextAlign.left,
  double larg = 60,
}) {
  final tp = TextPainter(
    text: TextSpan(text: t, style: estilo ?? LfTexto.legenda),
    textDirection: TextDirection.ltr,
    textAlign: alinhar,
    maxLines: 1,
  )..layout(maxWidth: larg);
  final dx = switch (alinhar) {
    TextAlign.right => o.dx - tp.width,
    TextAlign.center => o.dx - tp.width / 2,
    _ => o.dx,
  };
  tp.paint(c, Offset(dx, o.dy));
}
