import 'package:flutter/material.dart';

import '../../core/design_system/lf.dart';
import '../../core/util/formatos.dart';
import '../../dados/ponto/escalas_ponto.dart';

const diasCurtosEscala = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];

/// Semana inteira: dia, régua, horários e previsto.
class SemanaDaEscala extends StatelessWidget {
  const SemanaDaEscala({super.key, required this.escala});

  final Escala escala;

  @override
  Widget build(BuildContext context) {
    Widget linha(String rotulo, List<Jornada> j, int previsto, {double larguraRotulo = 38}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(
              width: larguraRotulo,
              child: Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Text(rotulo, style: LfTexto.rotulo.copyWith(fontWeight: FontWeight.w600, color: LfCores.texto)),
              ),
            ),
            Expanded(
              child: j.isEmpty
                  ? Text('Folga', style: LfTexto.rotulo)
                  : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      LfRegua(jornadas: j, altura: 10),
                      const SizedBox(height: 3),
                      Text(
                        [for (final x in j) '${Fmt.horaDoDia(x.entrada)}–${Fmt.horaDoDia(x.saida)}'].join(' · '),
                        style: LfTexto.legenda,
                      ),
                    ]),
            ),
            SizedBox(
              width: 52,
              child: Text(
                j.isEmpty ? '' : Fmt.horasMin(previsto),
                textAlign: TextAlign.right,
                style: LfTexto.rotulo.copyWith(color: LfCores.texto),
              ),
            ),
          ]),
        );

    if (escala.tipo.cicloUnico) {
      final j = escala.jornadasDoDia(0);
      return Column(children: [
        linha('Modelo', j, escala.previstoDia(0), larguraRotulo: 52),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: LfCores.nota,
            borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
            border: Border.all(color: LfCores.notaBorda),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.info_outline, size: 16, color: LfCores.avisoTexto),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Trabalha 1 dia e folga o seguinte. Cada colaborador precisa ter a data de início no cadastro.',
                style: LfTexto.rotulo.copyWith(color: LfCores.avisoTexto),
              ),
            ),
          ]),
        ),
      ]);
    }

    return Column(children: [
      for (var d = 1; d <= 7; d++) linha(diasCurtosEscala[d - 1], escala.jornadasDoDia(d), escala.previstoDia(d)),
    ]);
  }
}

/// Legenda da régua de 24 h (lista, painel e editor).
class LegendaDaEscala extends StatelessWidget {
  const LegendaDaEscala({super.key});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: lfCaixa,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('LEGENDA', style: LfTexto.legenda.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.7)),
          const SizedBox(height: 8),
          Wrap(spacing: 14, runSpacing: 6, children: [
            for (final (cor, t) in const [
              (LfCores.primaria, 'Jornada de dia'),
              (LfCores.moldura2, 'Jornada noturna'),
              (LfCores.regra, 'Fora do horário'),
            ])
              Row(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 22,
                  height: 10,
                  decoration: BoxDecoration(
                    color: cor,
                    borderRadius: BorderRadius.circular(3),
                    border: cor == LfCores.regra ? Border.all(color: LfCores.borda) : null,
                  ),
                ),
                const SizedBox(width: 6),
                Text(t, style: LfTexto.rotulo),
              ]),
          ]),
          const SizedBox(height: 8),
          Text('A régua vai de 00h a 24h. As linhas finas marcam de 3 em 3 horas.', style: LfTexto.rotulo),
        ]),
      );
}
