import 'package:flutter/material.dart';

import '../lf_tokens.dart';
import 'lf_cartao.dart';

/// Bloco com número no cabeçalho (editor de escala / novo comunicado).
class LfBlocoNumerado extends StatelessWidget {
  const LfBlocoNumerado({super.key, required this.numero, required this.titulo, required this.filho});

  final int numero;
  final String titulo;
  final Widget filho;

  @override
  Widget build(BuildContext context) => Container(
        decoration: lfCaixa,
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: LfCores.primaria, shape: BoxShape.circle),
              child: Text(
                '$numero',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                titulo,
                style: LfTexto.tituloCartao,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ]),
          const SizedBox(height: 14),
          filho,
        ]),
      );
}
