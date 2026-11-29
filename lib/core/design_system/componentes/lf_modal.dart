import 'package:flutter/material.dart';

import '../lf_tokens.dart';
import 'lf_botao.dart';

/// Modal do Lifera: largura 480, canto 8, cabeçalho + corpo + rodapé (Cancelar contorno, ação primária).
Future<T?> lfAbrirModal<T>(
  BuildContext context, {
  required String titulo,
  required Widget corpo,
  String? rotuloAcao,
  VoidCallback? aoConfirmar,
  String rotuloCancelar = 'Cancelar',
  bool perigo = false,
  bool soFechar = false,
}) {
  return showDialog<T>(
    context: context,
    barrierColor: LfCores.barreira,
    builder: (ctx) => Dialog(
      backgroundColor: LfCores.superficie,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(LfMedidas.cantoModal)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 8, 8),
              child: Row(
                children: [
                  Expanded(child: Text(titulo, style: LfTexto.tituloCartao.copyWith(fontSize: 16))),
                  LfBotaoIcone(icone: Icons.close, dica: 'Fechar', aoTocar: () => Navigator.of(ctx).pop()),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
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
    ),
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
