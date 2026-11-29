import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/acesso/acesso.dart';
import '../../core/acesso/modulo.dart';
import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';

/// Módulos contratados v2 (F9): herói + grade de cartões por produto/grupo.
class AdminModulosTela extends StatelessWidget {
  const AdminModulosTela({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final vendidos = Modulo.values.where((m) => m.produto != Produto.nucleo).toList();
    final contratados = vendidos.where((m) => Acesso.contratado(m, s.empresa)).length;
    return LfPagina(filhos: [
      const LfCabecalhoTela(
        titulo: 'Módulos contratados',
        descricao: 'O que a sua empresa usa no Lifera e o que mais está disponível',
      ),
      const SizedBox(height: LfMedidas.e14),
      LfHeroi(
        cor: LfCores.primaria,
        icone: Icons.widgets_outlined,
        etiqueta: s.empresa.nome,
        titulo: '$contratados de ${vendidos.length} módulos contratados',
        texto: 'Cada módulo é contratado separadamente, conforme a necessidade da empresa.',
        rodape: Wrap(spacing: 8, runSpacing: 6, children: [
          for (final p in [Produto.intranet, Produto.pontoAgil, Produto.recrutamento])
            Builder(builder: (context) {
              final todos = vendidos.where((m) => m.produto == p);
              final n = todos.where((m) => Acesso.contratado(m, s.empresa)).length;
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: LfCores.sobreCapaFaixa,
                  borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta),
                ),
                child: Text(
                  '${p.rotulo}: $n de ${todos.length}',
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Colors.white),
                ),
              );
            }),
        ]),
        acao: LfBotao.claro(
          rotulo: 'Falar com vendas',
          icone: Icons.support_agent_outlined,
          aoTocar: () => lfAviso(context, 'Pedido enviado para o comercial'),
        ),
      ),
      if (vendidos.any((m) => m.produto == Produto.intranet)) ...[
        LfTituloGrupo('Intranet', n: vendidos.where((m) => m.produto == Produto.intranet).length, topo: 22),
        LayoutBuilder(builder: (context, c) {
          final colunas = c.maxWidth >= 1100
              ? 4
              : c.maxWidth >= 760
                  ? 3
                  : c.maxWidth >= 480
                      ? 2
                      : 1;
          final largura = (c.maxWidth - 12 * (colunas - 1)) / colunas;
          return Wrap(spacing: 12, runSpacing: 12, children: [
            for (final m in vendidos.where((m) => m.produto == Produto.intranet))
              SizedBox(
                width: largura,
                child: _CartaoModulo(m: m, contratado: Acesso.contratado(m, s.empresa)),
              ),
          ]);
        }),
      ],
      for (final p in [Produto.pontoAgil, Produto.recrutamento])
        for (final g in GrupoMenu.values)
          if (vendidos.any((m) => m.produto == p && m.grupo == g)) ...[
            LfTituloGrupo(
              '${p.rotulo} · ${g.rotulo}',
              n: vendidos.where((m) => m.produto == p && m.grupo == g).length,
              topo: 22,
            ),
            LayoutBuilder(builder: (context, c) {
              final colunas = c.maxWidth >= 1100
                  ? 4
                  : c.maxWidth >= 760
                      ? 3
                      : c.maxWidth >= 480
                          ? 2
                          : 1;
              final largura = (c.maxWidth - 12 * (colunas - 1)) / colunas;
              return Wrap(spacing: 12, runSpacing: 12, children: [
                for (final m in vendidos.where((m) => m.produto == p && m.grupo == g))
                  SizedBox(
                    width: largura,
                    child: _CartaoModulo(m: m, contratado: Acesso.contratado(m, s.empresa)),
                  ),
              ]);
            }),
          ],
    ]);
  }
}

class _CartaoModulo extends StatelessWidget {
  const _CartaoModulo({required this.m, required this.contratado});
  final Modulo m;
  final bool contratado;

  @override
  Widget build(BuildContext context) {
    final corpo = Container(
      height: 142,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: contratado ? LfCores.superficie : LfCores.superficie2,
        borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
        border: Border.all(color: LfCores.borda),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: contratado ? LfCores.primaria50 : LfCores.regra,
              borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
            ),
            child: Icon(
              contratado ? m.icone : Icons.lock_outline,
              size: 18,
              color: contratado ? LfCores.primaria : LfCores.texto2,
            ),
          ),
          const Spacer(),
          if (contratado)
            const LfSelo(icone: Icons.check, texto: 'Contratado', cor: LfCores.okTexto, fundo: LfCores.secundaria50)
          else
            const LfSelo(texto: 'Disponível'),
        ]),
        const SizedBox(height: 10),
        Text(m.rotulo, style: LfTexto.forte, maxLines: 1, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 2),
        Expanded(
          child: Text(
            m.descricao,
            style: LfTexto.rotulo,
            maxLines: contratado ? 2 : 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (!contratado)
          Text(
            'Conheça →',
            style: LfTexto.rotulo.copyWith(color: LfCores.primaria, fontWeight: FontWeight.w700),
          ),
      ]),
    );
    if (contratado) return corpo;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => context.go('/conheca/${m.slug}'),
        child: corpo,
      ),
    );
  }
}