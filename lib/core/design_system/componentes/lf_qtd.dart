import 'package:flutter/material.dart';

import '../lf_tokens.dart';

/// Contador de pendências do menu (padrão do Impostograma, C9).
/// Fundo `erro` e número branco; no item ativo inverte. Acima de 99 mostra "99+".
class LfQtd extends StatelessWidget {
  const LfQtd({super.key, required this.qtd, this.ativo = false, this.compacto = false});

  final int qtd;
  final bool ativo;

  /// Menu recolhido e barra do celular: 16 de altura.
  final bool compacto;

  static String texto(int qtd) => qtd > 99 ? '99+' : '$qtd';

  @override
  Widget build(BuildContext context) {
    final lado = compacto ? 16.0 : 20.0;
    return ExcludeSemantics(
      child: Container(
        height: lado,
        constraints: BoxConstraints(minWidth: lado),
        padding: EdgeInsets.symmetric(horizontal: compacto ? 4 : 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: ativo ? Colors.white : LfCores.erro,
          borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta),
        ),
        child: Text(
          texto(qtd),
          style: TextStyle(
            fontSize: compacto ? 10 : 11.5,
            fontWeight: FontWeight.w600,
            height: 1,
            color: ativo ? LfCores.erroTexto : Colors.white,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
