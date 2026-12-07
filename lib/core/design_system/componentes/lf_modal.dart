import 'package:flutter/material.dart';

import '../lf_tokens.dart';
import 'lf_botao.dart';

/// Modal do Lifera: faixa colorida, largura 480, canto 8, corpo + rodapé.
/// Sem X. Com [formulario], Esc e clique fora não fecham. [validar] roda antes de fechar.
Future<T?> lfAbrirModal<T>(
  BuildContext context, {
  required String titulo,
  String? subtitulo,
  required Widget corpo,
  String? rotuloAcao,
  VoidCallback? aoConfirmar,
  bool Function()? validar,
  String rotuloCancelar = 'Cancelar',
  bool perigo = false,
  bool soFechar = false,
  bool formulario = false,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: !formulario,
    barrierColor: LfCores.barreira,
    builder: (ctx) {
      final dialog = Dialog(
        backgroundColor: LfCores.superficie,
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        insetPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(LfMedidas.cantoModal)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [LfCores.primaria, LfCores.moldura2],
                  ),
                ),
                child: Semantics(
                  header: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titulo,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                      if (subtitulo != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitulo,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: LfCores.molduraTexto),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: corpo,
                ),
              ),
              const Divider(height: 1, color: LfCores.regra),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (soFechar)
                      LfBotao(rotulo: 'Entendi', aoTocar: () => Navigator.of(ctx).pop())
                    else ...[
                      LfBotao.contorno(rotulo: rotuloCancelar, aoTocar: () => Navigator.of(ctx).pop()),
                      const SizedBox(width: 8),
                      LfBotao(
                        rotulo: rotuloAcao ?? 'Confirmar',
                        variante: perigo ? LfBotaoVariante.perigo : LfBotaoVariante.primario,
                        aoTocar: () {
                          if (validar != null && !validar()) return;
                          Navigator.of(ctx).pop();
                          aoConfirmar?.call();
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      );
      if (!formulario) return dialog;
      return PopScope(canPop: false, child: dialog);
    },
  );
}

/// Aviso curto no rodapé da tela (substitui SnackBar cru).
void lfAviso(BuildContext context, String texto, {bool ok = true}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      width: 420,
      backgroundColor: LfCores.moldura,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa)),
      content: Row(
        children: [
          Icon(ok ? Icons.check_circle_outline : Icons.info_outline, size: 18, color: ok ? LfCores.itemAtivo : Colors.white),
          const SizedBox(width: 10),
          Expanded(child: Text(texto, style: const TextStyle(fontSize: 13, color: Colors.white))),
        ],
      ),
    ));
}
