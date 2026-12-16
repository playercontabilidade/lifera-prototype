import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../dados/exemplos.dart';
import '../../../dados/modelos.dart';
import '../inicio/foto_exemplo.dart';

/// Novo álbum em 4 blocos com prévia ao vivo (V4).
class AlbumEditorTela extends StatefulWidget {
  const AlbumEditorTela({super.key});

  @override
  State<AlbumEditorTela> createState() => _AlbumEditorTelaState();
}

class _AlbumEditorTelaState extends State<AlbumEditorTela> {
  final _chave = GlobalKey<FormState>();
  final _nome = TextEditingController();
  String _cat = 'Eventos';
  String _evento = 'Nenhum';
  TipoPublico _publico = TipoPublico.todos;
  String? _valor;
  int _capa = 0;
  bool _aceitar = true;
  bool _baixar = true;
  bool _mural = false;
  bool _tentou = false;

  static const _fotosExemplo = [
    FotoExemplo('Capa · festa', Icons.celebration_outlined, LfCores.primaria, LfCores.primaria2),
    FotoExemplo('Foto 2', Icons.groups_outlined, LfCores.secundariaTexto, LfCores.secundaria),
    FotoExemplo('Foto 3', Icons.emoji_events_outlined, LfCores.avisoTexto, LfCores.aviso),
    FotoExemplo('Foto 4', Icons.photo_camera_outlined, LfCores.moldura2, LfCores.primaria2),
    FotoExemplo('Foto 5', Icons.nightlife_outlined, LfCores.erroTexto, LfCores.erro),
    FotoExemplo('Foto 6', Icons.apartment_outlined, LfCores.neutro, LfCores.bordaForte),
  ];

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  String? get _erroNome {
    final t = _nome.text.trim();
    if (t.isEmpty) return 'Dê um nome ao álbum.';
    if (t.length < 3) return 'Use ao menos 3 letras.';
    if (t.length > 60) return 'No máximo 60 letras.';
    return null;
  }

  void _criar({required bool rascunho}) {
    setState(() => _tentou = true);
    _chave.currentState?.validate();
    if (_erroNome != null) return;
    final s = context.sessao;
    String? eventoId;
    if (_evento != 'Nenhum') {
      for (final e in Exemplos.eventos()) {
        if (e.titulo == _evento) {
          eventoId = e.id;
          break;
        }
      }
    }
    final a = s.criarAlbum(
      titulo: _nome.text.trim(),
      categoria: _cat,
      eventoId: eventoId,
      publico: Publico(_publico, _valor),
      aceitarFotos: _aceitar,
      permitirBaixar: _baixar,
      postarMural: _mural,
      capaIdx: _capa,
      fotos: _fotosExemplo,
      rascunho: rascunho,
    );
    lfAviso(context, rascunho ? 'Rascunho salvo' : 'Álbum criado');
    context.go('/galeria/${a.id}');
  }

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    if (s.perfil != Perfil.rh && s.perfil != Perfil.admin) {
      return LfPagina(filhos: [
        LfVazio(
          titulo: 'Só RH e Admin criam álbum',
          icone: Icons.lock_outline,
          acao: LfBotao.contorno(rotulo: 'Voltar à Galeria', aoTocar: () => context.go('/galeria')),
        ),
      ]);
    }

    final opcoes = switch (_publico) {
      TipoPublico.todos => <String>[],
      TipoPublico.unidade => s.empresa.unidades,
      TipoPublico.departamento => s.departamentos.map((d) => d.nome).toList(),
      TipoPublico.turno => Exemplos.turnos,
    };
    final valor = opcoes.isEmpty ? null : (_valor != null && opcoes.contains(_valor) ? _valor! : opcoes.first);
    _valor = valor;
    final alcance = s.pessoas.where(Publico(_publico, valor).inclui).length;
    final nomeOk = _erroNome == null;
    final eventos = ['Nenhum', ...Exemplos.eventos().map((e) => e.titulo)];

    final form = Form(
      key: _chave,
      autovalidateMode: _tentou ? AutovalidateMode.always : AutovalidateMode.disabled,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const LfTituloGrupo.espaco(),
        LfBlocoNumerado(
          numero: 1,
          titulo: 'Dados do álbum',
          filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            LfCampo(
              rotulo: 'Nome do álbum',
              obrigatorio: true,
              controlador: _nome,
              dica: 'Ex.: Festa junina 2026',
              validador: (_) => _tentou ? _erroNome : null,
              aoMudar: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            Wrap(spacing: 12, runSpacing: 12, children: [
              LfSelecao<String>(
                rotulo: 'Categoria',
                valor: _cat,
                largura: 220,
                opcoes: const ['Eventos', 'Equipe', 'Obras', 'Cultura', 'Treinamento', 'Outros'],
                rotuloDe: (x) => x,
                aoMudar: (v) => setState(() => _cat = v),
              ),
              LfSelecao<String>(
                rotulo: 'Evento da Agenda (opcional)',
                valor: _evento,
                largura: 320,
                opcoes: eventos,
                rotuloDe: (x) => x,
                aoMudar: (v) => setState(() => _evento = v),
              ),
            ]),
          ]),
        ),
        const SizedBox(height: 16),
        LfBlocoNumerado(
          numero: 2,
          titulo: 'Quem pode ver',
          filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Wrap(spacing: 12, runSpacing: 12, children: [
              LfSelecao<TipoPublico>(
                rotulo: 'Público',
                valor: _publico,
                largura: 220,
                opcoes: TipoPublico.values,
                rotuloDe: (t) => t.rotulo,
                aoMudar: (t) => setState(() {
                  _publico = t;
                  final prox = switch (t) {
                    TipoPublico.todos => <String>[],
                    TipoPublico.unidade => s.empresa.unidades,
                    TipoPublico.departamento => s.departamentos.map((d) => d.nome).toList(),
                    TipoPublico.turno => Exemplos.turnos,
                  };
                  _valor = prox.isEmpty ? null : prox.first;
                }),
              ),
              if (valor != null)
                LfSelecao<String>(
                  rotulo: _publico.rotulo,
                  valor: valor,
                  largura: 240,
                  opcoes: opcoes,
                  rotuloDe: (x) => x,
                  aoMudar: (v) => setState(() => _valor = v),
                ),
            ]),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: LfCores.superficie2, borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa)),
              child: Row(children: [
                const Icon(Icons.groups_outlined, size: 18, color: LfCores.texto2),
                const SizedBox(width: 8),
                Text('$alcance pessoas vão ver', style: LfTexto.forte),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        LfBlocoNumerado(
          numero: 3,
          titulo: 'Fotos e capa',
          filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 18),
              decoration: BoxDecoration(
                color: LfCores.primaria50,
                borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
                border: Border.all(color: LfCores.primaria100),
              ),
              child: Column(children: [
                const Icon(Icons.cloud_upload_outlined, color: LfCores.primaria, size: 28),
                const SizedBox(height: 6),
                Text('Arraste as fotos ou toque para escolher', style: LfTexto.forte),
                Text('Até 20 por envio · JPG ou PNG · de exemplo', style: LfTexto.legenda),
                const SizedBox(height: 10),
                LfBotao.contorno(rotulo: 'Escolher fotos', icone: Icons.add_photo_alternate_outlined, pequeno: true, aoTocar: () {}),
              ]),
            ),
            const SizedBox(height: 12),
            Text('${_fotosExemplo.length} fotos · toque numa foto para ser a capa', style: LfTexto.rotulo),
            const SizedBox(height: 8),
            LayoutBuilder(builder: (context, c) {
              final col = (c.maxWidth / 110).floor().clamp(3, 8);
              final lado = (c.maxWidth - 8 * (col - 1)) / col;
              return Wrap(spacing: 8, runSpacing: 8, children: [
                for (var i = 0; i < _fotosExemplo.length; i++)
                  GestureDetector(
                    onTap: () => setState(() => _capa = i),
                    child: Container(
                      width: lado,
                      height: lado,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: _capa == i ? LfCores.primaria : Colors.transparent, width: 2),
                      ),
                      child: Stack(fit: StackFit.expand, children: [
                        ClipRRect(borderRadius: BorderRadius.circular(6), child: FotoExemploImagem(foto: _fotosExemplo[i])),
                        if (_capa == i)
                          const Positioned(
                            left: 6,
                            bottom: 6,
                            child: LfSelo(icone: Icons.star, texto: 'Capa', cor: LfCores.primaria, fundo: LfCores.primaria50),
                          ),
                      ]),
                    ),
                  ),
              ]);
            }),
          ]),
        ),
        const SizedBox(height: 16),
        LfBlocoNumerado(
          numero: 4,
          titulo: 'Regras do álbum',
          filho: Column(children: [
            _Liga(
              icone: Icons.person_add_alt_outlined,
              titulo: 'Aceitar fotos dos colaboradores',
              texto: 'As fotos deles esperam a sua aprovação.',
              valor: _aceitar,
              aoMudar: (v) => setState(() => _aceitar = v),
            ),
            const LfRegra(),
            _Liga(
              icone: Icons.download_outlined,
              titulo: 'Permitir baixar as fotos',
              texto: 'Aparece o botão Baixar em cada foto.',
              valor: _baixar,
              aoMudar: (v) => setState(() => _baixar = v),
            ),
            const LfRegra(),
            _Liga(
              icone: Icons.dynamic_feed_outlined,
              titulo: 'Postar no mural ao criar',
              texto: 'Publica as 4 melhores fotos no Início.',
              valor: _mural,
              aoMudar: (v) => setState(() => _mural = v),
            ),
          ]),
        ),
      ]),
    );

    final nome = _nome.text.trim().isEmpty ? 'Nome do álbum' : _nome.text.trim();
    final previa = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const LfTituloGrupo('Prévia'),
      Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: LfCores.superficie,
          borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
          border: Border.all(color: LfCores.borda),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          AspectRatio(aspectRatio: 16 / 10, child: FotoExemploImagem(foto: _fotosExemplo[_capa])),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(nome, style: LfTexto.forte, maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text('dez. de 2026 · ${_fotosExemplo.length} fotos', style: LfTexto.rotulo),
              const SizedBox(height: 8),
              Wrap(spacing: 6, children: [
                LfSelo(texto: _cat),
                if (_evento != 'Nenhum')
                  const LfSelo(icone: Icons.event_outlined, texto: 'Evento da Agenda', cor: LfCores.primaria, fundo: LfCores.primaria50),
              ]),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: LfCores.superficie,
          borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
          border: Border.all(color: LfCores.borda),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Cria para $alcance pessoas${_aceitar ? ', aceitando fotos dos colaboradores' : ''}.', style: LfTexto.rotulo),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: LfBotao.contorno(rotulo: 'Salvar rascunho', expandir: true, aoTocar: () => _criar(rascunho: true))),
            const SizedBox(width: 8),
            Expanded(
              child: LfBotao(
                rotulo: 'Criar álbum',
                icone: Icons.check,
                expandir: true,
                aoTocar: () => _criar(rascunho: false),
              ),
            ),
          ]),
          if (_tentou && !nomeOk) ...[
            const SizedBox(height: 8),
            Text('Falta o nome do álbum.', style: LfTexto.rotulo.copyWith(color: LfCores.erroTexto)),
          ],
        ]),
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
          Text('Novo álbum', style: LfTexto.rotulo),
        ]),
      ),
      const SizedBox(height: 10),
      const LfCabecalhoTela(titulo: 'Novo álbum', descricao: 'Nomeie, escolha quem vê e envie as primeiras fotos'),
      const SizedBox(height: LfMedidas.e14),
      LfLayoutLateral(principal: form, lateral: previa, larguraLateral: 400),
    ]);
  }
}

class _Liga extends StatelessWidget {
  const _Liga({
    required this.icone,
    required this.titulo,
    required this.texto,
    required this.valor,
    required this.aoMudar,
  });
  final IconData icone;
  final String titulo;
  final String texto;
  final bool valor;
  final ValueChanged<bool> aoMudar;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: LfCores.primaria50, borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa)),
            child: Icon(icone, size: 18, color: LfCores.primaria),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(titulo, style: LfTexto.forte),
              Text(texto, style: LfTexto.rotulo),
            ]),
          ),
          Switch(value: valor, onChanged: aoMudar),
        ]),
      );
}
