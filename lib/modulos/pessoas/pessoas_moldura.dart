import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/lf.dart';

/// Cabeçalho, abas e as duas colunas das telas de Pessoas.
class PessoasMoldura extends StatelessWidget {
  const PessoasMoldura({
    super.key,
    required this.aba,
    required this.hero,
    required this.principal,
    required this.lateral,
    required this.busca,
  });

  final String aba;
  final Widget hero;
  final Widget principal;
  final Widget lateral;
  final String busca;

  @override
  Widget build(BuildContext context) {
    return LfPagina(filhos: [
      const LfCabecalhoTela(titulo: 'Pessoas', descricao: 'Colaboradores, departamentos e cadastros do Ponto'),
      const SizedBox(height: LfMedidas.e14),
      LfAbas<String>(
        abas: const [
          LfAba('deps', 'Departamentos'),
          LfAba('motivos', 'Motivos de desligamento'),
          LfAba('campos', 'Campos personalizados'),
        ],
        selecionada: aba,
        aoTrocar: (v) => context.go('/pessoas/${v == 'deps' ? 'departamentos' : v}'),
        direita: LfBusca(dica: busca, largura: 220, compacta: true, aoMudar: (_) {}),
      ),
      const SizedBox(height: LfMedidas.e16),
      hero,
      const SizedBox(height: LfMedidas.e16),
      LfLayoutLateral(principal: principal, lateral: lateral, larguraLateral: 400),
    ]);
  }
}
