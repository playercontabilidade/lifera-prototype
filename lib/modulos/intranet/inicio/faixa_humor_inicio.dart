import 'package:flutter/material.dart';

import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../dados/modelos.dart';

/// Faixa de humor de uma linha no Início (V1). Sem aviso de anônimo/identificado.
class FaixaHumorInicio extends StatelessWidget {
  const FaixaHumorInicio({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final r = s.humorHoje;
    final estreito = MediaQuery.sizeOf(context).width < 560;
    final texto = Row(children: [
      Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(color: LfCores.primaria50, borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa)),
        child: const Icon(Icons.sentiment_satisfied_outlined, size: 20, color: LfCores.primaria),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            r == null ? 'Como você está hoje?' : 'Obrigado! Hoje você está ${r.rotulo.toLowerCase()}.',
            style: LfTexto.forte,
          ),
          if (r != null) Text('Toque em outra carinha para mudar até o fim do dia.', style: LfTexto.legenda),
        ]),
      ),
    ]);
    final carinhas = Row(mainAxisSize: MainAxisSize.min, children: [
      for (final h in Humor.values)
        Padding(
          padding: EdgeInsets.only(left: h == Humor.values.first ? 0 : 6),
          child: Tooltip(
            message: h.rotulo,
            child: Semantics(
              button: true,
              selected: r == h,
              label: h.rotulo,
              child: InkWell(
                onTap: () => s.responderHumor(h),
                customBorder: const CircleBorder(),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: r == h ? corDoHumor(h).withValues(alpha: 0.12) : LfCores.superficie,
                    border: Border.all(color: r == h ? corDoHumor(h) : LfCores.borda, width: r == h ? 2 : 1),
                  ),
                  child: Opacity(
                    opacity: r != null && r != h ? 0.45 : 1,
                    child: Icon(h.icone, size: 22, color: corDoHumor(h)),
                  ),
                ),
              ),
            ),
          ),
        ),
    ]);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: LfCores.superficie,
        borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
        border: Border.all(color: LfCores.borda),
      ),
      child: estreito
          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              texto,
              const SizedBox(height: 10),
              Align(alignment: Alignment.centerLeft, child: carinhas),
            ])
          : Row(children: [Expanded(child: texto), const SizedBox(width: 12), carinhas]),
    );
  }
}
