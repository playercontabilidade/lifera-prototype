import 'package:flutter/material.dart';

import '../../../core/design_system/lf_tokens.dart';
import 'graficos_comum.dart';

/// Indicador: rótulo, valor, etiqueta de variação e comparação. Sem linha de tendência.
class KpiG extends StatelessWidget {
  const KpiG({
    super.key,
    required this.rotulo,
    required this.valor,
    required this.variacao,
    required this.bom,
    this.serie = const [],
    this.nota,
    this.rotulos,
    this.formato,
  });
  final String rotulo;
  final String valor;

  /// Texto da variação ("−0,4 p.p. vs. outubro"). Vazio = sem comparação.
  final String variacao;

  /// `true` melhora (verde), `false` piora (vermelho), `null` neutro.
  final bool? bom;

  /// Série de 12 pontos do mockup: descartada, fica só para o porte da I4.
  final List<double> serie;
  final String? nota;
  final List<String>? rotulos;
  final String Function(double)? formato;

  @override
  Widget build(BuildContext context) {
    final cor = bom == null ? LfCores.texto2 : (bom! ? LfCores.okTexto : LfCores.erroTexto);
    final fundo = bom == null
        ? LfCores.primaria50
        : (bom! ? LfCores.ok.withValues(alpha: 0.12) : LfCores.erro.withValues(alpha: 0.12));
    final sobe = variacao.startsWith('+');
    final corte = variacao.indexOf(' vs.');
    final pilula = corte < 0 ? variacao : variacao.substring(0, corte);
    final contra = corte < 0 ? null : variacao.substring(corte + 1);
    final estado = bom == null ? 'neutro' : (bom! ? 'melhorou' : 'piorou');
    return Semantics(
      label: '$rotulo: $valor. $variacao ($estado).',
      child: Container(
        decoration: BoxDecoration(
          color: LfCores.superficie,
          borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
          border: Border.all(color: LfCores.borda),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    rotulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: LfTexto.rotulo,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          valor,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: LfTexto.kpi.copyWith(fontFeatures: tabFig),
                        ),
                      ),
                      if (variacao.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: fundo,
                              borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  sobe ? Icons.arrow_upward : Icons.arrow_downward,
                                  size: 12,
                                  color: cor,
                                ),
                                const SizedBox(width: 2),
                                Flexible(
                                  child: Text(
                                    pilula,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: LfTexto.legenda.copyWith(
                                      color: cor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    nota ?? contra ?? ' ',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: LfTexto.legenda,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
