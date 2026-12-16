import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../dados/modelos.dart';
import '../inicio/foto_exemplo.dart';
import 'enviar_fotos_modal.dart';

class GaleriaTela extends StatefulWidget {
  const GaleriaTela({super.key});

  @override
  State<GaleriaTela> createState() => _GaleriaTelaState();
}

class _GaleriaTelaState extends State<GaleriaTela> {
  String? _cat;
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final gestao = s.perfil == Perfil.rh || s.perfil == Perfil.admin;
    final albuns = s.albuns();
    final cats = <String>{for (final a in albuns) a.categoria}.toList();
    final lista = albuns.where((a) {
      if (_cat != null && a.categoria != _cat) return false;
      if (_busca.isNotEmpty && !a.titulo.toLowerCase().contains(_busca.toLowerCase())) return false;
      return true;
    }).toList();
    final totalFotos = albuns.fold<int>(0, (n, a) => n + s.fotosVisiveis(a).length);
    final aguardando = s.fotosAguardando();
    final acaoHeroi = gestao
        ? LfBotao.claro(rotulo: 'Novo álbum', icone: Icons.create_new_folder_outlined, aoTocar: () => context.go('/galeria/novo'))
        : LfBotao.claro(rotulo: 'Enviar fotos', icone: Icons.add_photo_alternate_outlined, aoTocar: () => abrirEnviarFotos(context));

    return LfPagina(filhos: [
      LfHeroi(
        cor: LfCores.moldura2,
        icone: Icons.photo_library_outlined,
        etiqueta: 'Galeria',
        titulo: '${albuns.length} álbuns · $totalFotos fotos',
        texto: gestao
            ? 'Crie álbuns, envie fotos e aprove o que os colaboradores mandam.'
            : 'Veja os eventos e as obras da empresa. As fotos que você enviar passam pelo RH antes de aparecer.',
        acao: acaoHeroi,
        rodape: gestao
            ? null
            : Wrap(spacing: 8, children: [
                LfBotao.claro(
                  rotulo: 'Minhas fotos',
                  icone: Icons.photo_camera_back_outlined,
                  pequeno: true,
                  aoTocar: () => context.go('/galeria/aprovar'),
                ),
              ]),
      ),
      if (gestao && aguardando.isNotEmpty) ...[
        const SizedBox(height: LfMedidas.e14),
        _FaixaRevisar(
          qtd: aguardando.length,
          fotos: [for (final f in aguardando.take(4)) f.foto],
          albunsComFila: {for (final f in aguardando) f.albumId}.length,
          aoTocar: () => context.go('/galeria/aprovar'),
        ),
      ],
      const SizedBox(height: LfMedidas.e14),
      LfAbas<String?>(
        abas: [
          LfAba(null, 'Todos', contagem: albuns.length),
          for (final c in cats) LfAba(c, c, contagem: albuns.where((a) => a.categoria == c).length),
        ],
        selecionada: _cat,
        aoTrocar: (v) => setState(() => _cat = v),
        direita: LfBusca(dica: 'Buscar álbum', largura: 220, compacta: true, aoMudar: (v) => setState(() => _busca = v)),
      ),
      const SizedBox(height: LfMedidas.e16),
      if (lista.isEmpty)
        const LfVazio(titulo: 'Nenhum álbum', texto: 'Crie o primeiro álbum para começar.', icone: Icons.photo_library_outlined)
      else
        LfGrade(
          larguraMinima: 320,
          filhos: [
            for (final a in lista)
              _CartaoAlbum(
                album: a,
                mostrarAguardando: gestao,
                aguardando: s.aguardandoNoAlbum(a.id),
                fotos: s.fotosVisiveis(a),
              ),
          ],
        ),
      const SizedBox(height: LfMedidas.e14),
      Row(children: [
        const Icon(Icons.info_outline, size: 14, color: LfCores.textoFraco),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            gestao
                ? 'Selo âmbar = fotos de colaboradores esperando a sua aprovação.'
                : 'Foto enviada fica "Aguardando aprovação" até o RH liberar. Você é avisado nos dois casos.',
            style: LfTexto.legenda,
          ),
        ),
      ]),
    ]);
  }
}

class _FaixaRevisar extends StatelessWidget {
  const _FaixaRevisar({
    required this.qtd,
    required this.fotos,
    required this.albunsComFila,
    required this.aoTocar,
  });
  final int qtd;
  final List<FotoExemplo> fotos;
  final int albunsComFila;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: LfCores.nota,
          borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
          border: Border.all(color: LfCores.notaBorda),
        ),
        // Abaixo de 640 px as miniaturas saem e o botão desce, para o texto não espremer.
        child: LayoutBuilder(builder: (context, c) {
          final estreito = c.maxWidth < 640;
          final texto = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$qtd fotos aguardando a sua aprovação', style: LfTexto.forte),
            Text(
              'Enviadas por colaboradores em $albunsComFila álbun${albunsComFila == 1 ? '' : 's'}',
              style: LfTexto.rotulo,
            ),
          ]);
          if (estreito) {
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.pending_actions_outlined, color: LfCores.avisoTexto),
                const SizedBox(width: 10),
                Expanded(child: texto),
              ]),
              const SizedBox(height: 10),
              LfBotao(rotulo: 'Revisar $qtd', pequeno: true, expandir: true, aoTocar: aoTocar),
            ]);
          }
          return Row(children: [
            const Icon(Icons.pending_actions_outlined, color: LfCores.avisoTexto),
            const SizedBox(width: 10),
            Expanded(child: texto),
            for (final f in fotos) ...[
              SizedBox(width: 40, height: 40, child: ClipRRect(borderRadius: BorderRadius.circular(6), child: FotoExemploImagem(foto: f))),
              const SizedBox(width: 6),
            ],
            const SizedBox(width: 6),
            LfBotao(rotulo: 'Revisar $qtd', pequeno: true, aoTocar: aoTocar),
          ]);
        }),
      );
}

class _CartaoAlbum extends StatefulWidget {
  const _CartaoAlbum({
    required this.album,
    required this.mostrarAguardando,
    required this.aguardando,
    required this.fotos,
  });
  final Album album;
  final bool mostrarAguardando;
  final int aguardando;
  final List<FotoExemplo> fotos;

  @override
  State<_CartaoAlbum> createState() => _CartaoAlbumState();
}

class _CartaoAlbumState extends State<_CartaoAlbum> {
  bool _sobre = false;

  @override
  Widget build(BuildContext context) {
    final a = widget.album;
    final fotos = widget.fotos;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _sobre = true),
      onExit: (_) => setState(() => _sobre = false),
      child: GestureDetector(
        onTap: () => context.go('/galeria/${a.id}'),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: LfCores.superficie,
            borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
            border: Border.all(color: _sobre ? LfCores.bordaForte : LfCores.borda),
            boxShadow: _sobre ? const [BoxShadow(color: LfCores.sombra, blurRadius: 12, offset: Offset(0, 4))] : null,
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            AspectRatio(
              aspectRatio: 16 / 10,
              child: Stack(fit: StackFit.expand, children: [
                if (fotos.isEmpty)
                  ColoredBox(color: LfCores.superficie2, child: Icon(Icons.photo_library_outlined, color: LfCores.textoFraco))
                else
                  Row(children: [
                    Expanded(flex: 2, child: FotoExemploImagem(foto: fotos[0])),
                    const SizedBox(width: 2),
                    Expanded(
                      child: Column(children: [
                        Expanded(child: FotoExemploImagem(foto: fotos[1 % fotos.length])),
                        const SizedBox(height: 2),
                        Expanded(child: FotoExemploImagem(foto: fotos[2 % fotos.length])),
                      ]),
                    ),
                  ]),
                if (widget.mostrarAguardando && widget.aguardando > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: LfSelo(
                      icone: Icons.pending_actions_outlined,
                      texto: '${widget.aguardando} aguardando',
                      cor: LfCores.avisoTexto,
                      fundo: LfCores.nota,
                    ),
                  ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(a.titulo, style: LfTexto.forte, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text('${a.quando} · ${fotos.length} fotos', style: LfTexto.rotulo),
                const SizedBox(height: 8),
                Wrap(spacing: 6, runSpacing: 6, children: [
                  LfSelo(texto: a.categoria),
                  if (a.eventoId != null)
                    const LfSelo(icone: Icons.event_outlined, texto: 'Evento da Agenda', cor: LfCores.primaria, fundo: LfCores.primaria50),
                  if (a.rascunho) const LfSelo(texto: 'Rascunho', cor: LfCores.avisoTexto, fundo: LfCores.nota),
                ]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
