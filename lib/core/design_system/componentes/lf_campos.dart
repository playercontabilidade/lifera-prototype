import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../lf_tokens.dart';

/// Moldura comum dos campos (C8): borda 1px que escurece com o mouse e halo de 3px no foco.
/// Erro deixa borda e halo em `erro`. Desabilitado usa fundo `superficie2`.
class _MolduraCampo extends StatefulWidget {
  const _MolduraCampo({required this.construir, this.erro = false, this.habilitado = true});

  /// Recebe a cor da borda do momento (o campo desenha a própria borda com ela).
  final Widget Function(BuildContext context, Color borda) construir;
  final bool erro;
  final bool habilitado;

  @override
  State<_MolduraCampo> createState() => _MolduraCampoState();
}

class _MolduraCampoState extends State<_MolduraCampo> {
  bool _mouse = false;
  bool _foco = false;

  @override
  Widget build(BuildContext context) {
    final borda = widget.erro
        ? LfCores.erro
        : !widget.habilitado
            ? LfCores.borda
            : _foco
                ? LfCores.primaria2
                : _mouse
                    ? LfCores.bordaForte
                    : LfCores.borda;
    final halo = _foco && widget.habilitado ? (widget.erro ? LfCores.erro.withValues(alpha: .15) : LfCores.foco) : null;
    return MouseRegion(
      onEnter: (_) => setState(() => _mouse = true),
      onExit: (_) => setState(() => _mouse = false),
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (v) => setState(() => _foco = v),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
            boxShadow: [if (halo != null) BoxShadow(color: halo, spreadRadius: 3, blurRadius: 0)],
          ),
          child: widget.construir(context, borda),
        ),
      ),
    );
  }
}

OutlineInputBorder _bordaCampo(Color cor) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
      borderSide: BorderSide(color: cor),
    );

/// Bordas do `InputDecoration` todas na cor que a moldura escolheu.
InputDecoration _comBorda(InputDecoration d, Color cor) => d.copyWith(
      border: _bordaCampo(cor),
      enabledBorder: _bordaCampo(cor),
      focusedBorder: _bordaCampo(cor),
      disabledBorder: _bordaCampo(cor),
    );

Widget _rotuloCampo(String rotulo, bool obrigatorio) => Text.rich(
      TextSpan(text: rotulo, children: [
        if (obrigatorio) const TextSpan(text: ' *', style: TextStyle(color: LfCores.erro)),
      ]),
      style: LfTexto.rotulo.copyWith(fontWeight: FontWeight.w600, color: LfCores.texto),
    );

/// Campo de texto com rótulo visível em cima. Altura 40; várias linhas começa com 88 e cresce.
/// [ajuda] aparece embaixo; com erro de validação, a mensagem toma o lugar dela.
class LfCampo extends StatefulWidget {
  const LfCampo({
    super.key,
    required this.rotulo,
    this.controlador,
    this.dica,
    this.ajuda,
    this.linhas = 1,
    this.validador,
    this.obrigatorio = false,
    this.aoMudar,
  });

  final String rotulo;
  final TextEditingController? controlador;
  final String? dica;
  final String? ajuda;
  final int linhas;
  final String? Function(String?)? validador;
  final bool obrigatorio;
  final ValueChanged<String>? aoMudar;

  @override
  State<LfCampo> createState() => _LfCampoState();
}

class _LfCampoState extends State<LfCampo> {
  TextEditingController? _proprio;
  TextEditingController get _ctrl => widget.controlador ?? (_proprio ??= TextEditingController());

  @override
  void dispose() {
    _proprio?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _rotuloCampo(widget.rotulo, widget.obrigatorio),
        const SizedBox(height: 6),
        FormField<String>(
          initialValue: _ctrl.text,
          validator: widget.validador == null ? null : (_) => widget.validador!(_ctrl.text),
          builder: (estado) {
            final erro = estado.errorText;
            final baixo = erro ?? widget.ajuda;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _MolduraCampo(
                  erro: erro != null,
                  // TextFormField sem validador próprio: a validação fica no FormField de fora,
                  // que desenha a ajuda/erro embaixo e avisa a moldura.
                  construir: (context, borda) => TextFormField(
                    controller: _ctrl,
                    minLines: widget.linhas,
                    maxLines: widget.linhas == 1 ? 1 : widget.linhas + 4,
                    onChanged: (v) {
                      estado.didChange(v);
                      widget.aoMudar?.call(v);
                    },
                    style: LfTexto.corpo,
                    decoration: _comBorda(
                      InputDecoration(
                        hintText: widget.dica,
                        constraints: widget.linhas > 1 ? const BoxConstraints(minHeight: 88) : null,
                      ),
                      borda,
                    ),
                  ),
                ),
                if (baixo != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    baixo,
                    style: TextStyle(fontSize: 12, color: erro != null ? LfCores.erroTexto : LfCores.texto2),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Campo de data com máscara dd/mm/aaaa e calendário.
class LfCampoData extends StatelessWidget {
  const LfCampoData({
    super.key,
    required this.rotulo,
    required this.controlador,
    this.obrigatorio = false,
    this.aoMudar,
    this.primeira,
    this.ultima,
  });

  final String rotulo;
  final TextEditingController controlador;
  final bool obrigatorio;
  final ValueChanged<String>? aoMudar;
  final DateTime? primeira;
  final DateTime? ultima;

  static String formatar(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  static DateTime? ler(String t) {
    final m = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$').firstMatch(t);
    if (m == null) return null;
    final d = DateTime(int.parse(m[3]!), int.parse(m[2]!), int.parse(m[1]!));
    return d.day == int.parse(m[1]!) && d.month == int.parse(m[2]!) ? d : null;
  }

  Future<void> _abrir(BuildContext context) async {
    final atual = ler(controlador.text) ?? DateTime.now();
    final escolhida = await showDatePicker(
      context: context,
      initialDate: atual,
      firstDate: primeira ?? DateTime(1940),
      lastDate: ultima ?? DateTime(2100),
      locale: const Locale('pt', 'BR'),
      helpText: 'Selecione a data',
      cancelText: 'Cancelar',
      confirmText: 'Confirmar',
    );
    if (escolhida == null) return;
    controlador.text = formatar(escolhida);
    aoMudar?.call(controlador.text);
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text.rich(
          TextSpan(text: rotulo, children: [if (obrigatorio) const TextSpan(text: ' *', style: TextStyle(color: LfCores.erro))]),
          style: LfTexto.rotulo.copyWith(fontWeight: FontWeight.w600, color: LfCores.texto),
        ),
        const SizedBox(height: 6),
        _MolduraCampo(
          construir: (context, borda) => TextFormField(
            controller: controlador,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, _MascaraData()],
            onChanged: aoMudar,
            style: LfTexto.corpo,
            decoration: _comBorda(
              InputDecoration(
                hintText: 'dd/mm/aaaa',
                suffixIcon: IconButton(
                  tooltip: 'Abrir calendário',
                  icon: const Icon(Icons.calendar_today_outlined, size: 16, color: LfCores.texto2),
                  onPressed: () => _abrir(context),
                ),
              ),
              borda,
            ),
          ),
        ),
      ]);
}

class _MascaraData extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue antigo, TextEditingValue novo) {
    final d = novo.text.replaceAll(RegExp(r'\D'), '');
    final c = d.length > 8 ? d.substring(0, 8) : d;
    final b = StringBuffer();
    for (var i = 0; i < c.length; i++) {
      if (i == 2 || i == 4) b.write('/');
      b.write(c[i]);
    }
    final t = b.toString();
    return TextEditingValue(text: t, selection: TextSelection.collapsed(offset: t.length));
  }
}

/// Campo de busca: lupa à esquerda, limpar à direita. Altura 40.
class LfBusca extends StatefulWidget {
  const LfBusca({
    super.key,
    required this.dica,
    required this.aoMudar,
    this.largura,
    this.compacta = false,
    this.autofoco = false,
    this.focusNode,
  });

  /// Altura 32 (como o botão pequeno), para caber ao lado de [LfAbas].
  final bool compacta;
  final String dica;
  final ValueChanged<String> aoMudar;
  final double? largura;
  final bool autofoco;
  final FocusNode? focusNode;

  @override
  State<LfBusca> createState() => _LfBuscaState();
}

class _LfBuscaState extends State<LfBusca> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.largura,
      height: widget.compacta ? LfMedidas.botaoPequeno : LfMedidas.campo,
      child: _MolduraCampo(
        construir: (context, borda) => TextField(
          controller: _ctrl,
          focusNode: widget.focusNode,
          autofocus: widget.autofoco,
          expands: true,
          maxLines: null,
          textAlignVertical: TextAlignVertical.center,
          onChanged: (v) {
            setState(() {});
            widget.aoMudar(v);
          },
          style: LfTexto.corpo,
          decoration: _comBorda(
            InputDecoration(
              hintText: widget.dica,
              prefixIcon: const Icon(Icons.search, size: 18, color: LfCores.textoFraco),
              prefixIconConstraints: const BoxConstraints(minWidth: 36),
              suffixIcon: _ctrl.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Limpar busca',
                      icon: const Icon(Icons.close, size: 16, color: LfCores.textoFraco),
                      onPressed: () {
                        _ctrl.clear();
                        setState(() {});
                        widget.aoMudar('');
                      },
                    ),
            ),
            borda,
          ),
        ),
      ),
    );
  }
}

/// Seleção com altura 40. Acima de 7 opções vira campo com busca (popover ancorado embaixo);
/// [comBusca] força ligado ou desligado. [compacto] (28) nunca tem busca.
class LfSelecao<T> extends StatelessWidget {
  const LfSelecao({
    super.key,
    required this.valor,
    required this.opcoes,
    required this.rotuloDe,
    required this.aoMudar,
    this.rotulo,
    this.largura,
    this.compacto = false,
    this.escuro = false,
    this.habilitado = true,
    this.comBusca,
  });

  final T valor;
  final List<T> opcoes;
  final String Function(T) rotuloDe;
  final ValueChanged<T> aoMudar;
  final String? rotulo;
  final double? largura;
  final bool compacto;
  final bool escuro;
  final bool habilitado;

  /// `null` = automático (busca com mais de 7 opções).
  final bool? comBusca;

  bool get _temBusca => !compacto && (comBusca ?? opcoes.length > 7);

  @override
  Widget build(BuildContext context) {
    final altura = compacto ? 28.0 : LfMedidas.campo;
    final Widget campo;
    if (_temBusca) {
      campo = _SelecaoComBusca<T>(
        valor: valor,
        opcoes: opcoes,
        rotuloDe: rotuloDe,
        aoMudar: aoMudar,
        largura: largura,
        escuro: escuro,
        habilitado: habilitado,
      );
    } else {
      campo = _MolduraCampo(
        habilitado: habilitado,
        construir: (context, borda) => Container(
          width: largura,
          height: altura,
          padding: const EdgeInsets.only(left: 10, right: 4),
          decoration: BoxDecoration(
            color: habilitado ? LfCores.superficie : LfCores.superficie2,
            borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
            border: Border.all(color: escuro && borda == LfCores.borda ? LfCores.notaBorda : borda),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: valor,
              isExpanded: largura != null,
              isDense: true,
              icon: Icon(Icons.expand_more, size: 18, color: habilitado ? LfCores.texto2 : LfCores.textoFraco),
              borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
              style: (compacto ? LfTexto.rotulo : LfTexto.corpo).copyWith(color: habilitado ? LfCores.texto : LfCores.textoFraco),
              items: [
                for (final o in opcoes) DropdownMenuItem(value: o, child: Text(rotuloDe(o), overflow: TextOverflow.ellipsis)),
              ],
              onChanged: habilitado
                  ? (v) {
                      if (v != null) aoMudar(v);
                    }
                  : null,
            ),
          ),
        ),
      );
    }
    final nome = rotulo;
    if (nome == null) return campo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(nome, style: LfTexto.rotulo.copyWith(fontWeight: FontWeight.w600, color: LfCores.texto)),
        const SizedBox(height: 6),
        campo,
      ],
    );
  }
}

/// Seleção longa: o campo abre um popover com busca, lista com rolagem e teclado (↑ ↓ Enter Esc).
class _SelecaoComBusca<T> extends StatefulWidget {
  const _SelecaoComBusca({
    required this.valor,
    required this.opcoes,
    required this.rotuloDe,
    required this.aoMudar,
    required this.largura,
    required this.escuro,
    required this.habilitado,
  });

  final T valor;
  final List<T> opcoes;
  final String Function(T) rotuloDe;
  final ValueChanged<T> aoMudar;
  final double? largura;
  final bool escuro;
  final bool habilitado;

  @override
  State<_SelecaoComBusca<T>> createState() => _SelecaoComBuscaState<T>();
}

class _SelecaoComBuscaState<T> extends State<_SelecaoComBusca<T>> {
  static const _alturaOpcao = 36.0;
  final _portal = OverlayPortalController();
  final _elo = LayerLink();
  final _grupo = Object();
  final _focoCampo = FocusNode();
  final _focoBusca = FocusNode();
  final _rolagem = ScrollController();
  String _filtro = '';
  int _marcada = 0;
  double _larguraPopover = 240;

  List<T> get _filtradas {
    final f = _filtro.trim().toLowerCase();
    if (f.isEmpty) return widget.opcoes;
    return [for (final o in widget.opcoes) if (widget.rotuloDe(o).toLowerCase().contains(f)) o];
  }

  @override
  void initState() {
    super.initState();
    _focoBusca.onKeyEvent = _teclaNaBusca;
  }

  @override
  void dispose() {
    _focoCampo.dispose();
    _focoBusca.dispose();
    _rolagem.dispose();
    super.dispose();
  }

  void _abrir() {
    if (!widget.habilitado || _portal.isShowing) return;
    final caixa = context.findRenderObject() as RenderBox?;
    final w = caixa?.hasSize == true ? caixa!.size.width : 240.0;
    setState(() {
      _larguraPopover = w < 240 ? 240 : w;
      _filtro = '';
      final i = widget.opcoes.indexOf(widget.valor);
      _marcada = i < 0 ? 0 : i;
    });
    _portal.show();
    // O autofocus não age quando o campo já tem o foco do escopo; pede o foco da busca à mão.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _focoBusca.requestFocus();
      _mostrarMarcada();
    });
  }

  void _fechar() {
    if (!_portal.isShowing) return;
    _portal.hide();
    _focoCampo.requestFocus();
    setState(() {});
  }

  void _escolher(T o) {
    widget.aoMudar(o);
    _fechar();
  }

  void _mostrarMarcada() {
    if (!_rolagem.hasClients) return;
    final topo = _marcada * _alturaOpcao;
    final vista = _rolagem.position.viewportDimension;
    final atual = _rolagem.offset;
    if (topo < atual) {
      _rolagem.jumpTo(topo);
    } else if (topo + _alturaOpcao > atual + vista) {
      _rolagem.jumpTo((topo + _alturaOpcao - vista).clamp(0, _rolagem.position.maxScrollExtent));
    }
  }

  KeyEventResult _teclaNaBusca(FocusNode no, KeyEvent e) {
    if (e is! KeyDownEvent && e is! KeyRepeatEvent) return KeyEventResult.ignored;
    final lista = _filtradas;
    if (e.logicalKey == LogicalKeyboardKey.escape) {
      _fechar();
      return KeyEventResult.handled;
    }
    if (e.logicalKey == LogicalKeyboardKey.arrowDown && lista.isNotEmpty) {
      setState(() => _marcada = (_marcada + 1).clamp(0, lista.length - 1));
      _mostrarMarcada();
      return KeyEventResult.handled;
    }
    if (e.logicalKey == LogicalKeyboardKey.arrowUp && lista.isNotEmpty) {
      setState(() => _marcada = (_marcada - 1).clamp(0, lista.length - 1));
      _mostrarMarcada();
      return KeyEventResult.handled;
    }
    if ((e.logicalKey == LogicalKeyboardKey.enter || e.logicalKey == LogicalKeyboardKey.numpadEnter) && lista.isNotEmpty) {
      _escolher(lista[_marcada.clamp(0, lista.length - 1)]);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  KeyEventResult _teclaNoCampo(FocusNode no, KeyEvent e) {
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.space || k == LogicalKeyboardKey.arrowDown) {
      _abrir();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Widget _popover() {
    final lista = _filtradas;
    return TapRegion(
      groupId: _grupo,
      onTapOutside: (_) => _fechar(),
      child: Container(
        width: _larguraPopover,
        constraints: const BoxConstraints(maxHeight: 320),
        decoration: BoxDecoration(
          color: LfCores.superficie,
          borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
          border: Border.all(color: LfCores.borda),
          boxShadow: const [BoxShadow(color: LfCores.sombra, blurRadius: 24, offset: Offset(0, 8))],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(6),
                child: LfBusca(
                  compacta: true,
                  dica: 'Buscar',
                  autofoco: true,
                  focusNode: _focoBusca,
                  aoMudar: (v) => setState(() {
                    _filtro = v;
                    _marcada = 0;
                  }),
                ),
              ),
              if (lista.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Text('Nenhuma opção', style: LfTexto.corpo2.copyWith(fontSize: 13, color: LfCores.texto2)),
                )
              else
                Flexible(
                  child: ListView.builder(
                    controller: _rolagem,
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(6, 0, 6, 6),
                    itemCount: lista.length,
                    itemExtent: _alturaOpcao,
                    itemBuilder: (_, i) => _OpcaoSelecao(
                      texto: widget.rotuloDe(lista[i]),
                      selecionada: lista[i] == widget.valor,
                      marcada: i == _marcada,
                      aoPassar: () => setState(() => _marcada = i),
                      aoTocar: () => _escolher(lista[i]),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hab = widget.habilitado;
    return CompositedTransformTarget(
      link: _elo,
      child: OverlayPortal(
        controller: _portal,
        overlayChildBuilder: (_) => Positioned(
          left: 0,
          top: 0,
          child: CompositedTransformFollower(
            link: _elo,
            targetAnchor: Alignment.bottomLeft,
            offset: const Offset(0, 4),
            child: _popover(),
          ),
        ),
        child: TapRegion(
          groupId: _grupo,
          child: _MolduraCampo(
            habilitado: hab,
            construir: (context, borda) => Focus(
              focusNode: _focoCampo,
              canRequestFocus: hab,
              onKeyEvent: _teclaNoCampo,
              child: Semantics(
                button: true,
                enabled: hab,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _portal.isShowing ? _fechar() : _abrir(),
                  child: MouseRegion(
                    cursor: hab ? SystemMouseCursors.click : SystemMouseCursors.basic,
                    child: Container(
                      width: widget.largura,
                      height: LfMedidas.campo,
                      padding: const EdgeInsets.only(left: 10, right: 4),
                      decoration: BoxDecoration(
                        color: hab ? LfCores.superficie : LfCores.superficie2,
                        borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
                        border: Border.all(
                          color: _portal.isShowing ? LfCores.primaria2 : (widget.escuro && borda == LfCores.borda ? LfCores.notaBorda : borda),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: widget.largura == null ? MainAxisSize.min : MainAxisSize.max,
                        children: [
                          Flexible(
                            fit: widget.largura == null ? FlexFit.loose : FlexFit.tight,
                            child: Text(
                              widget.rotuloDe(widget.valor),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: LfTexto.corpo.copyWith(color: hab ? LfCores.texto : LfCores.textoFraco),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(Icons.expand_more, size: 18, color: hab ? LfCores.texto2 : LfCores.textoFraco),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OpcaoSelecao extends StatelessWidget {
  const _OpcaoSelecao({
    required this.texto,
    required this.selecionada,
    required this.marcada,
    required this.aoPassar,
    required this.aoTocar,
  });

  final String texto;
  final bool selecionada;
  final bool marcada;
  final VoidCallback aoPassar;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => aoPassar(),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: aoTocar,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: marcada ? LfCores.primaria50 : null,
              borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta),
            ),
            child: Row(children: [
              Expanded(
                child: Text(
                  texto,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    color: selecionada ? LfCores.primaria : LfCores.texto,
                    fontWeight: selecionada ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
              if (selecionada) const Icon(Icons.check, size: 16, color: LfCores.primaria),
            ]),
          ),
        ),
      );
}

/// Filtro em chip: altura 32, canto 6; ativo com fundo primaria50 e borda primaria.
class LfFiltroChip extends StatelessWidget {
  const LfFiltroChip({super.key, required this.rotulo, required this.ativo, required this.aoTocar, this.contagem});

  final String rotulo;
  final bool ativo;
  final VoidCallback aoTocar;
  final int? contagem;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: ativo,
      child: InkWell(
        onTap: aoTocar,
        borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: ativo ? LfCores.primaria50 : LfCores.superficie,
            borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
            border: Border.all(color: ativo ? LfCores.primaria : LfCores.borda),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(rotulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: ativo ? FontWeight.w600 : FontWeight.w500,
                      color: ativo ? LfCores.primariaForte : LfCores.texto,
                    )),
              ),
              if (contagem != null) ...[
                const SizedBox(width: 6),
                Text('$contagem', style: LfTexto.legenda.copyWith(color: ativo ? LfCores.primariaForte : LfCores.textoFraco)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
