import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../dados/exemplos.dart';
import '../../../dados/modelos.dart';
import '../inicio/foto_exemplo.dart';
import 'enviar_fotos_modal.dart';

class GaleriaAlbumTela extends StatelessWidget {
  const GaleriaAlbumTela({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final gestao = s.perfil == Perfil.rh || s.perfil == Perfil.admin;
    final album = s.album(id);
    if (album == null) {
      return LfPagina(filhos: [
        LfVazio(
          titulo: 'Álbum não encontrado',
          icone: Icons.photo_library_outlined,
          acao: LfBotao.contorno(rotulo: 'Voltar à Galeria', aoTocar: () => context.go('/galeria')),
        ),
      ]);
    }

    final fotos = s.fotosVisiveis(album);
    final extras = s.fotosDoAlbum(album.id, soAprovadas: false);
    final marcadosPorIndice = <int, String>{};
    for (var i = 0; i < fotos.length; i++) {
      FotoAlbum? hit;
      for (final f in extras) {
        if (identical(f.foto, fotos[i]) || f.foto.legenda == fotos[i].legenda) {
          hit = f;
          break;
        }
      }
      if (hit != null && hit.marcadosIds.isNotEmpty) {
        final nomes = [for (final pid in hit.marcadosIds) s.pessoa(pid)?.nome ?? pid];
        marcadosPorIndice[i] = nomes.length == 1 ? nomes.first : '${nomes.first} e +${nomes.length - 1}';
      }
    }

    Evento? evento;
    if (album.eventoId != null) {
      for (final e in Exemplos.eventos()) {
        if (e.id == album.eventoId) {
          evento = e;
          break;
        }
      }
    }
    final aguardando = s.aguardandoNoAlbum(album.id);
    final alcance = s.pessoas.where(album.publico.inclui).length;

    final grade = LayoutBuilder(builder: (context, c) {
      final colunas = (c.maxWidth / 170).floor().clamp(2, 8);
      final lado = (c.maxWidth - 8 * (colunas - 1)) / colunas;
      return Wrap(spacing: 8, runSpacing: 8, children: [
        for (var i = 0; i < fotos.length; i++)
          SizedBox(
            width: lado,
            height: lado,
            child: MouseRegion(
              cursor: SystemMouseCursors.zoomIn,
              child: GestureDetector(
                onTap: () => lfAbrirVisualizador(
                  context,
                  fotos,
                  i,
                  autor: s.pessoa(album.autorId)?.nome,
                  marcadosPorIndice: marcadosPorIndice,
                ),
                child: Stack(fit: StackFit.expand, children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
                    child: FotoExemploImagem(foto: fotos[i]),
                  ),
                  if (marcadosPorIndice[i] != null)
                    Positioned(
                      left: 6,
                      bottom: 6,
                      child: LfSelo(
                        icone: Icons.sell_outlined,
                        texto: marcadosPorIndice[i]!,
                        cor: LfCores.primaria,
                        fundo: LfCores.primaria50,
                      ),
                    ),
                  if (gestao)
                    Positioned(
                      right: 4,
                      top: 4,
                      child: Row(children: [
                        _Mini(
                          icone: Icons.sell_outlined,
                          dica: 'Marcar pessoas',
                          aoTocar: () => _marcar(context, album, fotos[i], extras),
                        ),
                        const SizedBox(width: 4),
                        _Mini(
                          icone: Icons.delete_outline,
                          dica: 'Apagar foto',
                          aoTocar: () => _apagar(context, album, fotos[i], extras),
                        ),
                      ]),
                    ),
                ]),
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
          LfLinhaDado(
            icone: Icons.groups_outlined,
            rotulo: 'Quem vê',
            valor: '${album.publico.rotulo} · $alcance pessoas',
          ),
          const LfRegra(),
          LfLinhaDado(icone: Icons.collections_outlined, rotulo: 'Total', valor: '${fotos.length} fotos'),
        ]),
      ),
      const SizedBox(height: 16),
      if (gestao) ...[
        if (aguardando > 0) ...[
          LfCartao(
            titulo: 'Aguardando aprovação',
            descricao: 'Enviadas por colaboradores',
            icone: Icons.pending_actions_outlined,
            destaque: LfCores.aviso,
            filho: Row(children: [
              for (final f in s.fotosAguardando(albumId: album.id).take(3)) ...[
                SizedBox(
                  width: 48,
                  height: 48,
                  child: ClipRRect(borderRadius: BorderRadius.circular(6), child: FotoExemploImagem(foto: f.foto)),
                ),
                const SizedBox(width: 6),
              ],
              const Spacer(),
              LfBotao.contorno(rotulo: 'Revisar $aguardando', pequeno: true, aoTocar: () => context.go('/galeria/aprovar')),
            ]),
          ),
          const SizedBox(height: 16),
        ],
        LfCartao(
          titulo: 'Ações do álbum',
          icone: Icons.tune,
          filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            LfBotao.contorno(
              rotulo: 'Editar álbum',
              icone: Icons.edit_outlined,
              expandir: true,
              aoTocar: () => lfAviso(context, 'Edição do álbum em breve', ok: false),
            ),
            const SizedBox(height: 8),
            LfBotao.contorno(
              rotulo: 'Postar no mural',
              icone: Icons.dynamic_feed_outlined,
              expandir: true,
              aoTocar: () => lfAviso(context, 'Postado no mural'),
            ),
            if (album.permitirBaixar) ...[
              const SizedBox(height: 8),
              LfBotao.contorno(
                rotulo: 'Baixar todas',
                icone: Icons.download_outlined,
                expandir: true,
                aoTocar: () => lfAviso(context, 'Baixando ${fotos.length} fotos'),
              ),
            ],
            const SizedBox(height: 8),
            LfBotao(
              rotulo: 'Excluir álbum',
              icone: Icons.delete_outline,
              variante: LfBotaoVariante.perigo,
              expandir: true,
              aoTocar: () => _excluir(context, album),
            ),
          ]),
        ),
      ] else if (album.aceitarFotos)
        LfCartao(
          titulo: 'Enviar para este álbum',
          descricao: 'O RH aprova antes de aparecer',
          icone: Icons.add_photo_alternate_outlined,
          filho: LfBotao(
            rotulo: 'Enviar fotos',
            icone: Icons.add_photo_alternate_outlined,
            expandir: true,
            aoTocar: () => abrirEnviarFotos(context, albumId: album.id),
          ),
        ),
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
        texto: '${fotos.length} fotos · toque numa foto para ver em tela cheia',
        acao: LfBotao.claro(
          rotulo: 'Adicionar fotos',
          icone: Icons.add_photo_alternate_outlined,
          aoTocar: () => abrirEnviarFotos(context, albumId: album.id),
        ),
      ),
      const SizedBox(height: LfMedidas.e16),
      LfLayoutLateral(principal: grade, lateral: lateral, larguraLateral: 360),
    ]);
  }

  void _marcar(BuildContext context, Album album, FotoExemplo foto, List<FotoAlbum> extras) {
    final s = context.sessao;
    FotoAlbum? fa;
    for (final f in extras) {
      if (identical(f.foto, foto) || f.foto.legenda == foto.legenda) {
        fa = f;
        break;
      }
    }
    if (fa == null) {
      // Cria registro aprovado a partir da foto base para poder marcar.
      s.enviarFotos(albumId: album.id, fotos: [foto], legenda: foto.legenda);
      fa = s.fotosDoAlbum(album.id, soAprovadas: false).lastWhere((f) => f.foto.legenda == foto.legenda);
    }
    final alvo = fa;
    final escolhidos = List<String>.from(alvo.marcadosIds);
    String sel = 'Marcar uma pessoa';
    final nomes = ['Marcar uma pessoa', ...s.pessoas.map((p) => p.nome)];

    lfAbrirModal<void>(
      context,
      titulo: 'Marcar pessoas',
      subtitulo: 'Quem aparece nesta foto',
      rotuloAcao: 'Salvar',
      formulario: true,
      corpo: StatefulBuilder(builder: (context, setModal) {
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          LfSelecao<String>(
            rotulo: 'Pessoa',
            valor: sel,
            opcoes: nomes,
            rotuloDe: (x) => x,
            aoMudar: (v) => setModal(() {
              if (v != nomes.first) {
                final p = s.pessoas.firstWhere((x) => x.nome == v);
                if (!escolhidos.contains(p.id)) escolhidos.add(p.id);
              }
              sel = nomes.first;
            }),
          ),
          if (escolhidos.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final id in escolhidos)
                LfFiltroChip(
                  rotulo: s.pessoa(id)?.nome ?? id,
                  ativo: true,
                  aoTocar: () => setModal(() => escolhidos.remove(id)),
                ),
            ]),
          ],
        ]);
      }),
      aoConfirmar: () {
        s.marcarPessoas(alvo.id, escolhidos);
        lfAviso(context, 'Pessoas marcadas');
      },
    );
  }

  void _apagar(BuildContext context, Album album, FotoExemplo foto, List<FotoAlbum> extras) {
    FotoAlbum? fa;
    for (final f in extras) {
      if (identical(f.foto, foto) || f.foto.legenda == foto.legenda) {
        fa = f;
        break;
      }
    }
    lfAbrirModal<void>(
      context,
      titulo: 'Apagar foto',
      rotuloAcao: 'Apagar foto',
      perigo: true,
      corpo: Text(
        'Apagar esta foto do álbum "${album.titulo}"? Ela some para todos e não dá para desfazer.',
        style: LfTexto.corpo2,
      ),
      aoConfirmar: () {
        if (fa != null) {
          context.sessao.apagarFoto(fa.id);
        }
        lfAviso(context, 'Foto apagada');
      },
    );
  }

  void _excluir(BuildContext context, Album album) {
    lfAbrirModal<void>(
      context,
      titulo: 'Excluir álbum',
      rotuloAcao: 'Excluir álbum',
      perigo: true,
      corpo: Text(
        'Excluir o álbum "${album.titulo}" e as fotos? Some para todos e não dá para desfazer.',
        style: LfTexto.corpo2,
      ),
      aoConfirmar: () {
        context.sessao.excluirAlbum(album.id);
        lfAviso(context, 'Álbum excluído');
        context.go('/galeria');
      },
    );
  }
}

class _Mini extends StatelessWidget {
  const _Mini({required this.icone, required this.dica, required this.aoTocar});
  final IconData icone;
  final String dica;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: dica,
        child: InkWell(
          onTap: aoTocar,
          borderRadius: BorderRadius.circular(6),
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(color: LfCores.barreira, borderRadius: BorderRadius.circular(6)),
            child: Icon(icone, size: 16, color: Colors.white),
          ),
        ),
      );
}
