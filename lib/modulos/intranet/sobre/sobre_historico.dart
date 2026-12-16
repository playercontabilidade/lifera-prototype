import 'package:flutter/material.dart';

import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../core/util/formatos.dart';

/// Histórico de alterações da página Sobre e "Desfazer última publicação" (V8).
class SobreHistorico extends StatelessWidget {
  const SobreHistorico({super.key, required this.aoVoltar});

  final VoidCallback aoVoltar;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final itens = s.historicoSobre();
    final pode = s.podeDesfazerSobre;

    final principal = LfBlocoNumerado(
      numero: 1,
      titulo: 'Alterações publicadas',
      filho: Column(children: [
        for (final (i, e) in itens.indexed) ...[
          if (i > 0) const LfRegra(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(children: [
              const Icon(Icons.edit_note, color: LfCores.primaria),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(e.resumo, style: LfTexto.forte),
                  Text('${Fmt.diaMes(e.em)} · ${Fmt.hora(e.em)} · ${e.por}', style: LfTexto.rotulo),
                ]),
              ),
              if (i == 0) const LfSelo(texto: 'Publicada agora'),
            ]),
          ),
        ],
      ]),
    );

    final lateral = LfCartao(
      titulo: 'Desfazer a última publicação',
      descricao: pode ? 'Volta para a versão de ${Fmt.diaMes(itens[1].em)}' : 'Nada para desfazer ainda',
      icone: Icons.undo,
      destaque: pode ? LfCores.aviso : null,
      filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        LfBotao.contorno(
          rotulo: 'Desfazer publicação',
          icone: Icons.undo,
          expandir: true,
          aoTocar: !pode
              ? null
              : () => lfAbrirModal<void>(
                    context,
                    titulo: 'Desfazer a última publicação?',
                    subtitulo: 'A página volta para a versão de ${Fmt.diaMes(itens[1].em)}. O que foi desfeito fica registrado no histórico.',
                    rotuloAcao: 'Desfazer publicação',
                    perigo: true,
                    corpo: Text('Os colaboradores passam a ver a versão anterior na hora.', style: LfTexto.corpo2),
                    aoConfirmar: () {
                      final ok = s.desfazerPublicacaoSobre();
                      lfAviso(context, ok ? 'Publicação desfeita' : 'Não há publicação para desfazer', ok: ok);
                      if (ok) aoVoltar();
                    },
                  ),
        ),
        if (!pode) ...[
          const SizedBox(height: 8),
          Text('Só dá para desfazer o que foi publicado por aqui.', style: LfTexto.legenda),
        ],
      ]),
    );

    return LfPagina(filhos: [
      InkWell(
        onTap: aoVoltar,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.arrow_back, size: 16, color: LfCores.primaria),
          const SizedBox(width: 6),
          Text('Sobre a empresa', style: LfTexto.forte.copyWith(color: LfCores.primaria)),
          const Icon(Icons.chevron_right, size: 16, color: LfCores.textoFraco),
          Text('Histórico', style: LfTexto.rotulo),
        ]),
      ),
      const SizedBox(height: 10),
      const LfCabecalhoTela(titulo: 'Histórico de alterações', descricao: 'Quem mudou a página e quando'),
      const SizedBox(height: LfMedidas.e14),
      LfLayoutLateral(principal: principal, lateral: lateral, larguraLateral: 380),
    ]);
  }
}
