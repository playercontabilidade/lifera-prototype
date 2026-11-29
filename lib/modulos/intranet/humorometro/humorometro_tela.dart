import 'package:flutter/material.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../dados/exemplos.dart';
import '../../../dados/modelos.dart';

/// Humorômetro v2 (F8): voto com motivos, termômetro, evolução e mapa de calor.
class HumorometroTela extends StatelessWidget {
  const HumorometroTela({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final gestao = s.perfil != Perfil.colaborador;
    final responde = s.perfil == Perfil.colaborador || s.perfil == Perfil.gestor;
    return LfPagina(filhos: [
      const LfCabecalhoTela(
        titulo: 'Humorômetro',
        descricao: 'Como a equipe está se sentindo · respostas sempre anônimas',
      ),
      const SizedBox(height: LfMedidas.e14),
      if (responde) ...[const _Voto(), const SizedBox(height: LfMedidas.e16)],
      if (gestao) ...[
        const _Termometro(),
        const SizedBox(height: LfMedidas.e16),
        LayoutBuilder(builder: (context, c) {
          if (c.maxWidth < 900) {
            return const Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _Evolucao(),
              SizedBox(height: 16),
              _Motivos(),
            ]);
          }
          // Sem IntrinsicHeight: LfCartao/_Motivos usam LayoutBuilder e quebram
          // com "does not support returning intrinsic dimensions".
          return const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(flex: 3, child: _Evolucao()),
            SizedBox(width: 16),
            Expanded(flex: 2, child: _Motivos()),
          ]);
        }),
        const SizedBox(height: LfMedidas.e16),
        const _Calor(),
      ] else
        const _ClimaGeral(),
    ]);
  }
}

BoxDecoration get _caixa => BoxDecoration(
      color: LfCores.superficie,
      borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
      border: Border.all(color: LfCores.borda),
    );

class _Voto extends StatelessWidget {
  const _Voto();

  static const _opcoes = [
    'Equipe',
    'Reconhecimento',
    'Carga de trabalho',
    'Liderança',
    'Horário / escala',
    'Saúde',
  ];

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final r = s.humorHoje;
    final estreito = MediaQuery.sizeOf(context).width < 640;
    final motivos = s.motivosHoje;
    return Container(
      decoration: _caixa,
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          color: LfCores.primaria,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  r == null ? 'Como você está hoje, ${s.eu.primeiroNome}?' : 'Obrigado por responder!',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white),
                ),
                const SizedBox(height: 2),
                Text(
                  r == null ? 'Leva um toque. Ninguém vê o seu nome, nem o RH.' : 'Você pode mudar a resposta até o fim do dia.',
                  style: const TextStyle(fontSize: 13, color: LfCores.sobreCapaTexto),
                ),
              ]),
            ),
            if (!estreito) const _Sequencia(),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Wrap(spacing: 12, runSpacing: 12, alignment: WrapAlignment.center, children: [
              for (final h in Humor.values)
                _Carinha(h: h, ativa: r == h, apagada: r != null && r != h, aoTocar: () => s.responderHumor(h)),
            ]),
            if (r != null) ...[
              const SizedBox(height: 18),
              const LfRegra(),
              const SizedBox(height: 14),
              Text('Quer contar o que mais pesou? (opcional)', style: LfTexto.forte),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final m in _opcoes)
                  LfFiltroChip(
                    rotulo: m,
                    ativo: motivos.contains(m),
                    aoTocar: () => s.alternarMotivo(m),
                  ),
              ]),
            ],
            if (estreito) ...[const SizedBox(height: 14), const Center(child: _Sequencia(claro: true))],
          ]),
        ),
      ]),
    );
  }
}

class _Carinha extends StatefulWidget {
  const _Carinha({required this.h, required this.ativa, required this.apagada, required this.aoTocar});
  final Humor h;
  final bool ativa;
  final bool apagada;
  final VoidCallback aoTocar;

  @override
  State<_Carinha> createState() => _CarinhaState();
}

class _CarinhaState extends State<_Carinha> {
  bool _sobre = false;

  @override
  Widget build(BuildContext context) {
    final cor = corDoHumor(widget.h);
    final destaque = widget.ativa || _sobre;
    final dur = MediaQuery.of(context).disableAnimations ? Duration.zero : const Duration(milliseconds: 160);
    return Semantics(
      button: true,
      selected: widget.ativa,
      label: widget.h.rotulo,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _sobre = true),
        onExit: (_) => setState(() => _sobre = false),
        child: GestureDetector(
          onTap: widget.aoTocar,
          child: AnimatedOpacity(
            duration: dur,
            opacity: widget.apagada && !_sobre ? 0.45 : 1,
            child: AnimatedContainer(
              duration: dur,
              width: 112,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: destaque ? fundoDoHumor(widget.h) : LfCores.superficie,
                borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
                border: Border.all(color: destaque ? cor : LfCores.borda, width: widget.ativa ? 2 : 1),
              ),
              child: Column(children: [
                Icon(widget.h.icone, size: 40, color: cor),
                const SizedBox(height: 6),
                Text(widget.h.rotulo, style: LfTexto.forte.copyWith(color: widget.ativa ? cor : LfCores.texto)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _Sequencia extends StatelessWidget {
  const _Sequencia({this.claro = false});
  final bool claro;

  @override
  Widget build(BuildContext context) {
    const dias = ['S', 'T', 'Q', 'Q', 'S'];
    const respondeu = [true, true, false, true, true];
    final r = context.sessao.humorHoje;
    return Column(crossAxisAlignment: claro ? CrossAxisAlignment.center : CrossAxisAlignment.end, children: [
      Text('Sua semana',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: claro ? LfCores.texto2 : LfCores.sobreCapaTexto)),
      const SizedBox(height: 6),
      Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < 5; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Column(children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (i == 4 ? r != null : respondeu[i]) ? (claro ? LfCores.secundaria : Colors.white) : Colors.transparent,
                border: Border.all(color: claro ? LfCores.bordaForte : LfCores.sobreCapaPontoInativo, width: 1.5),
              ),
              child: (i == 4 ? r != null : respondeu[i])
                  ? Icon(Icons.check, size: 13, color: claro ? Colors.white : LfCores.primaria)
                  : null,
            ),
            const SizedBox(height: 3),
            Text(dias[i], style: TextStyle(fontSize: 10, color: claro ? LfCores.texto2 : LfCores.sobreCapaTexto)),
          ]),
        ],
      ]),
    ]);
  }
}

class _Termometro extends StatelessWidget {
  const _Termometro();

  @override
  Widget build(BuildContext context) {
    final dados = Exemplos.humorSemana(context.sessao.empresa);
    final total = dados.values.fold<int>(0, (a, b) => a + b);
    final positivo = ((dados[Humor.otimo]! + dados[Humor.bom]!) * 100 / total).round();
    return Container(
      decoration: _caixa,
      padding: const EdgeInsets.all(20),
      child: LayoutBuilder(builder: (context, c) {
        final placar = Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          SizedBox(
            width: 96,
            height: 96,
            child: Stack(alignment: Alignment.center, children: [
              SizedBox.expand(
                child: CircularProgressIndicator(
                  value: positivo / 100,
                  strokeWidth: 9,
                  backgroundColor: LfCores.regra,
                  valueColor: const AlwaysStoppedAnimation(LfCores.secundaria),
                  strokeCap: StrokeCap.round,
                ),
              ),
              Column(mainAxisSize: MainAxisSize.min, children: [
                Text('$positivo%', style: LfTexto.kpi.copyWith(fontSize: 26)),
                Text('positivo', style: LfTexto.legenda),
              ]),
            ]),
          ),
          const SizedBox(width: 18),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Clima desta semana', style: LfTexto.rotulo),
            const SizedBox(height: 2),
            const Text('Bom, e melhorando', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: LfCores.texto)),
            const SizedBox(height: 6),
            Wrap(spacing: 8, runSpacing: 6, children: [
              const LfSelo(icone: Icons.trending_up, texto: '+4 pts vs. semana passada', cor: LfCores.okTexto, fundo: LfCores.secundaria50),
              LfSelo(icone: Icons.how_to_vote_outlined, texto: '$total respostas · 78% da equipe', cor: LfCores.texto2, fundo: LfCores.superficie2),
            ]),
          ]),
        ]);
        final distribuicao = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta),
            child: SizedBox(
              height: 14,
              child: Row(children: [
                for (final e in dados.entries) Expanded(flex: e.value, child: Container(color: corDoHumor(e.key))),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(spacing: 18, runSpacing: 10, children: [
            for (final e in dados.entries)
              Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(e.key?.icone ?? Icons.remove_circle_outline, size: 20, color: corDoHumor(e.key)),
                const SizedBox(width: 6),
                Text('${(e.value * 100 / total).round()}%',
                    style: LfTexto.forte.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
                const SizedBox(width: 4),
                Text(e.key?.rotulo ?? 'Não informou', style: LfTexto.rotulo),
              ]),
          ]),
        ]);
        if (c.maxWidth < 760) {
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [placar, const SizedBox(height: 18), distribuicao]);
        }
        return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          placar,
          const SizedBox(width: 32),
          Container(width: 1, height: 80, color: LfCores.regra),
          const SizedBox(width: 32),
          Expanded(child: distribuicao),
        ]);
      }),
    );
  }
}

class _Evolucao extends StatelessWidget {
  const _Evolucao();

  @override
  Widget build(BuildContext context) {
    final semanas = Exemplos.humorSemanas(context.sessao.empresa);
    return LfCartao(
      titulo: 'Evolução',
      descricao: 'Últimas 8 semanas · altura = respostas de cada humor',
      icone: Icons.insights_outlined,
      filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          height: 170,
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (var i = 0; i < semanas.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(child: _Coluna(dados: semanas[i].$2, rotulo: semanas[i].$1, atual: i == semanas.length - 1)),
            ],
          ]),
        ),
        const SizedBox(height: 12),
        Wrap(spacing: 14, runSpacing: 6, children: [
          for (final h in [...Humor.values, null])
            Row(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(color: corDoHumor(h), borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 5),
              Text(h?.rotulo ?? 'Não informou', style: LfTexto.legenda),
            ]),
        ]),
      ]),
    );
  }
}

class _Coluna extends StatelessWidget {
  const _Coluna({required this.dados, required this.rotulo, required this.atual});
  final Map<Humor?, int> dados;
  final String rotulo;
  final bool atual;

  @override
  Widget build(BuildContext context) {
    final total = dados.values.fold<int>(0, (a, b) => a + b);
    final positivo = ((dados[Humor.otimo]! + dados[Humor.bom]!) * 100 / total).round();
    const ordem = [null, Humor.ruim, Humor.neutro, Humor.bom, Humor.otimo];
    return Tooltip(
      message: 'Semana de $rotulo · $positivo% positivo',
      child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
        Text('$positivo%', style: LfTexto.legenda.copyWith(fontWeight: FontWeight.w700, color: atual ? LfCores.texto : LfCores.texto2)),
        const SizedBox(height: 4),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Column(children: [
              for (final h in ordem.reversed)
                Expanded(flex: dados[h]!, child: Container(color: corDoHumor(h).withValues(alpha: atual ? 1 : 0.55))),
            ]),
          ),
        ),
        const SizedBox(height: 6),
        Text(rotulo, style: LfTexto.legenda.copyWith(fontWeight: atual ? FontWeight.w700 : FontWeight.w400)),
      ]),
    );
  }
}

class _Motivos extends StatelessWidget {
  const _Motivos();

  @override
  Widget build(BuildContext context) {
    final lista = Exemplos.humorMotivos(context.sessao.empresa);
    final maximo = lista.first.$2;
    return LfCartao(
      titulo: 'O que mais pesou',
      descricao: 'Motivos marcados nesta semana (opcional)',
      icone: Icons.label_outline,
      filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final m in lista)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(children: [
              Icon(m.$3 ? Icons.arrow_upward : Icons.arrow_downward, size: 14, color: m.$3 ? LfCores.ok : LfCores.erro),
              const SizedBox(width: 6),
              SizedBox(width: 128, child: Text(m.$1, style: LfTexto.corpo, overflow: TextOverflow.ellipsis)),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, c) => Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: c.maxWidth * m.$2 / maximo,
                      height: 8,
                      decoration: BoxDecoration(
                        color: m.$3 ? LfCores.secundaria200 : LfCores.motivoRuim,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 32,
                child: Text('${m.$2}', textAlign: TextAlign.right, style: LfTexto.rotulo.copyWith(fontWeight: FontWeight.w600)),
              ),
            ]),
          ),
        const SizedBox(height: 6),
        Row(children: [
          const Icon(Icons.arrow_upward, size: 12, color: LfCores.ok),
          Text(' ajudou   ', style: LfTexto.legenda),
          const Icon(Icons.arrow_downward, size: 12, color: LfCores.erro),
          Text(' atrapalhou', style: LfTexto.legenda),
        ]),
      ]),
    );
  }
}

class _Calor extends StatelessWidget {
  const _Calor();

  @override
  Widget build(BuildContext context) {
    final semanas = Exemplos.humorDepartamentoSemanas(context.sessao.empresa);
    const rotulos = ['03/11', '10/11', '17/11', '24/11'];
    Color fundo(double v) => v >= 0.8
        ? LfCores.secundaria
        : v >= 0.7
            ? LfCores.calorMedio
            : v >= 0.6
                ? LfCores.calorBaixo
                : LfCores.calorRuim;
    Color texto(double v) => v >= 0.8 ? Colors.white : LfCores.texto;
    return LfCartao(
      titulo: 'Por departamento',
      descricao: '% positivo nas últimas 4 semanas · menos de 5 respostas não aparece, para manter o anonimato',
      icone: Icons.grid_view_outlined,
      filho: LayoutBuilder(
        builder: (context, fora) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: fora.maxWidth < 560 ? 560 : fora.maxWidth,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                const SizedBox(width: 140),
                for (final s in rotulos)
                  Expanded(child: Center(child: Text(s, style: LfTexto.legenda.copyWith(fontWeight: FontWeight.w600)))),
                const SizedBox(width: 90),
              ]),
              const SizedBox(height: 6),
              for (final (i, e) in semanas.entries.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(children: [
                    SizedBox(width: 140, child: Text(e.key, style: LfTexto.forte)),
                    for (final v in e.value) ...[
                      Expanded(
                        child: Container(
                          height: 36,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: fundo(v), borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa)),
                          child: Text('${(v * 100).round()}%',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: texto(v))),
                        ),
                      ),
                    ],
                    SizedBox(
                      width: 90,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: i.isEven
                            ? const LfSelo(icone: Icons.trending_up, texto: 'subiu', cor: LfCores.okTexto, fundo: LfCores.secundaria50)
                            : const LfSelo(icone: Icons.trending_down, texto: 'caiu', cor: LfCores.erroTexto, fundo: LfCores.humorRuimFundo),
                      ),
                    ),
                  ]),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _ClimaGeral extends StatelessWidget {
  const _ClimaGeral();

  @override
  Widget build(BuildContext context) {
    final dados = Exemplos.humorSemana(context.sessao.empresa);
    final total = dados.values.fold<int>(0, (a, b) => a + b);
    final positivo = ((dados[Humor.otimo]! + dados[Humor.bom]!) * 100 / total).round();
    return Container(
      decoration: _caixa,
      padding: const EdgeInsets.all(16),
      child: Row(children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: LfCores.secundaria50, borderRadius: BorderRadius.circular(LfMedidas.cantoKpi)),
          child: const Icon(Icons.sentiment_satisfied_outlined, color: LfCores.secundaria, size: 26),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Clima da empresa nesta semana: $positivo% positivo', style: LfTexto.forte),
            Text('Resultado geral, sem nomes e sem departamentos. Obrigado por participar!', style: LfTexto.rotulo),
          ]),
        ),
      ]),
    );
  }
}
