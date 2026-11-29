import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/acesso/acesso.dart';
import '../../core/acesso/modulo.dart';
import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';
import '../../dados/exemplos.dart';

/// Conheça v2 (F9): herói do módulo, benefícios, como funciona e o que a empresa já usa.
class ConhecaTela extends StatelessWidget {
  const ConhecaTela({super.key, required this.modulo});

  final Modulo modulo;

  static const _iconesBeneficio = [
    Icons.calendar_view_week_outlined,
    Icons.timer_outlined,
    Icons.swap_horiz,
    Icons.notifications_active_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final m = modulo;
    final jaUsa = Modulo.values.where((x) => x.produto == m.produto && Acesso.contratado(x, s.empresa)).toList();
    final passos = Exemplos.comoFunciona(m);

    final principal = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const LfTituloGrupo('O que você ganha'),
      LayoutBuilder(builder: (context, c) {
        final colunas = c.maxWidth >= 640 ? 2 : 1;
        final largura = (c.maxWidth - 12 * (colunas - 1)) / colunas;
        return Wrap(spacing: 12, runSpacing: 12, children: [
          for (final (i, b) in m.beneficios.indexed)
            SizedBox(
              width: largura,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: LfCores.superficie,
                  borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
                  border: Border.all(color: LfCores.borda),
                ),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: LfCores.primaria50,
                      borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
                    ),
                    child: Icon(_iconesBeneficio[i % _iconesBeneficio.length], color: LfCores.primaria, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Padding(padding: const EdgeInsets.only(top: 9), child: Text(b, style: LfTexto.forte))),
                ]),
              ),
            ),
        ]);
      }),
      const LfTituloGrupo('Como funciona', topo: 22),
      Container(
        decoration: BoxDecoration(
          color: LfCores.superficie,
          borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
          border: Border.all(color: LfCores.borda),
        ),
        padding: const EdgeInsets.all(18),
        child: Column(children: [
          for (final (i, passo) in passos.indexed) ...[
            if (i > 0) const SizedBox(height: 14),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: LfCores.primaria, shape: BoxShape.circle),
                child: Text('${i + 1}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(passo.$1, style: LfTexto.forte),
                  Text(passo.$2, style: LfTexto.corpo2),
                ]),
              ),
            ]),
          ],
        ]),
      ),
    ]);

    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const LfTituloGrupo.espaco(),
      LfCartao(
        titulo: 'Sua empresa já usa',
        descricao: '${jaUsa.length} módulos do ${m.produto.rotulo}',
        icone: Icons.verified_outlined,
        filho: Column(children: [
          for (final x in jaUsa)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(children: [
                Icon(x.icone, size: 18, color: LfCores.primaria),
                const SizedBox(width: 10),
                Expanded(child: Text(x.rotulo, style: LfTexto.corpo)),
                const Icon(Icons.check, size: 16, color: LfCores.ok),
              ]),
            ),
        ]),
      ),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: LfCores.secundaria50,
          borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
          border: Border.all(color: LfCores.secundaria200),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Quer ver funcionando?', style: LfTexto.tituloCartao),
          const SizedBox(height: 4),
          Text(
            'Um especialista mostra o módulo com os dados da sua empresa em 20 minutos.',
            style: LfTexto.corpo2,
          ),
          const SizedBox(height: 12),
          LfBotao(
            rotulo: 'Agendar demonstração',
            icone: Icons.event_outlined,
            expandir: true,
            aoTocar: () => lfAviso(context, 'Demonstração agendada'),
          ),
        ]),
      ),
    ]);

    return LfPagina(filhos: [
      InkWell(
        onTap: () => context.go('/admin/modulos'),
        child: Row(children: [
          const Icon(Icons.arrow_back, size: 16, color: LfCores.primaria),
          const SizedBox(width: 6),
          Text('Módulos contratados', style: LfTexto.forte.copyWith(color: LfCores.primaria)),
        ]),
      ),
      const SizedBox(height: LfMedidas.e14),
      LfHeroi(
        cor: m.produto == Produto.intranet ? LfCores.secundariaTexto : LfCores.primaria,
        icone: m.icone,
        etiqueta: '${m.produto.rotulo} · disponível para contratar',
        titulo: m.rotulo,
        texto: m.descricao,
        inicio: Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: LfCores.sobreCapaFaixa,
            borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
          ),
          child: Icon(m.icone, color: Colors.white, size: 34),
        ),
        acao: LfBotao.claro(
          rotulo: 'Falar com vendas',
          icone: Icons.support_agent_outlined,
          aoTocar: () => lfAviso(context, 'Pedido enviado para o comercial'),
        ),
      ),
      const SizedBox(height: LfMedidas.e16),
      LfLayoutLateral(principal: principal, lateral: lateral, larguraLateral: 340),
    ]);
  }
}
