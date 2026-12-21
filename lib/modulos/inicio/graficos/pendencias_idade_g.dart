import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/design_system/lf_tokens.dart';
import 'legenda_g.dart';

/// Pendência agrupada pelo tempo de espera.
class PendenciaIdade {
  const PendenciaIdade(this.tipo, this.icone, this.faixas);
  final String tipo;
  final IconData icone;

  /// 0 a 2 dias, 3 a 7 dias, mais de 7 dias.
  final List<int> faixas;
  int get total => faixas.fold(0, (a, b) => a + b);
}

const faixasIdade = [
  SerieG('0 a 2 dias', LfCores.primaria2),
  SerieG('3 a 7 dias', LfCores.aviso),
  SerieG('Mais de 7 dias', LfCores.erro),
];

/// Barras empilhadas por tempo de espera.
class PendenciasIdadeG extends StatelessWidget {
  const PendenciasIdadeG(this.itens, {super.key});
  final List<PendenciaIdade> itens;

  @override
  Widget build(BuildContext context) {
    final maior = itens.isEmpty ? 1 : itens.map((e) => e.total).fold<int>(1, math.max);
    final resumo = itens.isEmpty
        ? 'Pendências por tempo de espera sem dados.'
        : 'Pendências por tempo de espera: ${itens.map((i) => '${i.tipo} ${i.total}').join(', ')}.';
    return Semantics(
      label: resumo,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LegendaG(faixasIdade),
          const SizedBox(height: 8),
          for (final i in itens)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Icon(i.icone, size: 16, color: LfCores.primaria),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 96,
                    child: Text(
                      i.tipo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: LfTexto.rotulo.copyWith(color: LfCores.texto),
                    ),
                  ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: (i.total / maior).clamp(0.0, 1.0),
                        child: SizedBox(
                          height: 12,
                          child: Row(
                            children: [
                              for (var k = 0; k < 3; k++)
                                if (k < i.faixas.length && i.faixas[k] > 0)
                                  Expanded(
                                    flex: i.faixas[k],
                                    child: Tooltip(
                                      message: '${i.tipo} · ${faixasIdade[k].nome}: ${i.faixas[k]}',
                                      child: Container(
                                        margin: EdgeInsets.only(
                                          left: k == 0 || (k == 1 && i.faixas[0] == 0) ? 0 : 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: faixasIdade[k].cor,
                                          borderRadius: BorderRadius.circular(3),
                                        ),
                                      ),
                                    ),
                                  ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 26,
                    child: Text(
                      '${i.total}',
                      textAlign: TextAlign.right,
                      style: LfTexto.rotulo.copyWith(
                        color: LfCores.texto,
                        fontWeight: FontWeight.w700,
                        fontFeatures: tabFig,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
