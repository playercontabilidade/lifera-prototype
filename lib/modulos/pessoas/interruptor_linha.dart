import 'package:flutter/material.dart';

import '../../core/design_system/lf.dart';

/// Interruptor com título e ajuda (Motivos e Campos).
class InterruptorLinha extends StatelessWidget {
  const InterruptorLinha({
    super.key,
    required this.rotulo,
    required this.valor,
    required this.aoMudar,
    this.ajuda,
  });

  final String rotulo;
  final String? ajuda;
  final bool valor;
  final ValueChanged<bool> aoMudar;

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(rotulo, style: LfTexto.forte.copyWith(fontWeight: FontWeight.w500)),
            if (ajuda != null) Text(ajuda!, style: LfTexto.rotulo),
          ]),
        ),
        Switch(value: valor, onChanged: aoMudar),
      ]);
}
