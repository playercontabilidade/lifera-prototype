import 'package:flutter/material.dart';

import '../../../core/design_system/lf_tokens.dart';
import 'graficos_comum.dart';

export 'graficos_comum.dart';

/// Legenda sempre visível quando há mais de uma série.
class LegendaG extends StatelessWidget {
  const LegendaG(this.itens, {super.key});
  final List<SerieG> itens;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 14,
        runSpacing: 4,
        children: [
          for (final i in itens)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i.cor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    i.nome,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: LfTexto.rotulo,
                  ),
                ),
              ],
            ),
        ],
      );
}
