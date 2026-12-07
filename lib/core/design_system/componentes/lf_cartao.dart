import 'package:flutter/material.dart';

import '../lf_tokens.dart';

/// Cartão: canto 6, borda, fundo branco. Cabeçalho opcional (título 15/600, descrição 12, ação à direita).
class LfCartao extends StatelessWidget {
  const LfCartao({
    super.key,
    this.titulo,
    this.descricao,
    this.acao,
    this.icone,
    required this.filho,
    this.semPadding = false,
    this.destaque,
  });

  final String? titulo;
  final String? descricao;
  final Widget? acao;
  final IconData? icone;
  final Widget filho;
  final bool semPadding;

  /// Faixa superior colorida (decisão do Levi: cor em faixas e filetes é permitida).
  final Color? destaque;

  @override
  Widget build(BuildContext context) {
    final temCabecalho = titulo != null;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: LfCores.superficie,
        borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
        border: Border.all(color: LfCores.borda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (destaque != null) Container(height: 3, color: destaque),
          if (temCabecalho)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (icone != null) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Icon(icone, size: 18, color: LfCores.primaria),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(titulo!, style: LfTexto.tituloCartao),
                        if (descricao != null) ...[
                          const SizedBox(height: 2),
                          Text(descricao!, style: LfTexto.rotulo),
                        ],
                      ],
                    ),
                  ),
                  ?acao,
                ],
              ),
            ),
          Padding(
            padding: semPadding
                ? EdgeInsets.only(top: temCabecalho ? 10 : 0)
                : EdgeInsets.fromLTRB(16, temCabecalho ? 12 : 16, 16, 16),
            child: filho,
          ),
        ],
      ),
    );
  }
}

/// Indicador: canto 8, padding 12, sem filete, valor 24/700.
class LfKpi extends StatelessWidget {
  const LfKpi({super.key, required this.rotulo, required this.valor, this.cor = LfCores.primaria, this.legenda, this.aoTocar});

  final String rotulo;
  final String valor;

  /// Mantido por compatibilidade. O indicador não desenha mais filete.
  @Deprecated('Sem filete desde a C7 (2026-11-30)')
  final Color cor;
  final String? legenda;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: LfCores.superficie,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
        side: const BorderSide(color: LfCores.borda),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: aoTocar,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(rotulo, style: LfTexto.rotulo, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(valor, style: LfTexto.kpi),
                  // Linha da legenda sempre reservada, para os indicadores da grade terem a mesma altura.
                  Text(legenda ?? ' ', style: LfTexto.legenda, maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
          ),
        ),
      ),
    );
  }
}

/// Grade de indicadores: 4 colunas no desktop, 2 no celular. Espaço 12.
class LfGradeKpi extends StatelessWidget {
  const LfGradeKpi({super.key, required this.itens});

  final List<Widget> itens;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final colunas = c.maxWidth < 560 ? 2 : itens.length.clamp(1, 4);
      const gap = 12.0;
      final largura = (c.maxWidth - gap * (colunas - 1)) / colunas;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [for (final i in itens) SizedBox(width: largura, child: i)],
      );
    });
  }
}

/// Caixa branca de canto 8 (o `LfCartao` continua no canto 6).
BoxDecoration get lfCaixa => BoxDecoration(
      color: LfCores.superficie,
      borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
      border: Border.all(color: LfCores.borda),
    );
