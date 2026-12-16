import 'package:flutter/material.dart';

import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../core/util/formatos.dart';
import '../../../dados/modelos.dart';

/// Campo de texto que guarda o próprio controlador a partir de um texto inicial.
class _Txt extends StatefulWidget {
  const _Txt({super.key, required this.rotulo, required this.inicial, required this.aoMudar, this.linhas = 1});

  final String rotulo;
  final String inicial;
  final ValueChanged<String> aoMudar;
  final int linhas;

  @override
  State<_Txt> createState() => _TxtState();
}

class _TxtState extends State<_Txt> {
  late final _c = TextEditingController(text: widget.inicial);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LfCampo(rotulo: widget.rotulo, controlador: _c, linhas: widget.linhas, aoMudar: widget.aoMudar);
}

int _proximoId = 0;

/// Uma linha das listas editáveis. Os campos ficam em [v]; [icone] e [copiar] vêm do item original.
class _Item {
  _Item(this.v, {this.icone, this.copiar, this.copiarDe}) : id = _proximoId++;

  final int id;
  final List<String> v;
  final IconData? icone;
  final String? copiar;
  final String? copiarDe;
}

typedef _Campo = ({String rot, double? larg});

/// Editar a página Sobre (V8): seis blocos numerados, publicação da página inteira e histórico.
class SobreEdicao extends StatefulWidget {
  const SobreEdicao({super.key, required this.aoSair, required this.aoPrevia, required this.aoHistorico});

  final VoidCallback aoSair;
  final VoidCallback aoPrevia;
  final VoidCallback aoHistorico;

  @override
  State<SobreEdicao> createState() => _SobreEdicaoState();
}

class _SobreEdicaoState extends State<SobreEdicao> {
  late String _tagline;
  late String _desde;
  late String _missao;
  late String _visao;
  final _valores = <_Item>[];
  final _marcos = <_Item>[];
  final _docs = <_Item>[];
  final _contatos = <_Item>[];
  bool _tentou = false;
  bool _iniciou = false;
  int _geracao = 0;

  void _carregar(DadosSobre d) {
    _tagline = d.tagline;
    _desde = d.desde;
    _missao = d.missao;
    _visao = d.visao;
    _valores
      ..clear()
      ..addAll([for (final x in d.valores) _Item([x.titulo, x.texto], icone: x.icone)]);
    _marcos
      ..clear()
      ..addAll([for (final x in d.historia) _Item([x.ano, x.titulo, x.texto])]);
    _docs
      ..clear()
      ..addAll([for (final x in d.documentos) _Item([x.nome, x.info])]);
    _contatos
      ..clear()
      ..addAll([for (final x in d.contatos) _Item([x.rotulo, x.valor], icone: x.icone, copiar: x.copiar, copiarDe: x.valor)]);
    _geracao++;
  }

  DadosSobre _montar() {
    String t(String x) => x.trim();
    return DadosSobre(
      desde: t(_desde),
      tagline: t(_tagline),
      missao: t(_missao),
      visao: t(_visao),
      valores: [for (final x in _valores) if (t(x.v[0]).isNotEmpty) ValorEmpresa(icone: x.icone ?? Icons.star_outline, titulo: t(x.v[0]), texto: t(x.v[1]))],
      historia: [for (final x in _marcos) if (t(x.v[1]).isNotEmpty) MarcoHistoria(ano: t(x.v[0]), titulo: t(x.v[1]), texto: t(x.v[2]))],
      documentos: [for (final x in _docs) if (t(x.v[0]).isNotEmpty) DocumentoEmpresa(nome: t(x.v[0]), info: t(x.v[1]))],
      contatos: [
        for (final x in _contatos)
          if (t(x.v[0]).isNotEmpty) ContatoUtil(icone: x.icone ?? Icons.phone_outlined, rotulo: t(x.v[0]), valor: t(x.v[1]), copiar: x.copiarDe == t(x.v[1]) && x.copiar != null ? x.copiar! : t(x.v[1])),
      ],
    );
  }

  void _alterou() {
    context.sessao.salvarRascunhoSobre(_montar());
    setState(() {});
  }

  void _mover(List<_Item> l, int i, int d) {
    final j = i + d;
    if (j < 0 || j >= l.length) return;
    l.insert(j, l.removeAt(i));
    _alterou();
  }

  Widget _lista(List<_Item> l, {required List<_Campo> campos, required String adicionar, required String prefixo, required _Item Function() novo}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final (i, it) in l.indexed) ...[
        if (i > 0) const LfRegra(),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: LayoutBuilder(builder: (context, c) {
            final largo = c.maxWidth >= 560;
            final campo = [
              for (final (k, cp) in campos.indexed)
                _Txt(
                  key: ValueKey('$prefixo$_geracao-${it.id}-$k'),
                  rotulo: cp.rot,
                  inicial: it.v[k],
                  aoMudar: (x) {
                    it.v[k] = x;
                    _alterou();
                  },
                ),
            ];
            final acoes = Row(mainAxisSize: MainAxisSize.min, children: [
              LfBotaoIcone(icone: Icons.arrow_upward, dica: 'Subir', aoTocar: () => _mover(l, i, -1)),
              LfBotaoIcone(icone: Icons.arrow_downward, dica: 'Descer', aoTocar: () => _mover(l, i, 1)),
              LfBotaoIcone(
                icone: Icons.delete_outline,
                dica: 'Remover',
                aoTocar: () {
                  l.removeAt(i);
                  _alterou();
                },
              ),
            ]);
            if (largo) {
              return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                for (final (k, cp) in campos.indexed) ...[
                  if (k > 0) const SizedBox(width: 10),
                  if (cp.larg != null) SizedBox(width: cp.larg, child: campo[k]) else Expanded(child: campo[k]),
                ],
                const SizedBox(width: 6),
                acoes,
              ]);
            }
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (final w in campo) ...[w, const SizedBox(height: 8)],
              Align(alignment: Alignment.centerRight, child: acoes),
            ]);
          }),
        ),
      ],
      Align(
        alignment: Alignment.centerLeft,
        child: LfBotao.fantasma(
          rotulo: adicionar,
          icone: Icons.add,
          pequeno: true,
          aoTocar: () {
            l.add(novo());
            _alterou();
          },
        ),
      ),
    ]);
  }

  void _descartar(SessaoDemo s) {
    lfAbrirModal<void>(
      context,
      titulo: 'Descartar alterações?',
      subtitulo: 'Tudo o que você mudou nesta página será perdido.',
      rotuloAcao: 'Descartar alterações',
      perigo: true,
      corpo: Text('A página publicada continua como está.', style: LfTexto.corpo2),
      aoConfirmar: () {
        s.descartarRascunhoSobre();
        setState(() {
          _tentou = false;
          _carregar(s.sobre());
        });
        lfAviso(context, 'Alterações descartadas');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    if (!_iniciou) {
      _iniciou = true;
      _carregar(s.rascunhoSobre ?? s.sobre());
    }
    final atual = _montar();
    final mudou = s.sobreMudou(atual);
    final erroMissao = _missao.trim().isEmpty ? 'A missão não pode ficar vazia.' : null;
    final ultima = s.ultimaAlteracaoSobre;

    final form = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LfBlocoNumerado(
        numero: 1,
        titulo: 'Identidade',
        filho: Wrap(spacing: 12, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.end, children: [
          SizedBox(
            width: 420,
            child: _Txt(
              key: ValueKey('tag$_geracao'),
              rotulo: 'Frase de apresentação',
              inicial: _tagline,
              aoMudar: (v) {
                _tagline = v;
                _alterou();
              },
            ),
          ),
          SizedBox(
            width: 140,
            child: _Txt(
              key: ValueKey('desde$_geracao'),
              rotulo: 'Desde',
              inicial: _desde,
              aoMudar: (v) {
                _desde = v;
                _alterou();
              },
            ),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      LfBlocoNumerado(
        numero: 2,
        titulo: 'Missão e visão',
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _Txt(
            key: ValueKey('mis$_geracao'),
            rotulo: 'Missão',
            inicial: _missao,
            linhas: 3,
            aoMudar: (v) {
              _missao = v;
              _alterou();
            },
          ),
          if (_tentou && erroMissao != null)
            Padding(padding: const EdgeInsets.only(top: 6), child: Text(erroMissao, style: LfTexto.rotulo.copyWith(color: LfCores.erroTexto))),
          const SizedBox(height: 12),
          _Txt(
            key: ValueKey('vis$_geracao'),
            rotulo: 'Visão',
            inicial: _visao,
            linhas: 2,
            aoMudar: (v) {
              _visao = v;
              _alterou();
            },
          ),
        ]),
      ),
      const SizedBox(height: 16),
      LfBlocoNumerado(
        numero: 3,
        titulo: 'Valores',
        filho: _lista(
          _valores,
          campos: const [(rot: 'Título', larg: 280), (rot: 'Texto', larg: null)],
          adicionar: 'Adicionar valor',
          prefixo: 'v',
          novo: () => _Item(['', ''], icone: Icons.star_outline),
        ),
      ),
      const SizedBox(height: 16),
      LfBlocoNumerado(
        numero: 4,
        titulo: 'Nossa história',
        filho: _lista(
          _marcos,
          campos: const [(rot: 'Ano', larg: 90), (rot: 'Título do marco', larg: 240), (rot: 'Texto', larg: null)],
          adicionar: 'Adicionar marco',
          prefixo: 'm',
          novo: () => _Item(['', '', '']),
        ),
      ),
      const SizedBox(height: 16),
      LfBlocoNumerado(
        numero: 5,
        titulo: 'Políticas e documentos',
        filho: _lista(
          _docs,
          campos: const [(rot: 'Nome do documento', larg: 280), (rot: 'Versão', larg: null)],
          adicionar: 'Enviar documento (PDF de exemplo)',
          prefixo: 'd',
          novo: () => _Item(['', 'PDF de exemplo · atualizado em ${Fmt.diaMes(DateTime.now())}/${DateTime.now().year}']),
        ),
      ),
      const SizedBox(height: 16),
      LfBlocoNumerado(
        numero: 6,
        titulo: 'Contatos úteis',
        filho: _lista(
          _contatos,
          campos: const [(rot: 'Rótulo', larg: 280), (rot: 'Valor (aparece com "copiar")', larg: null)],
          adicionar: 'Adicionar contato',
          prefixo: 'c',
          novo: () => _Item(['', ''], icone: Icons.phone_outlined),
        ),
      ),
    ]);

    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LfCartao(
        titulo: 'Publicar alterações',
        descricao: mudou ? 'Há alterações ainda não publicadas' : 'Nada para publicar',
        icone: Icons.publish_outlined,
        destaque: mudou ? LfCores.aviso : null,
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          LfBotao(
            rotulo: 'Publicar alterações',
            icone: Icons.check,
            expandir: true,
            aoTocar: !mudou
                ? null
                : () {
                    setState(() => _tentou = true);
                    if (erroMissao != null) return;
                    final ok = s.publicarSobre(atual);
                    lfAviso(context, ok ? 'Página publicada para todos' : 'Não foi possível publicar', ok: ok);
                    if (ok) setState(() => _tentou = false);
                  },
          ),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: LfBotao.contorno(rotulo: 'Ver prévia', icone: Icons.visibility_outlined, expandir: true, aoTocar: () {
              s.salvarRascunhoSobre(atual);
              widget.aoPrevia();
            })),
            const SizedBox(width: 8),
            Expanded(child: LfBotao.contorno(rotulo: 'Descartar', expandir: true, aoTocar: mudou ? () => _descartar(s) : null)),
          ]),
          if (_tentou && erroMissao != null) ...[
            const SizedBox(height: 8),
            Text('Falta a missão.', style: LfTexto.rotulo.copyWith(color: LfCores.erroTexto)),
          ],
        ]),
      ),
      const SizedBox(height: 16),
      LfCartao(
        titulo: 'Como vai ficar',
        icone: Icons.preview_outlined,
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(atual.tagline.isEmpty ? 'Frase de apresentação' : atual.tagline, style: LfTexto.forte),
          const SizedBox(height: 4),
          Text('Desde ${atual.desde}', style: LfTexto.rotulo),
          const SizedBox(height: 10),
          for (final e in [
            ('Valores', atual.valores.length),
            ('Marcos da história', atual.historia.length),
            ('Documentos', atual.documentos.length),
            ('Contatos', atual.contatos.length),
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(children: [Expanded(child: Text(e.$1, style: LfTexto.rotulo)), Text('${e.$2}', style: LfTexto.forte)]),
            ),
        ]),
      ),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: lfCaixa,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.history, size: 18, color: LfCores.texto2),
            const SizedBox(width: 8),
            Expanded(child: Text('Atualizado em ${Fmt.diaMes(ultima.em)} por ${ultima.por}', style: LfTexto.rotulo)),
          ]),
          const SizedBox(height: 8),
          LfBotao.fantasma(rotulo: 'Histórico e desfazer', icone: Icons.undo, pequeno: true, aoTocar: widget.aoHistorico),
        ]),
      ),
    ]);

    return LfPagina(filhos: [
      InkWell(
        onTap: widget.aoSair,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.arrow_back, size: 16, color: LfCores.primaria),
          const SizedBox(width: 6),
          Text('Sobre a empresa', style: LfTexto.forte.copyWith(color: LfCores.primaria)),
          const Icon(Icons.chevron_right, size: 16, color: LfCores.textoFraco),
          Text('Editar', style: LfTexto.rotulo),
        ]),
      ),
      const SizedBox(height: 10),
      const LfCabecalhoTela(titulo: 'Editar Sobre a empresa', descricao: 'Mude os blocos e publique a página inteira de uma vez'),
      const SizedBox(height: LfMedidas.e14),
      LfLayoutLateral(principal: form, lateral: lateral, larguraLateral: 400),
    ]);
  }
}
