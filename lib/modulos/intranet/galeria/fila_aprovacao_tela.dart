import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../core/util/formatos.dart';
import '../../../dados/modelos.dart';
import '../inicio/foto_exemplo.dart';
import 'enviar_fotos_modal.dart';

/// Fila do RH (aprovar/recusar) ou "Minhas fotos" do colaborador (V4).
class FilaAprovacaoTela extends StatefulWidget {
  const FilaAprovacaoTela({super.key});

  @override
  State<FilaAprovacaoTela> createState() => _FilaAprovacaoTelaState();
}

class _FilaAprovacaoTelaState extends State<FilaAprovacaoTela> {
  int _aprovadas = 0;
  int _recusadas = 0;

  void _aprovar(FotoAlbum f) {
    context.sessao.aprovarFoto(f.id);
    setState(() => _aprovadas++);
    final autor = context.sessao.pessoa(f.autorId)?.nome ?? 'Autor';
    lfAviso(context, 'Foto aprovada · $autor foi avisado');
  }

  void _recusar(FotoAlbum f) {
    var motivo = '';
    lfAbrirModal<void>(
      context,
      titulo: 'Recusar foto',
      subtitulo: '${context.sessao.pessoa(f.autorId)?.nome ?? 'Autor'} recebe o motivo por notificação.',
      rotuloAcao: 'Recusar foto',
      perigo: true,
      formulario: true,
      corpo: _CorpoRecusa(aoMudar: (t) => motivo = t),
      validar: () => motivo.trim().isNotEmpty,
      aoConfirmar: () {
        context.sessao.recusarFoto(f.id, motivo);
        setState(() => _recusadas++);
        lfAviso(context, 'Foto recusada · autor avisado');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final gestao = s.perfil == Perfil.rh || s.perfil == Perfil.admin;
    if (!gestao) return const _MinhasFotos();

    final fila = s.fotosAguardando();
    final porAlbum = <String, int>{};
    for (final f in fila) {
      final titulo = s.album(f.albumId)?.titulo ?? f.albumId;
      porAlbum[titulo] = (porAlbum[titulo] ?? 0) + 1;
    }

    final grade = fila.isEmpty
        ? const LfVazio(
            titulo: 'Nenhuma foto esperando',
            texto: 'Quando um colaborador enviar fotos, elas aparecem aqui.',
            icone: Icons.task_alt,
          )
        : LayoutBuilder(builder: (context, c) {
            final col = (c.maxWidth / 320).floor().clamp(1, 4);
            final largura = (c.maxWidth - 16 * (col - 1)) / col;
            return Wrap(spacing: 16, runSpacing: 16, children: [
              for (final f in fila)
                SizedBox(
                  width: largura,
                  child: Container(
                    key: ValueKey('fila-${f.id}'),
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: LfCores.superficie,
                      borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
                      border: Border.all(color: LfCores.borda),
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      AspectRatio(
                        aspectRatio: 4 / 3,
                        child: Stack(fit: StackFit.expand, children: [
                          FotoExemploImagem(foto: f.foto),
                          const Positioned(
                            left: 8,
                            top: 8,
                            child: LfSelo(
                              icone: Icons.pending_actions_outlined,
                              texto: 'Aguardando',
                              cor: LfCores.avisoTexto,
                              fundo: LfCores.nota,
                            ),
                          ),
                        ]),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(
                            f.legenda.isEmpty ? f.foto.legenda : f.legenda,
                            style: LfTexto.forte,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            s.album(f.albumId)?.titulo ?? '',
                            style: LfTexto.rotulo,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Row(children: [
                            LfAvatar(nome: s.pessoa(f.autorId)?.nome ?? '?', tamanho: 24),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${s.pessoa(f.autorId)?.nome ?? ''} · ${Fmt.quando(f.enviadaEm)}',
                                style: LfTexto.legenda,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ]),
                          const SizedBox(height: 12),
                          Row(children: [
                            Expanded(
                              child: LfBotao.contorno(rotulo: 'Recusar', pequeno: true, expandir: true, aoTocar: () => _recusar(f)),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: LfBotao(
                                rotulo: 'Aprovar',
                                icone: Icons.check,
                                pequeno: true,
                                expandir: true,
                                aoTocar: () => _aprovar(f),
                              ),
                            ),
                          ]),
                        ]),
                      ),
                    ]),
                  ),
                ),
            ]);
          });

    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LfCartao(
        titulo: 'Nesta revisão',
        icone: Icons.fact_check_outlined,
        filho: Column(children: [
          LfLinhaDado(icone: Icons.pending_actions_outlined, rotulo: 'Aguardando', valor: '${fila.length} fotos'),
          const LfRegra(),
          LfLinhaDado(icone: Icons.check_circle_outline, rotulo: 'Aprovadas agora', valor: '$_aprovadas'),
          const LfRegra(),
          LfLinhaDado(icone: Icons.cancel_outlined, rotulo: 'Recusadas agora', valor: '$_recusadas'),
        ]),
      ),
      const SizedBox(height: 16),
      LfCartao(
        titulo: 'Por álbum',
        icone: Icons.photo_library_outlined,
        filho: Column(children: [
          if (porAlbum.isEmpty) Text('Nada pendente.', style: LfTexto.rotulo),
          for (final e in porAlbum.entries) ...[
            Row(children: [
              Expanded(child: Text(e.key, style: LfTexto.corpo2, maxLines: 1, overflow: TextOverflow.ellipsis)),
              LfSelo(texto: '${e.value}', cor: LfCores.avisoTexto, fundo: LfCores.nota),
            ]),
            const SizedBox(height: 8),
          ],
        ]),
      ),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: LfCores.primaria50, borderRadius: BorderRadius.circular(LfMedidas.cantoKpi)),
        child: Text(
          'Aprovar libera a foto no álbum e avisa quem enviou. Recusar pede um motivo e também avisa.',
          style: LfTexto.rotulo,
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
          Text('Aprovar fotos', style: LfTexto.rotulo),
        ]),
      ),
      const SizedBox(height: 10),
      LfHeroi(
        cor: LfCores.avisoTexto,
        icone: Icons.pending_actions_outlined,
        etiqueta: 'Só para a gestão',
        titulo: fila.isEmpty ? 'Tudo revisado' : '${fila.length} fotos aguardando aprovação',
        texto: 'Veja cada foto, aprove ou recuse com um motivo.',
        acao: fila.isNotEmpty
            ? LfBotao.claro(
                rotulo: 'Aprovar todas',
                icone: Icons.done_all,
                aoTocar: () {
                  final n = fila.length;
                  s.aprovarTodas();
                  setState(() => _aprovadas += n);
                  lfAviso(context, 'Todas aprovadas e autores avisados');
                },
              )
            : null,
      ),
      const SizedBox(height: LfMedidas.e16),
      LfLayoutLateral(principal: grade, lateral: lateral, larguraLateral: 360),
    ]);
  }
}

class _CorpoRecusa extends StatefulWidget {
  const _CorpoRecusa({required this.aoMudar});
  final ValueChanged<String> aoMudar;

  @override
  State<_CorpoRecusa> createState() => _CorpoRecusaState();
}

class _CorpoRecusaState extends State<_CorpoRecusa> {
  final _c = TextEditingController();
  static const _frases = ['Foto desfocada', 'Aparece pessoa sem autorização', 'Não é do evento', 'Já existe uma igual'];

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Motivos prontos', style: LfTexto.rotulo),
          const SizedBox(height: 6),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final f in _frases)
              LfFiltroChip(
                rotulo: f,
                ativo: _c.text == f,
                aoTocar: () {
                  setState(() => _c.text = f);
                  widget.aoMudar(f);
                },
              ),
          ]),
          const SizedBox(height: 12),
          LfCampo(
            rotulo: 'Motivo',
            obrigatorio: true,
            linhas: 3,
            controlador: _c,
            validador: (v) => (v ?? '').trim().isEmpty ? 'Escreva ou escolha um motivo.' : null,
            aoMudar: widget.aoMudar,
          ),
        ],
      );
}

class _MinhasFotos extends StatelessWidget {
  const _MinhasFotos();

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final itens = s.minhasFotos();
    final aguardando = itens.where((f) => f.status == StatusFoto.aguardando).length;
    final aprovadas = itens.where((f) => f.status == StatusFoto.aprovada).length;
    final recusadas = itens.where((f) => f.status == StatusFoto.recusada).length;

    final grade = itens.isEmpty
        ? LfVazio(
            titulo: 'Nenhuma foto enviada',
            texto: 'Envie fotos para um álbum; o RH aprova antes de aparecer.',
            icone: Icons.photo_camera_back_outlined,
            acao: LfBotao(rotulo: 'Enviar fotos', icone: Icons.add_photo_alternate_outlined, aoTocar: () => abrirEnviarFotos(context)),
          )
        : LayoutBuilder(builder: (context, c) {
            final col = (c.maxWidth / 320).floor().clamp(1, 4);
            final largura = (c.maxWidth - 16 * (col - 1)) / col;
            return Wrap(spacing: 16, runSpacing: 16, children: [
              for (final f in itens)
                SizedBox(
                  width: largura,
                  child: Container(
                    key: ValueKey('minha-${f.id}'),
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: LfCores.superficie,
                      borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
                      border: Border.all(color: LfCores.borda),
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      AspectRatio(aspectRatio: 4 / 3, child: FotoExemploImagem(foto: f.foto)),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(
                            f.legenda.isEmpty ? f.foto.legenda : f.legenda,
                            style: LfTexto.forte,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            s.album(f.albumId)?.titulo ?? '',
                            style: LfTexto.rotulo,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          LfStatus(
                            rotulo: switch (f.status) {
                              StatusFoto.aguardando => 'Aguardando',
                              StatusFoto.aprovada => 'Aprovada',
                              StatusFoto.recusada => 'Recusada',
                            },
                            tom: switch (f.status) {
                              StatusFoto.aguardando => LfTom.aviso,
                              StatusFoto.aprovada => LfTom.ok,
                              StatusFoto.recusada => LfTom.erro,
                            },
                          ),
                          if (f.motivoRecusa != null) ...[
                            const SizedBox(height: 6),
                            Text('Motivo do RH: ${f.motivoRecusa}', style: LfTexto.rotulo.copyWith(color: LfCores.erroTexto)),
                          ],
                        ]),
                      ),
                    ]),
                  ),
                ),
            ]);
          });

    return LfPagina(filhos: [
      InkWell(
        onTap: () => context.go('/galeria'),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.arrow_back, size: 16, color: LfCores.primaria),
          const SizedBox(width: 6),
          Text('Galeria', style: LfTexto.forte.copyWith(color: LfCores.primaria)),
          const Icon(Icons.chevron_right, size: 16, color: LfCores.textoFraco),
          Text('Minhas fotos', style: LfTexto.rotulo),
        ]),
      ),
      const SizedBox(height: 10),
      LfHeroi(
        cor: LfCores.moldura2,
        icone: Icons.photo_camera_back_outlined,
        etiqueta: 'Suas fotos',
        titulo: itens.isEmpty
            ? 'Nenhuma foto ainda'
            : '${itens.length} fotos enviadas',
        texto: itens.isEmpty
            ? 'Envie fotos; você é avisado quando o RH responder.'
            : '$aguardando aguardando o RH, $aprovadas aprovada${aprovadas == 1 ? '' : 's'} e $recusadas recusada${recusadas == 1 ? '' : 's'}.',
        acao: LfBotao.claro(
          rotulo: 'Enviar fotos',
          icone: Icons.add_photo_alternate_outlined,
          aoTocar: () => abrirEnviarFotos(context),
        ),
      ),
      if (itens.isNotEmpty) ...[
        const SizedBox(height: 8),
        Text(
          aguardando > 0 ? 'Aguardando aprovação · $aguardando' : 'Nenhuma foto aguardando',
          key: const ValueKey('aguardando-resumo'),
          style: LfTexto.forte.copyWith(color: LfCores.avisoTexto),
        ),
      ],
      const SizedBox(height: LfMedidas.e16),
      grade,
    ]);
  }
}
