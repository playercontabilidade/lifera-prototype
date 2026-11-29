import 'package:flutter/material.dart';

import '../lf_tokens.dart';

/// Uma aba de [LfAbas]: valor tipado, rótulo e contagem opcional.
class LfAba<T> {
  const LfAba(this.valor, this.rotulo, {this.contagem});

  final T valor;
  final String rotulo;
  final int? contagem;
}

/// Abas em linha: uma vista ativa (texto + traço), com slot opcional à direita.
/// Chip ([LfFiltroChip]) continua para filtro que soma; aba é escolha exclusiva.
class LfAbas<T> extends StatelessWidget {
  const LfAbas({
    super.key,
    required this.abas,
    required this.selecionada,
    required this.aoTrocar,
    this.direita,
  });

  final List<LfAba<T>> abas;
  final T selecionada;
  final ValueChanged<T> aoTrocar;
  final Widget? direita;

  @override
  Widget build(BuildContext context) {
    final linha = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: [
        for (var i = 0; i < abas.length; i++) ...[
          if (i > 0) const SizedBox(width: 24),
          _LfAbaItem(
            rotulo: abas[i].rotulo,
            contagem: abas[i].contagem,
            ativa: abas[i].valor == selecionada,
            aoTocar: () => aoTrocar(abas[i].valor),
          ),
        ],
      ]),
    );
    const regra = BoxDecoration(border: Border(bottom: BorderSide(color: LfCores.borda)));
    return LayoutBuilder(builder: (context, c) {
      if (c.maxWidth < 640) {
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(decoration: regra, child: linha),
          if (direita != null) Padding(padding: const EdgeInsets.only(top: 10), child: direita),
        ]);
      }
      return Container(
        decoration: regra,
        // Centro do slot = centro dos rótulos; o slot deve ter até 32 px de altura.
        child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Expanded(child: linha),
          if (direita != null) ...[
            const SizedBox(width: 16),
            direita!,
          ],
        ]),
      );
    });
  }
}

class _LfAbaItem extends StatefulWidget {
  const _LfAbaItem({
    required this.rotulo,
    required this.contagem,
    required this.ativa,
    required this.aoTocar,
  });

  final String rotulo;
  final int? contagem;
  final bool ativa;
  final VoidCallback aoTocar;

  @override
  State<_LfAbaItem> createState() => _LfAbaItemState();
}

class _LfAbaItemState extends State<_LfAbaItem> {
  bool _sobre = false;

  @override
  Widget build(BuildContext context) {
    final cor = widget.ativa || _sobre ? LfCores.texto : LfCores.texto2;
    final dur = MediaQuery.of(context).disableAnimations ? Duration.zero : const Duration(milliseconds: 150);
    final label = widget.contagem == null ? widget.rotulo : '${widget.rotulo}, ${widget.contagem}';
    return Semantics(
      button: true,
      selected: widget.ativa,
      label: label,
      container: true,
      onTap: widget.aoTocar,
      child: ExcludeSemantics(
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _sobre = true),
          onExit: (_) => setState(() => _sobre = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.aoTocar,
            child: AnimatedContainer(
              duration: dur,
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: widget.ativa
                        ? LfCores.primaria
                        : (_sobre ? LfCores.bordaForte : Colors.transparent),
                    width: 2,
                  ),
                ),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(
                  widget.rotulo,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: widget.ativa ? FontWeight.w600 : FontWeight.w500,
                    color: cor,
                  ),
                ),
                if (widget.contagem != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    '${widget.contagem}',
                    style: LfTexto.rotulo.copyWith(
                      color: widget.ativa ? LfCores.primaria : LfCores.texto2,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
