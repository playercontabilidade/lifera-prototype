import 'package:flutter/material.dart';

import '../lf_tokens.dart';
import 'lf_botao.dart';

/// Cabeçalho de tela: título 20/600, descrição 13, ações à direita (empilha no celular).
class LfCabecalhoTela extends StatelessWidget {
  const LfCabecalhoTela({super.key, required this.titulo, this.descricao, this.acoes = const [], this.voltar});

  final String titulo;
  final String? descricao;
  final List<Widget> acoes;
  final VoidCallback? voltar;

  @override
  Widget build(BuildContext context) {
    final textos = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titulo, style: LfTexto.tituloTela),
        if (descricao != null) ...[
          const SizedBox(height: 4),
          Text(descricao!, style: LfTexto.corpo2),
        ],
      ],
    );
    return LayoutBuilder(builder: (context, c) {
      final estreito = c.maxWidth < 640;
      final titulo = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (voltar != null) ...[
            LfBotaoIcone(icone: Icons.arrow_back, dica: 'Voltar', aoTocar: voltar),
            const SizedBox(width: 4),
          ],
          Expanded(child: textos),
        ],
      );
      if (acoes.isEmpty) return titulo;
      if (estreito) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [titulo, const SizedBox(height: 12), Wrap(spacing: 8, runSpacing: 8, children: acoes)],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: titulo),
          const SizedBox(width: 16),
          Wrap(spacing: 8, children: acoes),
        ],
      );
    });
  }
}

/// Estado vazio: ícone 32, título 15/600, texto 13, ação opcional.
class LfVazio extends StatelessWidget {
  const LfVazio({super.key, required this.titulo, this.texto, this.icone = Icons.inbox_outlined, this.acao});

  final String titulo;
  final String? texto;
  final IconData icone;
  final Widget? acao;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, size: 32, color: LfCores.textoFraco),
          const SizedBox(height: 10),
          Text(titulo, style: LfTexto.tituloCartao, textAlign: TextAlign.center),
          if (texto != null) ...[
            const SizedBox(height: 4),
            Text(texto!, style: LfTexto.corpo2, textAlign: TextAlign.center),
          ],
          if (acao != null) ...[const SizedBox(height: 14), acao!],
        ],
      ),
    );
  }
}

/// Área de conteúdo da tela: rolagem, padding responsivo, largura máxima 1280.
class LfPagina extends StatelessWidget {
  const LfPagina({super.key, required this.filhos});

  final List<Widget> filhos;

  @override
  Widget build(BuildContext context) {
    final largura = MediaQuery.sizeOf(context).width;
    final pad = largura < LfMedidas.pontoCelular
        ? LfMedidas.e16
        : largura < LfMedidas.pontoDesktop
            ? LfMedidas.e20
            : LfMedidas.e24;
    return SingleChildScrollView(
      padding: EdgeInsets.all(pad),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: LfMedidas.conteudoMax),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: filhos),
        ),
      ),
    );
  }
}

/// Linha separadora fina (regra).
class LfRegra extends StatelessWidget {
  const LfRegra({super.key});

  @override
  Widget build(BuildContext context) => const Divider(height: 1, thickness: 1, color: LfCores.regra);
}
