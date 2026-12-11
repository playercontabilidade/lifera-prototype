import 'package:flutter/material.dart';

import '../../../core/util/formatos.dart';
import '../../../dados/ponto/escalas_ponto.dart';
import '../lf_tokens.dart';

/// Régua de 24 h com barras de jornada.
class LfRegua extends StatelessWidget {
  const LfRegua({
    super.key,
    required this.jornadas,
    this.altura = 12,
    this.marcas = false,
    this.textos = false,
    this.aoTocar,
  });

  final List<Jornada> jornadas;
  final double altura;
  final bool marcas;
  final bool textos;
  final void Function(int indice)? aoTocar;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth;
        final barras = <Widget>[];
        for (final (ji, j) in jornadas.indexed) {
          final trechos = j.saida > j.entrada ? [(j.entrada, j.saida)] : [(j.entrada, 1440), (0, j.saida)];
          final maior = trechos.reduce((a, b) => (a.$2 - a.$1) >= (b.$2 - b.$1) ? a : b);
          final rotulo = '${Fmt.horaDoDia(j.entrada)}–${Fmt.horaDoDia(j.saida)}';
          for (final t in trechos) {
            final largura = w * (t.$2 - t.$1) / 1440;
            barras.add(Positioned(
              left: w * t.$1 / 1440,
              width: largura,
              top: 0,
              bottom: 0,
              child: GestureDetector(
                onTap: aoTocar == null ? null : () => aoTocar!(ji),
                child: MouseRegion(
                  cursor: aoTocar == null ? MouseCursor.defer : SystemMouseCursors.click,
                  child: Container(
                    key: ValueKey('barra-${j.entrada}-${t.$1}'),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: j.noturna ? LfCores.moldura2 : LfCores.primaria,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: textos && t == maior && largura >= 80
                        ? Text(
                            rotulo,
                            maxLines: 1,
                            overflow: TextOverflow.clip,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white),
                          )
                        : null,
                  ),
                ),
              ),
            ));
          }
        }
        final linha = SizedBox(
          height: altura,
          child: Stack(children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(color: LfCores.regra, borderRadius: BorderRadius.circular(3)),
              ),
            ),
            for (final h in [3, 6, 9, 12, 15, 18, 21])
              Positioned(
                left: w * h / 24,
                top: 0,
                bottom: 0,
                child: Container(width: 1, color: h % 6 == 0 ? LfCores.borda : LfCores.regra),
              ),
            ...barras,
          ]),
        );
        if (!marcas) return linha;
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          linha,
          const SizedBox(height: 6),
          SizedBox(
            height: 14,
            child: Stack(children: [
              for (final h in (w < 260 ? [0, 6, 12, 18, 24] : [0, 3, 6, 9, 12, 15, 18, 21, 24]))
                Positioned(
                  left: (w * h / 24 - (h == 24 ? 22 : h == 0 ? 0 : 11)).clamp(0, w - 22),
                  child: Text('${h.toString().padLeft(2, '0')}h', style: LfTexto.legenda),
                ),
            ]),
          ),
        ]);
      });
}
