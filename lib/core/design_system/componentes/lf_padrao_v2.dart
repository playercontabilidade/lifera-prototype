import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../dados/modelos.dart';
import '../lf_tokens.dart';
import 'lf_botao.dart';
import 'lf_modal.dart';

/// Cor do humor (ícones, barras, mapa).
Color corDoHumor(Humor? h) => switch (h) {
      Humor.muitoRuim => LfCores.erroTexto,
      Humor.ruim => LfCores.erro,
      Humor.neutro => LfCores.aviso,
      Humor.bom => LfCores.ok,
      Humor.otimo => LfCores.secundaria,
      null => LfCores.bordaForte,
    };

/// Fundo suave do humor (cartões de voto).
Color fundoDoHumor(Humor h) => switch (h) {
      Humor.muitoRuim => LfCores.humorRuimFundo,
      Humor.otimo => LfCores.secundaria50,
      Humor.bom => LfCores.humorBomFundo,
      Humor.neutro => LfCores.humorNeutroFundo,
      Humor.ruim => LfCores.humorRuimFundo,
    };

/// Tela larga: conteúdo + painel lateral. Abaixo de [quebra] empilha.
class LfLayoutLateral extends StatelessWidget {
  const LfLayoutLateral({
    super.key,
    required this.principal,
    required this.lateral,
    this.larguraLateral = 340,
    this.quebra = 960,
    this.lateralPrimeiro = false,
  });

  final Widget principal;
  final Widget lateral;
  final double larguraLateral;
  final double quebra;
  final bool lateralPrimeiro;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        if (c.maxWidth < quebra) {
          final itens = lateralPrimeiro ? [lateral, principal] : [principal, lateral];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [itens[0], const SizedBox(height: 16), itens[1]],
          );
        }
        final painel = (larguraLateral + (c.maxWidth >= LfMedidas.pontoLargo ? LfMedidas.painelExtra : 0))
            .clamp(0, LfMedidas.painelTeto)
            .toDouble();
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: principal),
          const SizedBox(width: 20),
          SizedBox(width: painel, child: lateral),
        ]);
      });
}

/// Linha de dado: ícone em caixa + rótulo + valor, com copiar opcional.
class LfLinhaDado extends StatelessWidget {
  const LfLinhaDado({
    super.key,
    required this.icone,
    required this.rotulo,
    required this.valor,
    this.copiar,
    this.direita,
  });

  final IconData icone;
  final String rotulo;
  final String valor;
  final String? copiar;
  final Widget? direita;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: LfCores.primaria50,
              borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
            ),
            child: Icon(icone, size: 18, color: LfCores.primaria),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(rotulo, style: LfTexto.legenda),
              const SizedBox(height: 1),
              SelectableText(valor, style: LfTexto.forte.copyWith(fontWeight: FontWeight.w500)),
            ]),
          ),
          ?direita,
          if (copiar != null)
            LfBotaoIcone(
              icone: Icons.content_copy_outlined,
              dica: 'Copiar ${rotulo.toLowerCase()}',
              aoTocar: () {
                Clipboard.setData(ClipboardData(text: copiar!));
                lfAviso(context, '$rotulo copiado');
              },
            ),
        ]),
      );
}

/// Título de grupo em maiúsculas + contagem.
class LfTituloGrupo extends StatelessWidget {
  const LfTituloGrupo(this.texto, {super.key, this.n, this.topo = 0}) : _invisivel = false;

  /// Espaço invisível com a altura de um título: no topo do lado que começa com cartão
  /// quando o outro começa com título (cartão alinha com cartão).
  const LfTituloGrupo.espaco({super.key})
      : texto = ' ',
        n = null,
        topo = 0,
        _invisivel = true;

  final String texto;
  final int? n;
  final double topo;
  final bool _invisivel;

  @override
  Widget build(BuildContext context) => _invisivel
      ? Visibility(
          visible: false,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: _corpo(),
        )
      : _corpo();

  Widget _corpo() => Padding(
        padding: EdgeInsets.fromLTRB(2, topo, 2, 8),
        child: Row(children: [
          Text(texto.toUpperCase(), style: LfTexto.legenda.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.7)),
          if (n != null) ...[const SizedBox(width: 8), Text('$n', style: LfTexto.legenda)],
        ]),
      );
}

/// Selo tonal: ícone + texto sobre fundo claro.
class LfSelo extends StatelessWidget {
  const LfSelo({
    super.key,
    required this.texto,
    this.icone,
    this.cor = LfCores.texto2,
    this.fundo = LfCores.superficie2,
  });

  final IconData? icone;
  final String texto;
  final Color cor;
  final Color fundo;

  @override
  Widget build(BuildContext context) {
    final estilo = LfTexto.rotulo.copyWith(color: cor, fontWeight: FontWeight.w600);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: fundo, borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta)),
      child: LayoutBuilder(builder: (context, c) {
        final icones = <Widget>[
          if (icone != null) ...[Icon(icone, size: 14, color: cor), const SizedBox(width: 4)],
        ];
        if (!c.maxWidth.isFinite) {
          return Row(mainAxisSize: MainAxisSize.min, children: [...icones, Text(texto, style: estilo)]);
        }
        return Row(mainAxisSize: MainAxisSize.min, children: [
          ...icones,
          Flexible(child: Text(texto, style: estilo)),
        ]);
      }),
    );
  }
}

/// Pílula neutra com borda (unidade, turno, anos de casa).
class LfPilula extends StatelessWidget {
  const LfPilula({super.key, required this.icone, required this.texto});

  final IconData icone;
  final String texto;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: LfCores.superficie2,
          borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta),
          border: Border.all(color: LfCores.regra),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icone, size: 14, color: LfCores.texto2),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              texto,
              style: LfTexto.rotulo.copyWith(color: LfCores.texto),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ]),
      );
}

/// Herói: faixa colorida com ícone de fundo, etiqueta, título e ação.
class LfHeroi extends StatelessWidget {
  const LfHeroi({
    super.key,
    required this.cor,
    required this.icone,
    required this.titulo,
    this.etiqueta,
    this.texto,
    this.acao,
    this.inicio,
    this.rodape,
  });

  final Color cor;
  final IconData icone;
  final String titulo;
  final String? etiqueta;
  final String? texto;
  final Widget? acao;
  final Widget? inicio;
  final Widget? rodape;

  @override
  Widget build(BuildContext context) {
    final estreito = MediaQuery.sizeOf(context).width < 640;
    final textos = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (etiqueta != null) ...[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: LfCores.sobreCapaEtiqueta,
            borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta),
          ),
          child: Text(
            etiqueta!.toUpperCase(),
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: Colors.white),
          ),
        ),
        const SizedBox(height: 8),
      ],
      Text(titulo, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white, height: 1.25)),
      if (texto != null) ...[
        const SizedBox(height: 4),
        Text(texto!, style: const TextStyle(fontSize: 13.5, color: LfCores.sobreCapaTexto, height: 1.45)),
      ],
      if (rodape != null) ...[const SizedBox(height: 12), rodape!],
    ]);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: cor, borderRadius: BorderRadius.circular(LfMedidas.cantoKpi)),
      child: Stack(children: [
        Positioned(
          right: estreito ? -20 : 200,
          bottom: -30,
          child: Icon(icone, size: 140, color: LfCores.sobreCapaIcone),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: estreito
              ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if (inicio != null) ...[inicio!, const SizedBox(height: 12)],
                  textos,
                  if (acao != null) ...[const SizedBox(height: 14), acao!],
                ])
              : Row(children: [
                  if (inicio != null) ...[inicio!, const SizedBox(width: 18)],
                  Expanded(child: textos),
                  if (acao != null) ...[const SizedBox(width: 16), acao!],
                ]),
        ),
      ]),
    );
  }
}

/// Grade que calcula as colunas pela largura mínima do cartão.
/// A última linha usa a mesma largura das outras, sem esticar o cartão.
class LfGrade extends StatelessWidget {
  const LfGrade({
    super.key,
    required this.filhos,
    required this.larguraMinima,
    this.espaco = 12,
    this.maxColunas = 8,
  });

  final List<Widget> filhos;
  final double larguraMinima;
  final double espaco;
  final int maxColunas;

  /// Colunas que cabem em [largura] sem passar de [maxColunas].
  static int colunasEm(double largura, double larguraMinima, {double espaco = 12, int maxColunas = 8}) {
    if (!largura.isFinite || largura <= 0 || larguraMinima <= 0) return 1;
    final n = ((largura + espaco) / (larguraMinima + espaco)).floor();
    if (n < 1) return 1;
    if (n > maxColunas) return maxColunas;
    return n;
  }

  @override
  Widget build(BuildContext context) {
    if (filhos.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(builder: (context, c) {
      final colunas = colunasEm(c.maxWidth, larguraMinima, espaco: espaco, maxColunas: maxColunas);
      final linhas = <Widget>[];
      for (var i = 0; i < filhos.length; i += colunas) {
        final fim = i + colunas <= filhos.length ? i + colunas : filhos.length;
        final pedaco = filhos.sublist(i, fim);
        if (linhas.isNotEmpty) linhas.add(SizedBox(height: espaco));
        linhas.add(Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var j = 0; j < colunas; j++) ...[
              if (j > 0) SizedBox(width: espaco),
              Expanded(child: j < pedaco.length ? pedaco[j] : const SizedBox.shrink()),
            ],
          ],
        ));
      }
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: linhas);
    });
  }
}
