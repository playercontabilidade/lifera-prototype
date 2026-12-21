import 'package:flutter/material.dart';

import '../../../core/design_system/lf_tokens.dart';
import 'graficos_comum.dart';

export 'graficos_comum.dart';

/// Mapa de calor em uma cor só, do claro ao escuro.
class CalorG extends StatelessWidget {
  const CalorG({
    super.key,
    required this.linhas,
    required this.colunas,
    required this.valores,
    required this.limite,
  });
  final List<String> linhas;
  final List<String> colunas;
  final List<List<double>> valores;

  /// Acima disto a célula leva borda de atenção (cobertura em risco).
  final double limite;

  @override
  Widget build(BuildContext context) {
    final resumo = linhas.isEmpty
        ? 'Mapa de calor sem dados.'
        : 'Mapa de calor de férias. Limite de atenção ${fmtPct(limite * 100)}.';
    return Semantics(
      label: resumo,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const SizedBox(width: 92),
              for (final c in colunas)
                Expanded(child: Center(child: Text(c, style: LfTexto.legenda))),
            ],
          ),
          const SizedBox(height: 4),
          for (var r = 0; r < linhas.length; r++)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Row(
                children: [
                  SizedBox(
                    width: 92,
                    child: Text(
                      linhas[r],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: LfTexto.rotulo.copyWith(color: LfCores.texto),
                    ),
                  ),
                  for (var c = 0; c < colunas.length; c++)
                    Expanded(
                      child: Tooltip(
                        message:
                            '${linhas[r]} · ${colunas[c]}: ${fmtPct((r < valores.length && c < valores[r].length ? valores[r][c] : 0) * 100)} de férias'
                            '${(r < valores.length && c < valores[r].length ? valores[r][c] : 0) > limite ? ' (acima de ${fmtPct(limite * 100)}: cobertura em risco)' : ''}',
                        child: Builder(builder: (context) {
                          final v = r < valores.length && c < valores[r].length ? valores[r][c] : 0.0;
                          return Container(
                            height: 28,
                            margin: const EdgeInsets.symmetric(horizontal: 1),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Color.lerp(
                                LfCores.primaria50,
                                LfCores.primaria,
                                (v / 0.35).clamp(0, 1),
                              ),
                              borderRadius: BorderRadius.circular(3),
                              border: v > limite ? Border.all(color: LfCores.aviso, width: 2) : null,
                            ),
                            child: Text(
                              '${(v * 100).round()}',
                              style: LfTexto.legenda.copyWith(
                                color: v / 0.35 > 0.55 ? LfCores.superficie : LfCores.texto,
                                fontWeight: FontWeight.w600,
                                fontFeatures: tabFig,
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text('0%', style: LfTexto.legenda),
              const SizedBox(width: 6),
              Container(
                width: 96,
                height: 8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  gradient: const LinearGradient(
                    colors: [LfCores.primaria50, LfCores.primaria],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text('35%+', style: LfTexto.legenda),
              const SizedBox(width: 14),
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  border: Border.all(color: LfCores.aviso, width: 2),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'acima de ${fmtPct(limite * 100)}: cobertura em risco',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: LfTexto.legenda,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
