import 'package:flutter/material.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../dados/modelos.dart';
import 'cartoes_inicio.dart';
import 'faixa_humor_inicio.dart';
import 'mural_noticias.dart';

bool _temIntranetLiberada(SessaoDemo s) =>
    Modulo.values.any((m) => m.produto == Produto.intranet && s.liberado(m));

/// Início v4: mural de notícias + feed em uma coluna na largura toda (V1).
class InicioTela extends StatelessWidget {
  const InicioTela({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final gestao = s.perfil != Perfil.colaborador;

    if (!_temIntranetLiberada(s)) {
      final principal = <Widget>[
        if (s.perfil == Perfil.admin) const ConviteIntranet(),
        const AtalhosSeuPonto(),
      ];
      final lateral = <Widget>[
        if ((s.perfil == Perfil.colaborador || s.perfil == Perfil.gestor) && s.liberado(Modulo.humorometro))
          const CartaoHumor(),
        const ProximosNoPonto(),
      ];
      return LfPagina(filhos: [
        SaudacaoInicio(gestao: gestao),
        const SizedBox(height: LfMedidas.e14),
        const FaixaTrabalho(),
        const SizedBox(height: LfMedidas.e16),
        LayoutBuilder(builder: (context, c) {
          if (c.maxWidth < 900) {
            return PilhaInicio([...principal, ...lateral]);
          }
          return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(flex: 2, child: PilhaInicio(principal)),
            const SizedBox(width: LfMedidas.e16),
            Expanded(child: PilhaInicio(lateral)),
          ]);
        }),
      ]);
    }

    final responde =
        (s.perfil == Perfil.colaborador || s.perfil == Perfil.gestor) && s.liberado(Modulo.humorometro);
    // V9: feed de verdade (posts novos no topo; sem apagados e tirados do ar).
    final posts = s.liberado(Modulo.comunicacao) ? s.feed : const <Publicacao>[];

    return LfPagina(filhos: [
      SaudacaoInicio(gestao: gestao),
      const SizedBox(height: LfMedidas.e14),
      const MuralNoticias(),
      const SizedBox(height: LfMedidas.e16),
      const FaixaTrabalho(),
      if (responde) ...[const SizedBox(height: LfMedidas.e12), const FaixaHumorInicio()],
      if (s.liberado(Modulo.comunicacao)) ...[
        const SizedBox(height: LfMedidas.e16),
        if (s.podePublicarNoMural) ...[const Compositor(), const SizedBox(height: LfMedidas.e16)],
        PilhaInicio([for (final p in posts) PostInicio(post: p)]),
      ],
    ]);
  }
}
