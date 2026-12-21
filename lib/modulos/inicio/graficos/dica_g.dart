import 'package:flutter/material.dart';

import '../../../core/design_system/lf_tokens.dart';
import 'graficos_comum.dart';

/// Dica com os valores ao passar o mouse.
class DicaG extends StatelessWidget {
  const DicaG({super.key, required this.titulo, required this.linhas});
  final String titulo;
  final List<(Color, String, String)> linhas;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: LfCores.superficie,
          borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
          border: Border.all(color: LfCores.borda),
          boxShadow: const [
            BoxShadow(
              color: LfCores.sombra,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              style: LfTexto.rotulo.copyWith(
                color: LfCores.texto,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            for (final l in linhas)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: l.$1,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text('${l.$2}  ', style: LfTexto.legenda),
                    Text(
                      l.$3,
                      style: LfTexto.legenda.copyWith(
                        color: LfCores.texto,
                        fontWeight: FontWeight.w600,
                        fontFeatures: tabFig,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
}
