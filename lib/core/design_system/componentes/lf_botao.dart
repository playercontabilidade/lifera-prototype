import 'package:flutter/material.dart';

import '../lf_tokens.dart';

enum LfBotaoVariante { primario, contorno, fantasma, perigo, claro }

/// Botão do Lifera. Altura 36 (pequeno 32), canto 6, padding horizontal 14.
class LfBotao extends StatefulWidget {
  const LfBotao({
    super.key,
    required this.rotulo,
    required this.aoTocar,
    this.variante = LfBotaoVariante.primario,
    this.icone,
    this.iconeDireita = false,
    this.pequeno = false,
    this.expandir = false,
  });

  const LfBotao.contorno({
    super.key,
    required this.rotulo,
    required this.aoTocar,
    this.icone,
    this.iconeDireita = false,
    this.pequeno = false,
    this.expandir = false,
  }) : variante = LfBotaoVariante.contorno;

  const LfBotao.fantasma({
    super.key,
    required this.rotulo,
    required this.aoTocar,
    this.icone,
    this.iconeDireita = false,
    this.pequeno = false,
    this.expandir = false,
  }) : variante = LfBotaoVariante.fantasma;

  const LfBotao.claro({
    super.key,
    required this.rotulo,
    required this.aoTocar,
    this.icone,
    this.iconeDireita = false,
    this.pequeno = false,
    this.expandir = false,
  }) : variante = LfBotaoVariante.claro;

  final String rotulo;
  final VoidCallback? aoTocar;
  final LfBotaoVariante variante;
  final IconData? icone;
  final bool iconeDireita;
  final bool pequeno;
  final bool expandir;

  @override
  State<LfBotao> createState() => _LfBotaoState();
}

class _LfBotaoState extends State<LfBotao> {
  bool _sobre = false;

  @override
  Widget build(BuildContext context) {
    final ativo = widget.aoTocar != null;
    final (fundo, fundoSobre, textoCor, borda) = switch (widget.variante) {
      LfBotaoVariante.primario => (LfCores.primaria, LfCores.primariaForte, Colors.white, Colors.transparent),
      LfBotaoVariante.contorno => (LfCores.superficie, LfCores.superficie2, LfCores.texto, LfCores.borda),
      LfBotaoVariante.fantasma => (Colors.transparent, LfCores.primaria50, LfCores.primaria, Colors.transparent),
      LfBotaoVariante.perigo => (LfCores.erro, LfCores.erroTexto, Colors.white, Colors.transparent),
      LfBotaoVariante.claro => (Colors.white, LfCores.superficie2, LfCores.moldura, Colors.transparent),
    };
    final iconeW = widget.icone == null
        ? const <Widget>[]
        : <Widget>[
            Icon(widget.icone, size: 16, color: textoCor),
            const SizedBox(width: 8),
          ];
    final conteudo = Row(
      mainAxisSize: widget.expandir ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (!widget.iconeDireita) ...iconeW,
        Flexible(
          child: Text(
            widget.rotulo,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: widget.pequeno ? 13 : 14, fontWeight: FontWeight.w600, color: textoCor),
          ),
        ),
        if (widget.iconeDireita) ...iconeW.reversed,
      ],
    );
    final dur = MediaQuery.of(context).disableAnimations ? Duration.zero : const Duration(milliseconds: 120);
    return Opacity(
      opacity: ativo ? 1 : 0.5,
      child: MouseRegion(
        cursor: ativo ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onEnter: (_) => setState(() => _sobre = true),
        onExit: (_) => setState(() => _sobre = false),
        child: Semantics(
          button: true,
          enabled: ativo,
          label: widget.rotulo,
          child: GestureDetector(
            onTap: widget.aoTocar,
            child: AnimatedContainer(
              duration: dur,
              height: widget.pequeno ? LfMedidas.botaoPequeno : LfMedidas.botao,
              padding: EdgeInsets.symmetric(horizontal: widget.pequeno ? 12 : 14),
              decoration: BoxDecoration(
                color: _sobre && ativo ? fundoSobre : fundo,
                borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
                border: Border.all(color: borda),
              ),
              child: conteudo,
            ),
          ),
        ),
      ),
    );
  }
}

/// Botão só com ícone (32 x 32), com dica obrigatória.
class LfBotaoIcone extends StatelessWidget {
  const LfBotaoIcone({super.key, required this.icone, required this.dica, required this.aoTocar, this.cor, this.selo});

  final IconData icone;
  final String dica;
  final VoidCallback? aoTocar;
  final Color? cor;
  final int? selo;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: dica,
      child: Semantics(
        button: true,
        label: dica,
        child: InkWell(
          onTap: aoTocar,
          borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
          child: SizedBox(
            width: 36,
            height: 36,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(icone, size: 20, color: cor ?? LfCores.texto2),
                if (selo != null && selo! > 0)
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 16),
                      height: 16,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: LfCores.secundaria, borderRadius: BorderRadius.circular(8)),
                      child: Text('$selo', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
