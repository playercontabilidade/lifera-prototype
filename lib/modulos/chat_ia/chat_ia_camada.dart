import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';
import 'bola_lira.dart';
import 'chat_ia_dados.dart';

(IconData, Color, Color) _estilo(AssuntoChat a) => switch (a) {
      AssuntoChat.ponto => (Icons.schedule_outlined, LfCores.primaria, LfCores.primaria50),
      AssuntoChat.empresa => (Icons.menu_book_outlined, LfCores.okTexto, LfCores.secundaria50),
      AssuntoChat.gestao => (Icons.insights_outlined, LfCores.avisoTexto, LfCores.humorNeutroFundo),
    };

Color _corTom(LfTom t) => switch (t) {
      LfTom.ok => LfCores.okTexto,
      LfTom.erro => LfCores.erroTexto,
      LfTom.aviso => LfCores.avisoTexto,
      _ => LfCores.texto2,
    };

String _donoDe(SessaoDemo s) => '${s.empresa.id}/${s.perfil.name}';

/// Camada do Chat IA sobre a área abaixo do topo da casca.
/// Só a bola e o painel recebem toques; o resto passa para a tela de baixo.
class ChatIaCamada extends StatefulWidget {
  const ChatIaCamada({super.key, this.noInicio = false});

  /// A apresentação da Lira só aparece no Início.
  final bool noInicio;

  @override
  State<ChatIaCamada> createState() => _ChatIaCamadaState();
}

class _Msg {
  const _Msg.eu(this.pergunta) : resposta = null;
  const _Msg.ia(this.resposta) : pergunta = null;
  final String? pergunta;
  final RespostaChat? resposta;
}

class _ChatIaCamadaState extends State<ChatIaCamada> {
  static const _bola = 68.0;
  static const _margem = 20.0;

  /// Posição relativa (0 a 1) dentro da área livre, para sobreviver ao redimensionamento.
  Offset _pos = const Offset(1, 1);
  bool _aberto = false;

  /// Apresentação ao lado da bola até ser fechada ou o chat ser aberto.
  bool _apresentar = true;
  bool _arrastando = false;
  bool _pensando = false;
  bool _teclado = false;
  bool _porClique = false;
  Timer? _espera;
  final _msgs = <_Msg>[];
  final _campo = TextEditingController();
  final _foco = FocusNode();
  final _focoBola = FocusNode();
  final _focoPainel = FocusNode(skipTraversal: true);
  final _rolagem = ScrollController();
  late SessaoDemo _s;
  String? _dono;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _s = context.sessao;
    final dono = _donoDe(_s);
    if (_dono != null && _dono != dono) _limpar();
    _dono = dono;
  }

  @override
  void dispose() {
    _espera?.cancel();
    _campo.dispose();
    _foco.dispose();
    _focoBola.dispose();
    _focoPainel.dispose();
    _rolagem.dispose();
    super.dispose();
  }

  void _limpar() {
    _espera?.cancel();
    _msgs.clear();
    _pensando = false;
    _campo.clear();
  }

  void _alternar({required bool teclado}) {
    _teclado = teclado;
    setState(() {
      _aberto = !_aberto;
      _apresentar = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!_aberto && !_focoBola.hasFocus) _porClique = !_teclado;
      (_aberto ? _foco : _focoBola).requestFocus();
    });
  }

  void _perguntar(String texto) {
    final t = texto.trim();
    if (t.isEmpty || _pensando) return;
    final r = responderChat(_s, t);
    setState(() {
      _msgs.add(_Msg.eu(t));
      _pensando = true;
      _campo.clear();
    });
    _descer();
    _espera = Timer(const Duration(milliseconds: 1100), () {
      if (!mounted) return;
      setState(() {
        // A troca de perfil ou empresa pode chegar antes do próximo quadro.
        if (_donoDe(_s) != _dono) {
          _dono = _donoDe(_s);
          _limpar();
          return;
        }
        _msgs.add(_Msg.ia(r));
        _pensando = false;
      });
      _descer();
    });
  }

  void _descer() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _rolagem.hasClients) {
          _rolagem.animateTo(_rolagem.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
        }
      });

  void _mover(Offset d, Size livre) => setState(() {
        _pos = Offset(
          (_pos.dx + d.dx / math.max(1, livre.width)).clamp(0.0, 1.0),
          (_pos.dy + d.dy / math.max(1, livre.height)).clamp(0.0, 1.0),
        );
      });

  KeyEventResult _tecla(KeyEvent e, Size livre) {
    if (e is KeyUpEvent) return KeyEventResult.ignored;
    final k = e.logicalKey;
    if (!_teclado) setState(() => _teclado = true);
    if (k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.numpadEnter || k == LogicalKeyboardKey.space) {
      if (e is KeyDownEvent) _alternar(teclado: true);
      return KeyEventResult.handled;
    }
    final d = {
      LogicalKeyboardKey.arrowLeft: const Offset(-40, 0),
      LogicalKeyboardKey.arrowRight: const Offset(40, 0),
      LogicalKeyboardKey.arrowUp: const Offset(0, -40),
      LogicalKeyboardKey.arrowDown: const Offset(0, 40),
    }[k];
    if (d == null) return KeyEventResult.ignored;
    _mover(d, livre);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final tela = MediaQuery.sizeOf(context).width;
    final celular = tela < LfMedidas.pontoCelular;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () {
          if (_aberto) _alternar(teclado: true);
        },
      },
      child: LayoutBuilder(
        builder: (context, c) {
          final area = Rect.fromLTRB(_margem, _margem, c.maxWidth - _margem, c.maxHeight - _margem);
          final livre = Size(area.width - _bola, area.height - _bola);
          final bola = Rect.fromLTWH(area.left + _pos.dx * livre.width, area.top + _pos.dy * livre.height, _bola, _bola);

          Rect painel;
          if (celular) {
            painel = Rect.fromLTRB(8, 8, c.maxWidth - 8, c.maxHeight - 8);
          } else {
            final largo = tela >= LfMedidas.pontoLargo;
            final w = largo ? LfMedidas.painelTeto : 400.0;
            final h = math.min(largo ? 740.0 : 700.0, area.height);
            // Abre ao lado da bola, no lado com mais espaço, alinhado à borda mais próxima.
            final x = _pos.dx > 0.5 ? bola.left - 12 - w : bola.right + 12;
            final y = (_pos.dy > 0.5 ? bola.bottom - h : bola.top).clamp(area.top, math.max(area.top, area.bottom - h)).toDouble();
            painel = Rect.fromLTWH(x.clamp(area.left, math.max(area.left, area.right - w)).toDouble(), y, w, h);
          }

          return Stack(
            children: [
              if (_aberto)
                Positioned.fromRect(
                  rect: painel,
                  child: Focus(focusNode: _focoPainel, child: _painel(s)),
                ),
              if (_apresentar && widget.noInicio && !_arrastando)
                Positioned.fill(
                  child: CustomSingleChildLayout(
                    delegate: _AoLadoDaBola(bola, area, aEsquerda: _pos.dx > 0.5),
                    child: _Apresentacao(
                      aoAbrir: () => _alternar(teclado: false),
                      aoFechar: () => setState(() => _apresentar = false),
                    ),
                  ),
                ),
              if (!(celular && _aberto))
                Positioned.fromRect(
                  rect: bola,
                  child: Focus(
                    focusNode: _focoBola,
                    onKeyEvent: (_, e) => _tecla(e, livre),
                    onFocusChange: (tem) => setState(() {
                      // Foco que chegou sem clique veio do teclado: mostra o anel.
                      if (tem && !_porClique) _teclado = true;
                      _porClique = false;
                    }),
                    child: Semantics(
                      button: true,
                      label: _aberto ? 'Fechar Lira' : 'Abrir Lira. Arraste ou use as setas para mover.',
                      onTap: () => _alternar(teclado: _teclado),
                      child: MouseRegion(
                        cursor: _arrastando ? SystemMouseCursors.grabbing : SystemMouseCursors.click,
                        child: GestureDetector(
                          key: const ValueKey('chat-ia-bola'),
                          behavior: HitTestBehavior.opaque,
                          dragStartBehavior: DragStartBehavior.down,
                          onTap: () => _alternar(teclado: false),
                          onPanStart: (_) => setState(() => _arrastando = true),
                          onPanUpdate: (d) => _mover(d.delta, livre),
                          onPanEnd: (_) => setState(() => _arrastando = false),
                          onPanCancel: () => setState(() => _arrastando = false),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: _focoBola.hasFocus && _teclado ? Border.all(color: LfCores.texto, width: 2) : null,
                            ),
                            child: BolaLira(
                              tamanho: _bola,
                              agitada: _arrastando || _pensando,
                              icone: _aberto ? Icons.close : Icons.chat_bubble_outline,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _painel(SessaoDemo s) {
    return Container(
      key: const ValueKey('chat-ia-painel'),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: LfCores.superficie,
        borderRadius: BorderRadius.circular(LfMedidas.cantoModal),
        border: Border.all(color: LfCores.borda),
        boxShadow: const [BoxShadow(color: LfCores.barreiraLeve, blurRadius: 28, offset: Offset(0, 10))],
      ),
      child: Material(
        color: LfCores.superficie,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: LfCores.primaria,
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Lira', style: LfTexto.tituloTela.copyWith(fontSize: 17, color: LfCores.superficie)),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(Icons.lock_outline, size: 13, color: LfCores.sobreCapaTexto2),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(escopoChat(s.perfil), style: LfTexto.rotulo.copyWith(color: LfCores.sobreCapaTexto2)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (_msgs.isNotEmpty)
                    LfBotaoIcone(
                      icone: Icons.add_comment_outlined,
                      dica: 'Nova conversa',
                      cor: LfCores.superficie,
                      aoTocar: () => setState(_limpar),
                    ),
                  Focus(
                    canRequestFocus: false,
                    skipTraversal: true,
                    child: Builder(
                      builder: (botao) => LfBotaoIcone(
                        icone: Icons.keyboard_arrow_down,
                        dica: 'Minimizar',
                        cor: LfCores.superficie,
                        // O clique não dá foco ao botão; se ele tem foco, veio do teclado.
                        aoTocar: () => _alternar(teclado: Focus.of(botao).hasFocus),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: _rolagem,
                padding: const EdgeInsets.all(16),
                child: _msgs.isEmpty ? _sugestoes(s) : _conversa(),
              ),
            ),
            const Divider(height: 1, color: LfCores.borda),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        // Moldura própria: garante os mesmos 40 px do botão Enviar.
                        child: ListenableBuilder(
                          listenable: _foco,
                          builder: (_, campo) => Container(
                            key: const ValueKey('chat-ia-campo'),
                            height: LfMedidas.campo,
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: LfCores.superficie,
                              borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
                              border: Border.all(color: _foco.hasFocus ? LfCores.primaria : LfCores.bordaForte),
                              boxShadow: _foco.hasFocus ? const [BoxShadow(color: LfCores.foco, spreadRadius: 3)] : null,
                            ),
                            child: campo,
                          ),
                          child: TextField(
                            controller: _campo,
                            focusNode: _foco,
                            style: LfTexto.corpo,
                            textInputAction: TextInputAction.send,
                            // Clique em outro ponto do painel solta o campo, mas o Esc continua na camada.
                            onTapOutside: (e) {
                              final toqueNativo = !kIsWeb && e.kind == PointerDeviceKind.touch;
                              if (toqueNativo && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS)) return;
                              _focoPainel.rect.contains(e.position) ? _focoPainel.requestFocus() : _foco.unfocus();
                            },
                            // Sem o comportamento padrão, que tira o foco do campo ao enviar.
                            onEditingComplete: () {},
                            onSubmitted: (t) {
                              _perguntar(t);
                              _foco.requestFocus();
                            },
                            decoration: InputDecoration(
                              hintText: 'Escreva sua pergunta',
                              hintStyle: LfTexto.corpo.copyWith(color: LfCores.texto2),
                              isCollapsed: true,
                              filled: false,
                              constraints: const BoxConstraints(),
                              contentPadding: EdgeInsets.zero,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ValueListenableBuilder(
                        valueListenable: _campo,
                        builder: (_, v, _) {
                          final pode = v.text.trim().isNotEmpty && !_pensando;
                          return SizedBox(
                            width: LfMedidas.campo,
                            height: LfMedidas.campo,
                            child: IconButton.filled(
                              tooltip: 'Enviar',
                              onPressed: pode ? () => _perguntar(_campo.text) : null,
                              style: IconButton.styleFrom(
                                backgroundColor: LfCores.primaria,
                                foregroundColor: LfCores.superficie,
                                disabledBackgroundColor: LfCores.regra,
                                disabledForegroundColor: LfCores.texto2,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa)),
                              ),
                              icon: const Icon(Icons.send_outlined, size: 18),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text('Respostas geradas por IA. Confira a fonte antes de decidir.', style: LfTexto.legenda),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sugestoes(SessaoDemo s) {
    final ps = perguntasChat(s);
    List<Widget> itens(AssuntoChat a) => [for (final p in ps.where((p) => p.assunto == a)) _Sugestao(p, () => _perguntar(p.texto))];
    final gestao = itens(AssuntoChat.gestao);
    final ponto = itens(AssuntoChat.ponto);
    final empresa = itens(AssuntoChat.empresa);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (gestao.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 10, 2),
            decoration: const BoxDecoration(
              color: LfCores.superficie,
              border: Border(
                left: BorderSide(color: LfCores.aviso, width: 3),
                top: BorderSide(color: LfCores.borda),
                right: BorderSide(color: LfCores.borda),
                bottom: BorderSide(color: LfCores.borda),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Só para a gestão', style: LfTexto.forte.copyWith(fontSize: 13, color: LfCores.avisoTexto)),
                const SizedBox(height: 8),
                ...gestao,
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (ponto.isNotEmpty) ...[const LfTituloGrupo('Meu ponto'), ...ponto],
        if (empresa.isNotEmpty) ...[const LfTituloGrupo('Políticas e comunicados', topo: 8), ...empresa],
      ],
    );
  }

  Widget _conversa() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: Text('Hoje', style: LfTexto.rotulo)),
          const SizedBox(height: 12),
          for (final m in _msgs)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: m.pergunta != null
                  ? Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        margin: const EdgeInsets.only(left: 48),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(color: LfCores.primaria, borderRadius: BorderRadius.circular(LfMedidas.cantoKpi)),
                        child: Text(m.pergunta!, style: LfTexto.corpo.copyWith(color: LfCores.superficie)),
                      ),
                    )
                  : _Resposta(m.resposta!),
            ),
          if (_pensando)
            const Row(
              children: [
                BolaLira(tamanho: 28, agitada: true),
                SizedBox(width: 8),
                Text('Buscando a resposta…', style: LfTexto.corpo2),
              ],
            ),
        ],
      );
}

/// Põe a apresentação ao lado da bola, centrada nela e presa à área.
class _AoLadoDaBola extends SingleChildLayoutDelegate {
  const _AoLadoDaBola(this.bola, this.area, {required this.aEsquerda});
  static const _vao = 8.0;
  final Rect bola;
  final Rect area;
  final bool aEsquerda;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final espaco = (aEsquerda ? bola.left - area.left : area.right - bola.right) - _vao;
    return BoxConstraints(maxWidth: espaco.clamp(0.0, 300.0), maxHeight: math.max(0, area.height));
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(
        aEsquerda ? bola.left - _vao - childSize.width : bola.right + _vao,
        (bola.center.dy - childSize.height / 2).clamp(area.top, math.max(area.top, area.bottom - childSize.height)).toDouble(),
      );

  @override
  bool shouldRelayout(_AoLadoDaBola old) => old.bola != bola || old.area != area || old.aEsquerda != aEsquerda;
}

class _Apresentacao extends StatelessWidget {
  const _Apresentacao({required this.aoAbrir, required this.aoFechar});
  final VoidCallback aoAbrir;
  final VoidCallback aoFechar;

  @override
  Widget build(BuildContext context) {
    final canto = BorderRadius.circular(LfMedidas.cantoModal);
    return DecoratedBox(
      key: const ValueKey('chat-ia-apresentacao'),
      decoration: BoxDecoration(
        borderRadius: canto,
        boxShadow: const [BoxShadow(color: LfCores.barreiraLeve, blurRadius: 16, offset: Offset(0, 6))],
      ),
      child: Material(
        color: LfCores.superficie,
        shape: RoundedRectangleBorder(borderRadius: canto, side: const BorderSide(color: LfCores.borda)),
        child: InkWell(
          borderRadius: canto,
          // A bola já é o controle acessível para abrir o chat.
          canRequestFocus: false,
          onTap: aoAbrir,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 4, 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Flexible(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      'Oi! Eu sou a Lira, sua parceira de RH aqui no Lifera. Como posso facilitar seu dia hoje?',
                      style: LfTexto.corpo,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                LfBotaoIcone(icone: Icons.close, dica: 'Fechar apresentação da Lira', aoTocar: aoFechar),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Sugestao extends StatelessWidget {
  const _Sugestao(this.p, this.aoTocar);
  final PerguntaChat p;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final (_, cor, fundo) = _estilo(p.assunto);
    final icone = switch (p.id) {
      'ind' => Icons.insights_outlined,
      'pend' => Icons.task_alt,
      'banco' => Icons.hourglass_empty,
      'ferias' => Icons.beach_access_outlined,
      'ajuste' => Icons.campaign_outlined,
      'conduta' => Icons.gavel_outlined,
      _ => Icons.schedule_outlined,
    };
    final forma = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
      side: const BorderSide(color: LfCores.borda),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: LfCores.superficie,
        shape: forma,
        child: InkWell(
          customBorder: forma,
          hoverColor: LfCores.superficie2,
          onTap: aoTocar,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(color: fundo, borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta)),
                  child: Icon(icone, size: 16, color: cor),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(p.texto, style: LfTexto.corpo)),
                const Icon(Icons.chevron_right, size: 18, color: LfCores.texto2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Resposta extends StatelessWidget {
  const _Resposta(this.r);
  final RespostaChat r;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: LfCores.superficie2,
        borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
        border: Border.all(color: LfCores.regra),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(r.texto, style: LfTexto.corpo),
          if (r.linhas.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: LfCores.superficie,
                borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
                border: Border.all(color: LfCores.borda),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < r.linhas.length; i++) ...[
                    if (i > 0) const Divider(height: 1, color: LfCores.regra),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(r.linhas[i].rotulo, style: LfTexto.corpo2.copyWith(color: LfCores.texto)),
                                if (r.linhas[i].nota != null)
                                  Text(r.linhas[i].nota!, style: LfTexto.rotulo.copyWith(color: _corTom(r.linhas[i].tom))),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            flex: r.linhas[i].nota == null ? 1 : 0,
                            child: Align(
                              alignment: Alignment.centerRight,
                              widthFactor: r.linhas[i].nota == null ? null : 1,
                              child: Text(
                                r.linhas[i].valor,
                                textAlign: TextAlign.right,
                                style: LfTexto.forte.copyWith(fontSize: 13, fontFeatures: const [FontFeature.tabularFigures()]),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (r.fonte != null) ...[
            const SizedBox(height: 10),
            Align(alignment: Alignment.centerLeft, child: _selo()),
          ],
        ],
      ),
    );
  }

  Widget _selo() {
    final (icone, cor, fundo) = r.assunto == null ? (Icons.info_outline, LfCores.texto2, LfCores.regra) : _estilo(r.assunto!);
    return LfSelo(texto: 'Fonte: ${r.fonte}', icone: icone, cor: cor, fundo: fundo);
  }
}
