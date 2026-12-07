import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../lf_tokens.dart';

/// Campo de texto com rótulo visível em cima. Altura 40 (multilinha cresce).
class LfCampo extends StatelessWidget {
  const LfCampo({
    super.key,
    required this.rotulo,
    this.controlador,
    this.dica,
    this.linhas = 1,
    this.validador,
    this.obrigatorio = false,
    this.aoMudar,
  });

  final String rotulo;
  final TextEditingController? controlador;
  final String? dica;
  final int linhas;
  final String? Function(String?)? validador;
  final bool obrigatorio;
  final ValueChanged<String>? aoMudar;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(text: rotulo, children: [
            if (obrigatorio) const TextSpan(text: ' *', style: TextStyle(color: LfCores.erro)),
          ]),
          style: LfTexto.rotulo.copyWith(fontWeight: FontWeight.w600, color: LfCores.texto),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controlador,
          minLines: linhas,
          maxLines: linhas == 1 ? 1 : linhas + 4,
          validator: validador,
          onChanged: aoMudar,
          style: LfTexto.corpo,
          decoration: InputDecoration(hintText: dica),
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
        TextFormField(
          controller: controlador,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, _MascaraData()],
          onChanged: aoMudar,
          style: LfTexto.corpo,
          decoration: InputDecoration(
            hintText: 'dd/mm/aaaa',
            suffixIcon: IconButton(
              tooltip: 'Abrir calendário',
              icon: const Icon(Icons.calendar_today_outlined, size: 16, color: LfCores.texto2),
              onPressed: () => _abrir(context),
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
  const LfBusca({super.key, required this.dica, required this.aoMudar, this.largura, this.compacta = false});

  /// Altura 32 (como o botão pequeno), para caber ao lado de [LfAbas].
  final bool compacta;
  final String dica;
  final ValueChanged<String> aoMudar;
  final double? largura;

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
      child: TextField(
        controller: _ctrl,
        expands: true,
        maxLines: null,
        textAlignVertical: TextAlignVertical.center,
        onChanged: (v) {
          setState(() {});
          widget.aoMudar(v);
        },
        style: LfTexto.corpo,
        decoration: InputDecoration(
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
      ),
    );
  }
}

/// Seleção (dropdown) com altura 40.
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

  @override
  Widget build(BuildContext context) {
    final altura = compacto ? 28.0 : LfMedidas.campo;
    final campo = Container(
      width: largura,
      height: altura,
      padding: const EdgeInsets.only(left: 10, right: 4),
      decoration: BoxDecoration(
        color: habilitado ? LfCores.superficie : LfCores.superficie2,
        borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
        border: Border.all(color: escuro ? LfCores.notaBorda : LfCores.borda),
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
    );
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
              Text(rotulo,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: ativo ? FontWeight.w600 : FontWeight.w500,
                    color: ativo ? LfCores.primariaForte : LfCores.texto,
                  )),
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
