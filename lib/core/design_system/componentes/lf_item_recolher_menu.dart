import 'package:flutter/material.dart';

import '../lf_tokens.dart';

/// Primeiro item do menu: "Recolher menu". O mesmo desenho de um item
/// (altura [LfMedidas.itemMenu], canto 6, fundo [LfCores.primaria50] só no hover, sem borda).
/// Recolhido, só o ícone `menu`, centralizado, com a dica "Abrir menu".
/// [aoTocar] nulo: o item aparece e não faz nada (menu já recolhido pela largura).
class LfItemRecolherMenu extends StatefulWidget {
  const LfItemRecolherMenu({super.key, required this.recolhido, required this.aoTocar});

  final bool recolhido;
  final VoidCallback? aoTocar;

  @override
  State<LfItemRecolherMenu> createState() => _LfItemRecolherMenuState();
}

class _LfItemRecolherMenuState extends State<LfItemRecolherMenu> {
  bool _sobre = false;

  @override
  Widget build(BuildContext context) {
    final rotulo = widget.recolhido ? 'Abrir menu' : 'Recolher menu';
    final item = MouseRegion(
      cursor: widget.aoTocar == null ? SystemMouseCursors.basic : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _sobre = true),
      onExit: (_) => setState(() => _sobre = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.aoTocar,
        child: Container(
          height: LfMedidas.itemMenu,
          padding: EdgeInsets.symmetric(horizontal: widget.recolhido ? 0 : 10),
          alignment: widget.recolhido ? Alignment.center : Alignment.centerLeft,
          decoration: BoxDecoration(
            color: _sobre && widget.aoTocar != null ? LfCores.primaria50 : Colors.transparent,
            borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
          ),
          child: Row(
            mainAxisAlignment: widget.recolhido ? MainAxisAlignment.center : MainAxisAlignment.start,
            children: [
              Icon(widget.recolhido ? Icons.menu : Icons.menu_open, size: 18, color: LfCores.texto2),
              if (!widget.recolhido) ...[
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    rotulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: LfCores.texto2),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    return Semantics(
      button: true,
      label: rotulo,
      excludeSemantics: true,
      child: widget.recolhido ? Tooltip(message: rotulo, child: item) : item,
    );
  }
}
