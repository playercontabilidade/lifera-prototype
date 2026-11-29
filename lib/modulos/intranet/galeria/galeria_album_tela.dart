import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../dados/exemplos.dart';
import '../../../dados/modelos.dart';
import '../inicio/foto_exemplo.dart';

class GaleriaAlbumTela extends StatelessWidget {
  const GaleriaAlbumTela({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final gestao = s.perfil == Perfil.rh || s.perfil == Perfil.admin;
    final albuns = Exemplos.albuns(s.empresa);
    Album? a;
    for (final x in albuns) {
      if (x.id == id) {
        a = x;
        break;
      }
    }
    if (a == null) {
      return LfPagina(filhos: [
        LfVazio(titulo: 'Álbum não encontrado', icone: Icons.photo_library_outlined, acao: LfBotao.contorno(rotulo: 'Voltar à Galeria', aoTocar: () => context.go('/galeria'))),
      ]);
    }
    final album = a;
    final autor = s.pessoa(album.autorId)?.nome ?? 'Colaborador';
    Evento? evento;
    if (album.eventoId != null) {
      for (final e in Exemplos.eventos()) {
        if (e.id == album.eventoId) {
          evento = e;
          break;
        }
      }
    }

    final grade = LayoutBuilder(builder: (context, c) {
      final colunas = c.maxWidth >= 760 ? 4 : c.maxWidth >= 480 ? 3 : 2;
      final lado = (c.maxWidth - 8 * (colunas - 1)) / colunas;
      return Wrap(spacing: 8, runSpacing: 8, children: [
        for (var i = 0; i < album.fotos.length; i++)
          SizedBox(
            width: lado,
            height: lado,
            child: Semantics(
              label: album.fotos[i].legenda,
              button: true,
              child: MouseRegion(
                cursor: SystemMouseCursors.zoomIn,
                child: GestureDetector(
                  onTap: () => lfAbrirVisualizador(context, album.fotos, i, autor: autor),
                  child: ClipRRect(borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa), child: FotoExemploImagem(foto: album.fotos[i])),
                ),
              ),
            ),
          ),
      ]);
    });

    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LfCartao(
        titulo: 'Sobre o álbum',
        icone: Icons.photo_library_outlined,
        filho: Column(children: [
          LfLinhaDado(icone: Icons.event_outlined, rotulo: 'Quando', valor: album.quando),
          if (evento != null) ...[
            const LfRegra(),
            LfLinhaDado(icone: Icons.celebration_outlined, rotulo: 'Evento da Agenda', valor: evento.titulo),
          ],
          const LfRegra(),
          LfLinhaDado(icone: Icons.photo_camera_outlined, rotulo: 'Fotos de', valor: autor),
          const LfRegra(),
          LfLinhaDado(icone: Icons.collections_outlined, rotulo: 'Total', valor: '${album.fotos.length} fotos'),
        ]),
      ),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: LfCores.primaria50, borderRadius: BorderRadius.circular(LfMedidas.cantoKpi)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Levar para o mural', style: LfTexto.forte),
          const SizedBox(height: 2),
          Text('Publica as 4 melhores fotos no Início, com link para o álbum.', style: LfTexto.rotulo),
          const SizedBox(height: 10),
          LfBotao(rotulo: 'Postar no mural', icone: Icons.dynamic_feed_outlined, expandir: true, aoTocar: () => lfAviso(context, 'Postado no mural')),
        ]),
      ),
      if (gestao) ...[
        const SizedBox(height: 16),
        LfCartao(
          titulo: 'Aguardando aprovação',
          descricao: 'Fotos enviadas por colaboradores',
          icone: Icons.pending_actions_outlined,
          destaque: LfCores.aviso,
          filho: Row(children: [
            for (final f in album.fotos.take(3)) ...[
              SizedBox(
                width: 56,
                height: 56,
                child: ClipRRect(borderRadius: BorderRadius.circular(6), child: FotoExemploImagem(foto: f)),
              ),
              const SizedBox(width: 6),
            ],
            const Spacer(),
            LfBotao.contorno(rotulo: 'Revisar 3', pequeno: true, aoTocar: () => lfAviso(context, 'Fila de aprovação em breve', ok: false)),
          ]),
        ),
      ] else ...[
        const SizedBox(height: 14),
        Text('As fotos que você enviar passam pelo RH antes de aparecer na Galeria.', style: LfTexto.legenda),
      ],
    ]);

    return LfPagina(filhos: [
      InkWell(
        onTap: () => context.go('/galeria'),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.arrow_back, size: 16, color: LfCores.primaria),
          const SizedBox(width: 6),
          Text('Galeria', style: LfTexto.forte.copyWith(color: LfCores.primaria)),
          const Icon(Icons.chevron_right, size: 16, color: LfCores.textoFraco),
          Text(album.categoria, style: LfTexto.rotulo),
        ]),
      ),
      const SizedBox(height: LfMedidas.e14),
      LfHeroi(
        cor: LfCores.moldura2,
        icone: Icons.photo_library_outlined,
        etiqueta: '${album.categoria} · ${album.quando}',
        titulo: album.titulo,
        texto: '${album.fotos.length} fotos · toque numa foto para ver em tela cheia',
        acao: gestao ? LfBotao.claro(rotulo: 'Adicionar fotos', icone: Icons.add_photo_alternate_outlined, aoTocar: () => lfAviso(context, 'Upload em breve', ok: false)) : null,
      ),
      const SizedBox(height: LfMedidas.e16),
      LfLayoutLateral(principal: grade, lateral: lateral, larguraLateral: 380),
    ]);
  }
}