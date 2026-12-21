import 'package:flutter/material.dart';

import '../../core/acesso/modulo.dart';
import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';
import '../intranet/inicio/cartoes_inicio.dart';
import 'blocos_inicio.dart';
import 'kpi_inicio.dart';
import 'mural_ponto_agil.dart';

/// Início do sistema. I4: Admin, RH e Gestor. I5: Colaborador.
/// Mural da Ponto Ágil: só Admin e RH (Levi, 2026-12-21).
class InicioTela extends StatefulWidget {
  const InicioTela({super.key});

  @override
  State<InicioTela> createState() => _InicioTelaState();
}

class _InicioTelaState extends State<InicioTela> {
  final Map<String, LfTamanhoBloco> _tam = {};

  void _mudar(String id, LfTamanhoBloco t) => setState(() {
        if (t == LfTamanhoBloco.padrao) {
          _tam.remove(id);
        } else {
          _tam[id] = t;
        }
      });

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final gestao = s.perfil != Perfil.colaborador;
    final mostraMural = s.perfil == Perfil.admin || s.perfil == Perfil.rh;
    final largo = MediaQuery.sizeOf(context).width >= 700;
    return LfPagina(
      filhos: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: SaudacaoInicio(gestao: gestao)),
            if (largo) ...[
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: LfBotao.contorno(
                  rotulo: 'Voltar ao padrão',
                  icone: Icons.restart_alt,
                  pequeno: true,
                  aoTocar: _tam.isEmpty ? null : () => setState(_tam.clear),
                ),
              ),
            ],
          ],
        ),
        if (mostraMural) ...[
          const SizedBox(height: LfMedidas.e14),
          const MuralPontoAgil(),
        ],
        const SizedBox(height: LfMedidas.e16),
        FaixaKpi(gestao ? kpisGestao(s) : kpisColaborador(s)),
        const SizedBox(height: LfMedidas.e16),
        LfGradeRedim(
          blocos: gestao ? blocosGestao(s) : blocosColaborador(s),
          tamanhos: _tam,
          aoMudar: _mudar,
        ),
      ],
    );
  }
}
