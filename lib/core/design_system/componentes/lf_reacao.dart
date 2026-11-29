import 'package:flutter/material.dart';

import '../lf_tokens.dart';

/// Reação do feed (curtir / aplaudir / comentar): ícone + contagem animados.
class LfReacao extends StatelessWidget {
  const LfReacao({
    super.key,
    required this.icone,
    required this.iconeAtivo,
    required this.rotulo,
    required this.total,
    required this.ativo,
    required this.aoTocar,
  });

  final IconData icone;
  final IconData iconeAtivo;
  final String rotulo;
  final int total;
  final bool ativo;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final cor = ativo ? LfCores.primaria : LfCores.texto2;
    final dur = MediaQuery.of(context).disableAnimations ? Duration.zero : const Duration(milliseconds: 180);
    return Semantics(
      button: true,
      selected: ativo,
      label: '$rotulo, $total',
      child: InkWell(
        onTap: aoTocar,
        borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: ativo ? 1.15 : 1,
                duration: dur,
                curve: Curves.easeOutBack,
                child: Icon(ativo ? iconeAtivo : icone, size: 18, color: cor),
              ),
              const SizedBox(width: 6),
              AnimatedSwitcher(
                duration: dur,
                transitionBuilder: (w, a) => FadeTransition(opacity: a, child: w),
                child: Text(
                  '$total',
                  key: ValueKey(total),
                  style: LfTexto.rotulo.copyWith(
                    color: cor,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
