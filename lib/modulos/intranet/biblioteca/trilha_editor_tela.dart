import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../core/util/formatos.dart';
import '../../../dados/modelos.dart';
import 'biblioteca_pecas.dart';

/// Editar trilha (V6): reordenar etapas (subir/descer), marcar obrigatória e prazo por etapa.
/// A nova ordem vale para todos.
class TrilhaEditorTela extends StatefulWidget {
  const TrilhaEditorTela({super.key});

  @override
  State<TrilhaEditorTela> createState() => _TrilhaEditorTelaState();
}

class _TrilhaEditorTelaState extends State<TrilhaEditorTela> {
  late final List<EtapaTrilha> _es = [...context.sessao.etapasDaTrilha()];

  void _mover(int i, int d) {
    final j = i + d;
    if (j < 0 || j >= _es.length) return;
    setState(() => _es.insert(j, _es.removeAt(i)));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    if (s.perfil != Perfil.rh && s.perfil != Perfil.admin) {
      return LfPagina(filhos: [
        LfVazio(
          titulo: 'Só RH e Admin editam a trilha',
          icone: Icons.lock_outline,
          acao: LfBotao.contorno(rotulo: 'Voltar', aoTocar: () => context.go('/biblioteca')),
        ),
      ]);
    }
    final obrig = _es.where((e) => e.obrigatoria).length;

    final principal = LfBlocoNumerado(
      numero: 1,
      titulo: 'Etapas da trilha',
      filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final (i, e) in _es.indexed) ...[
          if (i > 0) const LfRegra(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: LayoutBuilder(builder: (context, c) {
              final largo = c.maxWidth >= 620;
              final cont = s.conteudo(e.conteudoId);
              final nome = Row(children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: LfCores.primaria50, shape: BoxShape.circle),
                  child: Text('${i + 1}', style: LfTexto.forte.copyWith(color: LfCores.primaria)),
                ),
                const SizedBox(width: 10),
                Icon(cont?.tipo.iconeTipo ?? Icons.help_outline, size: 18, color: LfCores.texto2),
                const SizedBox(width: 8),
                Expanded(child: Text(cont?.titulo ?? e.conteudoId, style: LfTexto.corpo2.copyWith(fontWeight: FontWeight.w600), maxLines: 2, overflow: TextOverflow.ellipsis)),
              ]);
              final prazo = LfSelecao<int>(
                valor: e.prazoDias,
                opcoes: prazosBiblioteca.contains(e.prazoDias) ? prazosBiblioteca : ([...prazosBiblioteca, e.prazoDias]..sort()),
                rotuloDe: (d) => 'até ${prazoDiasRotulo(d)}',
                largura: 130,
                compacto: true,
                aoMudar: (v) => setState(() => _es[i] = e.copiaCom(prazoDias: v)),
              );
              final obr = Row(mainAxisSize: MainAxisSize.min, children: [
                SizedBox(width: 56, height: 24, child: FittedBox(child: Switch(value: e.obrigatoria, onChanged: (v) => setState(() => _es[i] = e.copiaCom(obrigatoria: v))))),
                Text('Obrigatória', style: LfTexto.legenda),
              ]);
              final acoes = [
                LfBotaoIcone(icone: Icons.arrow_upward, dica: 'Subir', aoTocar: () => _mover(i, -1)),
                LfBotaoIcone(icone: Icons.arrow_downward, dica: 'Descer', aoTocar: () => _mover(i, 1)),
              ];
              if (largo) {
                return Row(children: [Expanded(child: nome), const SizedBox(width: 10), prazo, const SizedBox(width: 10), obr, ...acoes]);
              }
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                nome,
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [prazo, obr, ...acoes]),
              ]);
            }),
          ),
        ],
      ]),
    );

    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LfCartao(
        titulo: 'Resumo da trilha',
        icone: Icons.route_outlined,
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final e in [('Etapas', '${_es.length}'), ('Obrigatórias', '$obrig'), ('Opcionais', '${_es.length - obrig}')])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [Expanded(child: Text(e.$1, style: LfTexto.rotulo)), Text(e.$2, style: LfTexto.forte)]),
            ),
        ]),
      ),
      const SizedBox(height: 16),
      const BibliotecaNota(texto: 'A nova ordem vale para todos. Quem já concluiu uma etapa não perde o que fez.'),
      const SizedBox(height: 16),
      Row(children: [
        Expanded(child: LfBotao.contorno(rotulo: 'Cancelar', expandir: true, aoTocar: () => context.go('/biblioteca'))),
        const SizedBox(width: 8),
        Expanded(
          child: LfBotao(
            rotulo: 'Salvar trilha',
            icone: Icons.check,
            expandir: true,
            aoTocar: () {
              if (s.editarTrilha(_es)) {
                lfAviso(context, 'Trilha salva. A nova ordem vale para todos');
                context.go('/biblioteca');
              } else {
                lfAviso(context, 'Não foi possível salvar a trilha', ok: false);
              }
            },
          ),
        ),
      ]),
    ]);

    return LfPagina(filhos: [
      BibliotecaTrilha(folha: 'Editar trilha', voltar: () => context.go('/biblioteca')),
      const SizedBox(height: 10),
      LfCabecalhoTela(titulo: 'Trilha de integração', descricao: 'Ordem, prazo e obrigatoriedade de cada etapa · ${Fmt.plural(_es.length, 'etapa', 'etapas')}'),
      const SizedBox(height: LfMedidas.e14),
      LfLayoutLateral(principal: principal, lateral: lateral, larguraLateral: 380),
    ]);
  }
}
