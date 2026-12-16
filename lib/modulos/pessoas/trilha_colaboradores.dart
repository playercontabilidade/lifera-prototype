import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/lf.dart';

/// Trilha "← Colaboradores › atual" do Novo e do Perfil.
class TrilhaColaboradores extends StatelessWidget {
  const TrilhaColaboradores(this.atual, {super.key});

  final String atual;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () => context.go('/pessoas/colaboradores'),
        child: Row(children: [
          const Icon(Icons.arrow_back, size: 16, color: LfCores.primaria),
          const SizedBox(width: 6),
          Text('Colaboradores', style: LfTexto.forte.copyWith(color: LfCores.primaria)),
          const Icon(Icons.chevron_right, size: 16, color: LfCores.textoFraco),
          Text(atual, style: LfTexto.rotulo),
        ]),
      );
}
