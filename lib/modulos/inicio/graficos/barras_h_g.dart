import 'package:flutter/material.dart';

import '../../../core/design_system/lf_tokens.dart';
import 'graficos_comum.dart';

export 'graficos_comum.dart';

/// Barras horizontais com marca de limite (meta ou teto).
class BarrasHG extends StatelessWidget {
  const BarrasHG({
    super.key,
    required this.itens,
    required this.max,
    required this.formato,
    this.limite,
    this.cor = LfCores.primaria,
    this.corAcima = LfCores.aviso,
    this.acimaSe = true,
  });
  final List<(String, double)> itens;
  final double max;
  final String Function(double) formato;

  /// Marca vertical. Barras que passam do limite (ou ficam abaixo, se [acimaSe] for falso) mudam de cor.
  final double? limite;
  final Color cor;
  final Color corAcima;
  final bool acimaSe;

  @override
  Widget build(BuildContext context) {
    final resumo = itens.isEmpty
        ? 'Barras horizontais sem dados.'
        : 'Barras horizontais: ${itens.map((i) => '${i.$1} ${formato(i.$2)}').join(', ')}.';
    return Semantics(
      label: resumo,
      child: Column(
        children: [
          for (final i in itens)
            Tooltip(
              message: '${i.$1}: ${formato(i.$2)}',
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    SizedBox(
                      width: 92,
                      child: Text(
                        i.$1,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: LfTexto.rotulo.copyWith(color: LfCores.texto),
                      ),
                    ),
                    Expanded(
                      child: SizedBox(
                        height: 12,
                        child: Stack(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: LfCores.regra,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: FractionallySizedBox(
                                widthFactor: max == 0 ? 0 : (i.$2 / max).clamp(0.0, 1.0),
                                child: Container(
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: (limite != null &&
                                            (acimaSe ? i.$2 > limite! : i.$2 < limite!))
                                        ? corAcima
                                        : cor,
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                              ),
                            ),
                            if (limite != null)
                              Align(
                                alignment: Alignment(
                                  2 * (max == 0 ? 0 : (limite! / max).clamp(0.0, 1.0)) - 1,
                                  0,
                                ),
                                child: Container(width: 2, height: 16, color: LfCores.texto),
                              ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 52,
                      child: Text(
                        formato(i.$2),
                        textAlign: TextAlign.right,
                        style: LfTexto.rotulo.copyWith(
                          color: LfCores.texto,
                          fontWeight: FontWeight.w600,
                          fontFeatures: tabFig,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
