import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../lf_tokens.dart';
import 'lf_estrutura.dart';

/// Tamanhos prontos do bloco. Padrão é o menor; não há tamanho livre.
enum LfTamanhoBloco {
  padrao('Padrão'),
  maior('Maior'),
  largo('Largo');

  const LfTamanhoBloco(this.rotulo);
  final String rotulo;
  int get colunas => index + 1;
}

/// Estados da alça, forçados na folha de estados.
enum LfEstadoAlca { repouso, mouse, arrastando, limite }

/// Definição de um bloco da grade: id, título e quantas colunas ocupa no Padrão.
class LfDefBloco {
  const LfDefBloco(
    this.id,
    this.titulo,
    this.icone,
    this.filho, {
    this.descricao,
    this.base = 1,
  });

  /// Colunas do tamanho Padrão (1 a 3). Maior e Largo somam colunas a partir dela.
  final int base;
  final String id;
  final String titulo;
  final String? descricao;
  final IconData icone;
  final Widget filho;
}

/// Grade de 3 colunas (2 a partir de 700 px, 1 abaixo disso). Cada bloco tem 1 a 3 colunas.
/// Linha incompleta: o último bloco ocupa o que sobra, sem mudar o tamanho escolhido.
/// Abaixo de 700 px é uma coluna só e não há alça nem botões.
class LfGradeRedim extends StatelessWidget {
  const LfGradeRedim({
    super.key,
    required this.blocos,
    required this.tamanhos,
    required this.aoMudar,
  });
  final List<LfDefBloco> blocos;
  final Map<String, LfTamanhoBloco> tamanhos;
  final void Function(String id, LfTamanhoBloco t) aoMudar;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth;
          final cols = w >= 1100 ? 3 : (w >= 700 ? 2 : 1);
          const gap = LfMedidas.e16;
          final colW = (w - gap * (cols - 1)) / cols;
          final passo = colW + gap;
          double larg(int span) => colW * span + gap * (span - 1);

          final linhas = <List<(LfDefBloco, int)>>[];
          var atual = <(LfDefBloco, int)>[];
          var usado = 0;
          for (final b in blocos) {
            final span = (b.base + (tamanhos[b.id] ?? LfTamanhoBloco.padrao).index).clamp(1, cols);
            if (usado + span > cols) {
              linhas.add(atual);
              atual = [];
              usado = 0;
            }
            atual.add((b, span));
            usado += span;
          }
          if (atual.isNotEmpty) linhas.add(atual);

          return Column(
            children: [
              for (var i = 0; i < linhas.length; i++) ...[
                if (i > 0) const SizedBox(height: gap),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var j = 0; j < linhas[i].length; j++) ...[
                        if (j > 0) const SizedBox(width: gap),
                        () {
                          final (b, span) = linhas[i][j];
                          final sobra = cols - linhas[i].fold<int>(0, (a, e) => a + e.$2);
                          final ultimo = j == linhas[i].length - 1;
                          final largura = larg(span + (ultimo ? sobra : 0));
                          return SizedBox(
                            width: largura,
                            child: LfBlocoRedim(
                              key: ValueKey(b.id),
                              titulo: b.titulo,
                              descricao: b.descricao,
                              icone: b.icone,
                              tamanho: tamanhos[b.id] ?? LfTamanhoBloco.padrao,
                              maxColunas: cols,
                              colunasBase: b.base,
                              passoPx: passo,
                              personalizavel: cols > 1,
                              preencher: true,
                              aoMudar: (t) => aoMudar(b.id, t),
                              filho: b.filho,
                            ),
                          );
                        }(),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      );
}

/// Bloco que o usuário pode aumentar (Padrão, Maior, Largo). Três jeitos: alça na borda
/// direita, dois botões no cabeçalho e setas do teclado com a alça em foco.
/// No celular (1 coluna) não há controles.
class LfBlocoRedim extends StatefulWidget {
  const LfBlocoRedim({
    super.key,
    required this.titulo,
    required this.icone,
    required this.filho,
    required this.tamanho,
    required this.aoMudar,
    this.descricao,
    this.maxColunas = 3,
    this.colunasBase = 1,
    this.passoPx = 300,
    this.personalizavel = true,
    this.forcado,
    this.preencher = false,
  });
  final String titulo;
  final String? descricao;
  final IconData icone;
  final Widget filho;
  final LfTamanhoBloco tamanho;

  /// Na grade, o bloco ocupa a altura da linha (todos da mesma linha com a mesma altura).
  final bool preencher;
  final ValueChanged<LfTamanhoBloco> aoMudar;
  final int maxColunas;

  /// Colunas do tamanho Padrão deste bloco.
  final int colunasBase;

  /// Largura de uma coluna mais o espaço entre colunas: o arrastar anda de passo em passo.
  final double passoPx;
  final bool personalizavel;

  /// Só para a folha de estados.
  final LfEstadoAlca? forcado;

  @override
  State<LfBlocoRedim> createState() => _LfBlocoRedimState();
}

class _LfBlocoRedimState extends State<LfBlocoRedim> {
  bool _mouse = false;
  bool _foco = false;
  bool _toque = false;
  bool _arrastando = false;
  bool _limite = false;
  double _dx = 0;
  int _base = 0;
  Timer? _tempo;
  final _focoAlca = FocusNode(debugLabel: 'alca');

  @override
  void dispose() {
    _tempo?.cancel();
    _focoAlca.dispose();
    super.dispose();
  }

  int get _maxIdx => math.min(
        2,
        math.max(0, widget.maxColunas.clamp(1, 3) - widget.colunasBase),
      );

  void _avisarLimite() {
    _tempo?.cancel();
    setState(() => _limite = true);
    _tempo = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _limite = false);
    });
  }

  void _ir(int idx) {
    if (idx < 0) {
      _avisarLimite();
      return;
    }
    final novo = LfTamanhoBloco.values[idx.clamp(0, _maxIdx)];
    if (novo != widget.tamanho) widget.aoMudar(novo);
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.forcado;
    final mouse = _mouse || f == LfEstadoAlca.mouse || f == LfEstadoAlca.arrastando;
    final arrastando = _arrastando || f == LfEstadoAlca.arrastando;
    final limite = _limite || f == LfEstadoAlca.limite;
    final ativo = widget.personalizavel && (mouse || _foco || _toque || arrastando || limite);
    final idx = widget.tamanho.index;
    final noMinimo = idx == 0;
    final noMaximo = idx >= _maxIdx;
    final semAnimacao = MediaQuery.of(context).disableAnimations;

    final cabecalho = Padding(
      padding: const EdgeInsets.fromLTRB(LfMedidas.e16, LfMedidas.e12, LfMedidas.e8, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(widget.icone, size: 18, color: LfCores.primaria),
          ),
          const SizedBox(width: LfMedidas.e8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.titulo, style: LfTexto.tituloCartao),
                if (limite)
                  Text(
                    'Esse é o menor tamanho',
                    style: LfTexto.rotulo.copyWith(
                      color: LfCores.avisoTexto,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                else if (widget.descricao != null)
                  Text(widget.descricao!, style: LfTexto.rotulo),
              ],
            ),
          ),
          // Os botões ocupam sempre o mesmo espaço; só aparecem com o mouse, o foco ou o toque.
          if (widget.personalizavel)
            IgnorePointer(
              ignoring: !ativo,
              child: AnimatedOpacity(
                duration: semAnimacao ? Duration.zero : const Duration(milliseconds: 120),
                opacity: ativo ? 1 : 0,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _LfBotaoTam(
                      icone: Icons.close_fullscreen,
                      dica: noMinimo ? 'Esse é o menor tamanho' : 'Diminuir (${LfTamanhoBloco.values[idx - 1].rotulo})',
                      apagado: noMinimo,
                      aoTocar: () => _ir(idx - 1),
                    ),
                    _LfBotaoTam(
                      icone: Icons.open_in_full,
                      dica: noMaximo
                          ? 'Esse é o maior tamanho nesta tela'
                          : 'Aumentar (${LfTamanhoBloco.values[idx + 1].rotulo})',
                      apagado: noMaximo,
                      aoTocar: () => _ir(idx + 1),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );

    final alcaCor = !ativo
        ? LfCores.superficie.withValues(alpha: 0)
        : (arrastando ? LfCores.primaria : (_foco || mouse ? LfCores.primaria2 : LfCores.borda));

    return MouseRegion(
      onEnter: (_) => setState(() => _mouse = true),
      onExit: (_) => setState(() => _mouse = false),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => setState(() => _toque = !_toque),
        child: Stack(
          fit: widget.preencher ? StackFit.expand : StackFit.loose,
          children: [
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: LfCores.superficie,
                borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
                border: Border.all(
                  color: arrastando
                      ? LfCores.primaria
                      : (ativo ? LfCores.primaria2.withValues(alpha: 0.55) : LfCores.borda),
                  width: arrastando ? 1.5 : 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  cabecalho,
                  Padding(
                    padding: const EdgeInsets.fromLTRB(LfMedidas.e16, 10, LfMedidas.e16, LfMedidas.e16),
                    child: widget.filho,
                  ),
                ],
              ),
            ),
            if (widget.personalizavel)
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: 16,
                child: IgnorePointer(
                  ignoring: !ativo,
                  child: Focus(
                    focusNode: _focoAlca,
                    onFocusChange: (v) => setState(() => _foco = v),
                    onKeyEvent: (_, e) {
                      if (e is! KeyDownEvent) return KeyEventResult.ignored;
                      if (e.logicalKey == LogicalKeyboardKey.arrowRight) {
                        _ir(idx + 1);
                        return KeyEventResult.handled;
                      }
                      if (e.logicalKey == LogicalKeyboardKey.arrowLeft) {
                        _ir(idx - 1);
                        return KeyEventResult.handled;
                      }
                      return KeyEventResult.ignored;
                    },
                    child: Semantics(
                      label: 'Tamanho do bloco ${widget.titulo}: ${widget.tamanho.rotulo}. Use as setas para mudar.',
                      slider: true,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.resizeLeftRight,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _focoAlca.requestFocus,
                          onHorizontalDragStart: (_) {
                            _focoAlca.requestFocus();
                            setState(() {
                              _arrastando = true;
                              _dx = 0;
                              _base = widget.tamanho.index;
                            });
                          },
                          onHorizontalDragUpdate: (d) {
                            _dx += d.delta.dx;
                            _ir(_base + (_dx / widget.passoPx).round());
                          },
                          onHorizontalDragEnd: (_) => setState(() => _arrastando = false),
                          child: Center(
                            child: AnimatedContainer(
                              duration: semAnimacao ? Duration.zero : const Duration(milliseconds: 100),
                              width: arrastando ? 5 : 4,
                              height: 44,
                              decoration: BoxDecoration(
                                color: alcaCor,
                                borderRadius: BorderRadius.circular(3),
                                boxShadow: _foco
                                    ? [
                                        BoxShadow(
                                          color: LfCores.primaria.withValues(alpha: 0.25),
                                          spreadRadius: 3,
                                        ),
                                      ]
                                    : null,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LfBotaoTam extends StatelessWidget {
  const _LfBotaoTam({
    required this.icone,
    required this.dica,
    required this.aoTocar,
    this.apagado = false,
  });
  final IconData icone;
  final String dica;
  final VoidCallback aoTocar;
  final bool apagado;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: dica,
        child: Semantics(
          button: true,
          label: dica,
          child: InkWell(
            onTap: aoTocar,
            borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
            child: SizedBox(
              width: LfMedidas.botaoPequeno,
              height: LfMedidas.botaoPequeno,
              child: Icon(
                icone,
                size: 16,
                color: apagado ? LfCores.textoFraco.withValues(alpha: 0.55) : LfCores.texto2,
              ),
            ),
          ),
        ),
      );
}

/// Estados do bloco redimensionável: repouso, mouse, arrastando, limite mínimo,
/// os três tamanhos e o celular (sem controles).
class LfFolhaEstadosRedim extends StatelessWidget {
  const LfFolhaEstadosRedim({super.key});

  @override
  Widget build(BuildContext context) {
    Widget bloco(LfEstadoAlca e, LfTamanhoBloco t, {int max = 3, bool pers = true}) => LfBlocoRedim(
          titulo: 'Hoje na empresa',
          descricao: 'Toda a empresa',
          icone: Icons.groups_outlined,
          tamanho: t,
          maxColunas: max,
          personalizavel: pers,
          forcado: e,
          aoMudar: (_) {},
          filho: const Text('Presentes, ainda não iniciou, ausentes e afastados.', style: LfTexto.corpo2),
        );
    Widget legenda(String t) => Padding(
          padding: const EdgeInsets.only(bottom: LfMedidas.e8),
          child: Text(t, style: LfTexto.forte),
        );
    Widget par(String t, Widget w) => Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [legenda(t), w],
          ),
        );
    return LfPagina(
      filhos: [
        const LfCabecalhoTela(
          titulo: 'Bloco redimensionável',
          descricao: 'Estados da alça e tamanhos. Padrão é o menor; não há tamanho livre.',
        ),
        const SizedBox(height: LfMedidas.e16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            par('1 · Repouso (sem controles)', bloco(LfEstadoAlca.repouso, LfTamanhoBloco.padrao)),
            const SizedBox(width: LfMedidas.e16),
            par('2 · Mouse em cima (alça e botões)', bloco(LfEstadoAlca.mouse, LfTamanhoBloco.padrao)),
            const SizedBox(width: LfMedidas.e16),
            par('3 · Arrastando (encaixa no próximo tamanho)', bloco(LfEstadoAlca.arrastando, LfTamanhoBloco.maior)),
          ],
        ),
        const SizedBox(height: LfMedidas.e20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            par('4 · Limite mínimo ("Esse é o menor tamanho")', bloco(LfEstadoAlca.limite, LfTamanhoBloco.padrao)),
            const SizedBox(width: LfMedidas.e16),
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  legenda('5 · Largo (3 colunas) com o mouse em cima'),
                  bloco(LfEstadoAlca.mouse, LfTamanhoBloco.largo),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: LfMedidas.e20),
        legenda('6 · Celular: uma coluna, sem alça nem botões'),
        Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(
            width: 340,
            child: bloco(LfEstadoAlca.repouso, LfTamanhoBloco.padrao, max: 1, pers: false),
          ),
        ),
      ],
    );
  }
}
