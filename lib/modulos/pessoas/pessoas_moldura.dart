import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';

/// Cabeçalho, abas e as duas colunas das telas de Pessoas.
class PessoasMoldura extends StatelessWidget {
  const PessoasMoldura({
    super.key,
    required this.aba,
    required this.hero,
    required this.principal,
    required this.lateral,
    required this.busca,
    this.aoBuscar,
  });

  final String aba;
  final Widget hero;
  final Widget principal;
  final Widget lateral;
  final String busca;
  final ValueChanged<String>? aoBuscar;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    return LfPagina(filhos: [
      const LfCabecalhoTela(titulo: 'Pessoas', descricao: 'Colaboradores, departamentos e cadastros do Ponto'),
      const SizedBox(height: LfMedidas.e14),
      LfAbas<String>(
        abas: [
          LfAba('colab', 'Colaboradores', contagem: s.pessoas.length),
          const LfAba('deps', 'Departamentos'),
          const LfAba('locais', 'Locais de trabalho'),
          const LfAba('motivos', 'Motivos de desligamento'),
          const LfAba('campos', 'Campos personalizados'),
          const LfAba('audit', 'Auditoria'),
        ],
        selecionada: aba,
        aoTrocar: (v) => context.go(switch (v) {
          'colab' => '/pessoas/colaboradores',
          'deps' => '/pessoas/departamentos',
          'locais' => '/pessoas/locais',
          'motivos' => '/pessoas/motivos',
          'campos' => '/pessoas/campos',
          'audit' => '/pessoas/auditoria',
          _ => '/pessoas/colaboradores',
        }),
        direita: LfBusca(dica: busca, largura: 220, compacta: true, aoMudar: aoBuscar ?? (_) {}),
      ),
      const SizedBox(height: LfMedidas.e16),
      hero,
      const SizedBox(height: LfMedidas.e16),
      LfLayoutLateral(principal: principal, lateral: lateral, larguraLateral: 400),
    ]);
  }
}
