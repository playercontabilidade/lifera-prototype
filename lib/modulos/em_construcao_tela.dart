import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/acesso/modulo.dart';
import '../core/design_system/lf.dart';

/// Tela dos módulos que ainda não foram construídos no Lifera (spec §4).
class EmConstrucaoTela extends StatelessWidget {
  const EmConstrucaoTela({super.key, required this.modulo});

  final Modulo modulo;

  @override
  Widget build(BuildContext context) {
    return LfPagina(filhos: [
      LfCabecalhoTela(
        titulo: modulo.rotulo,
        descricao: modulo.descricao.isEmpty ? '${modulo.grupo.rotulo} · ${modulo.produto.rotulo}' : modulo.descricao,
      ),
      const SizedBox(height: LfMedidas.e14),
      LfCartao(
        filho: LfVazio(
          icone: Icons.construction_outlined,
          titulo: 'Em construção no Lifera',
          texto: 'Este módulo do ${modulo.produto.rotulo} ainda está sendo trazido para o Lifera. '
              'Por enquanto, o resto do app já funciona normalmente.',
          acao: LfBotao.contorno(rotulo: 'Voltar ao Início', icone: Icons.home_outlined, aoTocar: () => context.go('/inicio')),
        ),
      ),
    ]);
  }
}
