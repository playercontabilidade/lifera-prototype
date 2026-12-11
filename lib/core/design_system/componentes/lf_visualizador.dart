import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../dados/modelos.dart';
import '../../../modulos/intranet/inicio/foto_exemplo.dart';
import '../lf_tokens.dart';

/// Visualizador em tela cheia (F10): fundo escuro, foto 4:3, setas, miniaturas; Esc e setas do teclado.
/// [marcadosPorIndice]: nomes das pessoas marcadas em cada foto (V4).
Future<void> lfAbrirVisualizador(
  BuildContext context,
  List<FotoExemplo> fotos,
  int inicial, {
  String? autor,
  Map<int, String>? marcadosPorIndice,
}) =>
    showDialog<void>(
      context: context,
      barrierColor: LfCores.moldura.withValues(alpha: 0.95),
      builder: (_) => _LfVisualizador(
        fotos: fotos,
        inicial: inicial,
        autor: autor,
        marcadosPorIndice: marcadosPorIndice,
      ),
    );

class _LfVisualizador extends StatefulWidget {
  const _LfVisualizador({required this.fotos, required this.inicial, this.autor, this.marcadosPorIndice});
  final List<FotoExemplo> fotos;
  final int inicial;
  final String? autor;
  final Map<int, String>? marcadosPorIndice;

  @override
  State<_LfVisualizador> createState() => _LfVisualizadorState();
}

class _LfVisualizadorState extends State<_LfVisualizador> {
  late int _i = widget.inicial;

  void _ir(int d) => setState(() => _i = (_i + d).clamp(0, widget.fotos.length - 1));

  @override
  Widget build(BuildContext context) {
    final f = widget.fotos[_i];
    final estreito = MediaQuery.sizeOf(context).width < 640;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _ir(-1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => _ir(1),
        const SingleActivator(LogicalKeyboardKey.escape): () => Navigator.of(context).pop(),
      },
      child: Focus(
        autofocus: true,
        child: Dialog.fullscreen(
          backgroundColor: Colors.transparent,
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(f.legenda, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
                    Text(
                      '${widget.autor ?? ''}${widget.autor == null ? '' : ' · '}${_i + 1} de ${widget.fotos.length}',
                      style: const TextStyle(fontSize: 12.5, color: LfCores.sobreCapaTexto),
                    ),
                  ]),
                ),
                IconButton(
                  tooltip: 'Fechar (Esc)',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ]),
            ),
            Expanded(
              child: Row(children: [
                if (!estreito)
                  _Seta(icone: Icons.chevron_left, dica: 'Anterior', ativa: _i > 0, aoTocar: () => _ir(-1)),
                Expanded(
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 4 / 3,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
                        child: Stack(fit: StackFit.expand, children: [
                          FotoExemploImagem(foto: f, grande: true),
                          if (widget.marcadosPorIndice?[_i] != null)
                            Positioned(
                              left: 12,
                              bottom: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: LfCores.barreira,
                                  borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta),
                                ),
                                child: Text(
                                  widget.marcadosPorIndice![_i]!,
                                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                        ]),
                      ),
                    ),
                  ),
                ),
                if (!estreito)
                  _Seta(
                    icone: Icons.chevron_right,
                    dica: 'Próxima',
                    ativa: _i < widget.fotos.length - 1,
                    aoTocar: () => _ir(1),
                  ),
              ]),
            ),
            SizedBox(
              height: 84,
              child: Center(
                child: ListView.separated(
                  shrinkWrap: true,
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: widget.fotos.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, k) => GestureDetector(
                    onTap: () => setState(() => _i = k),
                    child: Container(
                      width: 72,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: k == _i ? Colors.white : Colors.transparent, width: 2),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: FotoExemploImagem(foto: widget.fotos[k]),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Seta extends StatelessWidget {
  const _Seta({required this.icone, required this.dica, required this.ativa, required this.aoTocar});
  final IconData icone;
  final String dica;
  final bool ativa;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: IconButton.filled(
          tooltip: dica,
          onPressed: ativa ? aoTocar : null,
          style: IconButton.styleFrom(
            backgroundColor: LfCores.sobreCapaFaixa,
            disabledBackgroundColor: Colors.transparent,
          ),
          icon: Icon(icone, color: ativa ? Colors.white : LfCores.sobreCapaPontoInativo, size: 30),
        ),
      );
}
