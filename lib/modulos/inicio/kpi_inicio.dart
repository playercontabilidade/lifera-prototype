import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/acesso/modulo.dart';
import '../../core/sessao/sessao.dart';
import '../../dados/exemplos.dart';
import 'graficos/kpi_g.dart';

/// Faixa de indicadores: 5 em linha a partir de 1100 px, 3 de 700, 2 de 480, 1 abaixo.
class FaixaKpi extends StatelessWidget {
  const FaixaKpi(this.itens, {super.key});
  final List<KpiG> itens;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth;
          final porLinha = w >= 1100 ? itens.length : (w >= 700 ? 3 : (w >= 480 ? 2 : 1));
          final linhas = <List<KpiG>>[];
          for (var i = 0; i < itens.length; i += porLinha) {
            linhas.add(itens.sublist(i, math.min(i + porLinha, itens.length)));
          }
          return Column(
            children: [
              for (var r = 0; r < linhas.length; r++) ...[
                if (r > 0) const SizedBox(height: 12),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var k = 0; k < linhas[r].length; k++) ...[
                        if (k > 0) const SizedBox(width: 12),
                        Expanded(child: linhas[r][k]),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      );
}

List<KpiG> kpisGestao(SessaoDemo s) {
  final g = s.perfil == Perfil.gestor;
  return [
    KpiG(
      rotulo: 'Absenteísmo do mês',
      valor: g ? '2,8%' : '3,1%',
      variacao: '−0,4 p.p. vs. novembro',
      bom: true,
      serie: const [3.9, 3.7, 3.6, 3.8, 3.5, 3.4, 3.6, 3.3, 3.2, 3.4, 3.3, 3.1],
    ),
    KpiG(
      rotulo: 'Atrasos no mês',
      valor: g ? '5,0%' : '4,2%',
      variacao: '+0,6 p.p. vs. novembro',
      bom: false,
      serie: const [3.1, 3.2, 3.0, 3.4, 3.5, 3.3, 3.7, 3.8, 3.9, 4.0, 4.1, 4.2],
    ),
    KpiG(
      rotulo: 'Horas extras no mês',
      valor: g ? '18h' : '126h',
      variacao: '−8% vs. novembro',
      bom: true,
      serie: const [148, 151, 143, 150, 139, 141, 137, 140, 133, 131, 129, 126],
    ),
    KpiG(
      rotulo: 'Saldo do banco de horas',
      valor: g ? '+38h' : '+412h',
      variacao: g ? '+4h vs. novembro' : '+31h vs. novembro',
      bom: null,
      serie: const [310, 322, 335, 340, 352, 360, 371, 379, 388, 396, 405, 412],
    ),
    KpiG(
      rotulo: 'Inconsistências abertas',
      valor: g ? '4' : '23',
      variacao: g ? '−1 vs. ontem' : '−5 vs. ontem',
      bom: true,
      serie: const [34, 31, 36, 30, 33, 29, 31, 28, 30, 27, 28, 23],
    ),
  ];
}

List<KpiG> kpisColaborador(SessaoDemo s) => [
      KpiG(
        rotulo: 'Saldo do banco de horas',
        valor: Exemplos.saldoBanco(s.eu),
        variacao: '+2h10 vs. novembro',
        bom: null,
        serie: const [-4.5, -1.0, 3.5, 6.0, 10.4, 12.5],
      ),
      const KpiG(
        rotulo: 'Horas no mês',
        valor: '151h de 176h',
        variacao: '',
        nota: 'Previsto até hoje: 148h',
        bom: null,
        serie: [20, 41, 62, 83, 104, 128, 151],
      ),
      const KpiG(
        rotulo: 'Atrasos no mês',
        valor: '2',
        variacao: '−1 vs. novembro',
        bom: true,
        serie: [4, 3, 3, 2, 3, 2],
      ),
    ];
