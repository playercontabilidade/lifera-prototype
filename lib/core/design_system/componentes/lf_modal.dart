import 'package:flutter/material.dart';

import '../lf_tokens.dart';
import 'lf_botao.dart';

/// Modal do Lifera: faixa colorida, largura 480, canto 8, corpo + rodapé.
/// Sem X. Com [formulario], Esc e clique fora não fecham. [validar] roda antes de fechar.
///
/// [grande]: ocupa a tela com margem de 32 px (no celular, a tela toda, sem canto).
/// A faixa e o rodapé são os do modal de 480; o corpo fica em [Expanded], sem rolagem própria.
/// [botoes] substitui o rodapé (lista, com 8 px entre eles). Sem [botoes], o rodapé traz "Fechar".
/// No modal grande, Esc e clique fora fecham — [formulario] não trava esse fechamento.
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
  bool grande = false,
  List<Widget>? botoes,
}) {
  if (grande) {
    return _abrirModalGrande<T>(context, titulo: titulo, subtitulo: subtitulo, corpo: corpo, botoes: botoes);
  }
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

/// Variante grande: margem 32 (celular: tela toda, canto 0). O modal de 480 não passa por aqui.
Future<T?> _abrirModalGrande<T>(
  BuildContext context, {
  required String titulo,
  String? subtitulo,
  required Widget corpo,
  List<Widget>? botoes,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierColor: LfCores.barreira,
    builder: (ctx) {
      final celular = MediaQuery.sizeOf(ctx).width < LfMedidas.pontoCelular;
      final lista = botoes ?? [LfBotao.contorno(rotulo: 'Fechar', aoTocar: () => Navigator.of(ctx).pop())];
      return Dialog(
        backgroundColor: LfCores.superficie,
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        insetPadding: EdgeInsets.all(celular ? 0 : 32),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(celular ? 0 : LfMedidas.cantoModal)),
        child: SizedBox(
          width: double.infinity,
          height: double.infinity,
          child: Column(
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
              Expanded(child: corpo),
              const Divider(height: 1, color: LfCores.regra),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    for (var i = 0; i < lista.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      lista[i],
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      );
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
