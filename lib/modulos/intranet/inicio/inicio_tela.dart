import 'package:flutter/material.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../dados/exemplos.dart';
import 'cartoes_inicio.dart';

bool _temIntranetLiberada(SessaoDemo s) =>
    Modulo.values.any((m) => m.produto == Produto.intranet && s.liberado(m));

/// Início v3: mural — ou visão só do Ponto quando a empresa não contratou a Intranet (F12).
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

    final principal = <Widget>[
      if (s.liberado(Modulo.comunicacao)) const Compositor(),
      if (s.liberado(Modulo.comunicacao))
        for (final p in Exemplos.publicacoes(s.empresa, s.comunicados)) PostInicio(post: p),
    ];
    final lateral = <Widget>[
      if (s.liberado(Modulo.diretorio)) const AtalhosInicio(),
      if (s.liberado(Modulo.aniversariantes)) const AniversarioHoje(),
      if (s.liberado(Modulo.agenda)) const Eventos(),
      if (!gestao && s.liberado(Modulo.humorometro)) const HumorCompacto(),
      if (s.liberado(Modulo.diretorio)) const NovosColegas(),
    ];
    return LfPagina(filhos: [
      SaudacaoInicio(gestao: gestao),
      const SizedBox(height: LfMedidas.e14),
      const FaixaTrabalho(),
      const SizedBox(height: LfMedidas.e16),
      LayoutBuilder(builder: (context, c) {
        if (c.maxWidth < 900) {
          return PilhaInicio([if (lateral.isNotEmpty) lateral.first, ...principal, ...lateral.skip(1)]);
        }
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: 2, child: PilhaInicio(principal)),
          const SizedBox(width: LfMedidas.e16),
          Expanded(child: PilhaInicio(lateral)),
        ]);
      }),
    ]);
  }
}