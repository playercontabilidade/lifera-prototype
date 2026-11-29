import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../dados/exemplos.dart';
import '../../../dados/modelos.dart';
import '../inicio/foto_exemplo.dart';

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
    final albuns = Exemplos.albuns(s.empresa);
    final cats = <String>{for (final a in albuns) a.categoria}.toList()..sort();
    final lista = albuns.where((a) {
      if (_cat != null && a.categoria != _cat) return false;
      if (_busca.isNotEmpty && !a.titulo.toLowerCase().contains(_busca.toLowerCase())) return false;
      return true;
    }).toList();
    final totalFotos = albuns.fold<int>(0, (n, a) => n + a.fotos.length);

    return LfPagina(filhos: [
      LfCabecalhoTela(
        titulo: 'Galeria',
        descricao: '${albuns.length} álbuns · $totalFotos fotos dos eventos e das obras',
        acoes: [
          LfBotao(
            rotulo: gestao ? 'Novo álbum' : 'Enviar fotos',
            icone: Icons.add_photo_alternate_outlined,
            aoTocar: () => lfAviso(context, gestao ? 'Novo álbum em breve' : 'Fotos enviadas para análise do RH'),
          ),
        ],
      ),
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
      LayoutBuilder(builder: (context, c) {
        final colunas = c.maxWidth >= 1000 ? 3 : c.maxWidth >= 560 ? 2 : 1;
        final largura = (c.maxWidth - 16 * (colunas - 1)) / colunas;
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            for (final a in lista) SizedBox(width: largura, child: _CartaoAlbum(album: a)),
          ],
        );
      }),
      if (!gestao) ...[
        const SizedBox(height: 14),
        Text('As fotos que você enviar passam pelo RH antes de aparecer na Galeria.', style: LfTexto.legenda),
      ],
    ]);
  }
}

class _CartaoAlbum extends StatefulWidget {
  const _CartaoAlbum({required this.album});
  final Album album;

  @override
  State<_CartaoAlbum> createState() => _CartaoAlbumState();
}

class _CartaoAlbumState extends State<_CartaoAlbum> {
  bool _sobre = false;

  @override
  Widget build(BuildContext context) {
    final a = widget.album;
    Evento? evento;
    if (a.eventoId != null) {
      for (final e in Exemplos.eventos()) {
        if (e.id == a.eventoId) {
          evento = e;
          break;
        }
      }
    }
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
              child: Row(children: [
                Expanded(flex: 2, child: FotoExemploImagem(foto: a.fotos[0])),
                const SizedBox(width: 2),
                Expanded(
                  child: Column(children: [
                    Expanded(child: FotoExemploImagem(foto: a.fotos[1 % a.fotos.length])),
                    const SizedBox(height: 2),
                    Expanded(
                      child: Stack(fit: StackFit.expand, children: [
                        FotoExemploImagem(foto: a.fotos[2 % a.fotos.length]),
                        if (a.fotos.length > 3)
                          Container(
                            color: LfCores.barreira,
                            alignment: Alignment.center,
                            child: Text('+${a.fotos.length - 3}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                          ),
                      ]),
                    ),
                  ]),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(a.titulo, style: LfTexto.forte, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text('${a.quando} · ${a.fotos.length} fotos', style: LfTexto.rotulo),
                const SizedBox(height: 8),
                Wrap(spacing: 6, runSpacing: 6, children: [
                  LfSelo(texto: a.categoria),
                  if (evento != null)
                    const LfSelo(icone: Icons.event_outlined, texto: 'Evento da Agenda', cor: LfCores.primaria, fundo: LfCores.primaria50),
                ]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}