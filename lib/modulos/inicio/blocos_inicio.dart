import 'package:flutter/material.dart';

import '../../core/acesso/modulo.dart';
import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';
import '../../dados/exemplos.dart';
import '../../dados/modelos.dart';
import 'graficos/barras_h_g.dart';
import 'graficos/calor_g.dart';
import 'graficos/colunas_g.dart';
import 'graficos/legenda_g.dart';
import 'graficos/linha_g.dart';
import 'graficos/pendencias_idade_g.dart';

/// Quem entra nos gráficos "por departamento": Admin e RH veem departamentos; o Gestor vê o time.
List<String> recortesInicio(SessaoDemo s) {
  if (s.perfil == Perfil.gestor) {
    return [
      for (final p in s.pessoas.where((p) => p.gestorId == s.eu.id)) p.nome.split(' ').first,
    ].take(6).toList();
  }
  return Exemplos.departamentos(s.empresa);
}

/// Pendências de "Precisa de você" da gestão: o Gestor vê as do time; Admin e RH, as da empresa.
List<PendenciaIdade> pendenciasGestao(SessaoDemo s) => s.perfil == Perfil.gestor
    ? const [
        PendenciaIdade('Ajustes', Icons.edit_calendar_outlined, [2, 1, 0]),
        PendenciaIdade('Atestados', Icons.medical_services_outlined, [1, 0, 0]),
        PendenciaIdade('Férias', Icons.beach_access_outlined, [1, 1, 0]),
        PendenciaIdade('Inconsistências', Icons.report_problem_outlined, [2, 1, 1]),
      ]
    : const [
        PendenciaIdade('Ajustes', Icons.edit_calendar_outlined, [3, 2, 2]),
        PendenciaIdade('Espelhos', Icons.draw_outlined, [0, 4, 8]),
        PendenciaIdade('Atestados', Icons.medical_services_outlined, [2, 0, 0]),
        PendenciaIdade('Férias', Icons.beach_access_outlined, [1, 1, 0]),
        PendenciaIdade('Inconsistências', Icons.report_problem_outlined, [5, 3, 0]),
      ];

List<LfDefBloco> blocosGestao(SessaoDemo s) {
  final gestor = s.perfil == Perfil.gestor;
  final escopo = gestor ? 'Seu time' : 'Toda a empresa';
  final equipe = gestor ? s.pessoas.where((p) => p.gestorId == s.eu.id).toList() : s.pessoas;
  int n(Set<SituacaoPonto> ss) => equipe.where((p) => ss.contains(p.situacao)).length;
  final total = equipe.isEmpty ? 1 : equipe.length;
  final recortes = recortesInicio(s);
  final por = gestor ? 'por pessoa' : 'por departamento';
  final presenca = gestor ? Exemplos.presencaTimeInicio : Exemplos.presencaEmpresaInicio;

  final extras = [
    for (final r in recortes) (r, double.parse(Exemplos.sementeInicio('x$r', 3, 15).toStringAsFixed(1))),
  ]..sort((a, b) => b.$2.compareTo(a.$2));
  final fechamento = [
    for (final r in recortes) (r, double.parse(Exemplos.sementeInicio('f$r', 52, 100).toStringAsFixed(0))),
  ]..sort((a, b) => a.$2.compareTo(b.$2));

  final pendencias = pendenciasGestao(s);
  final totalPend = pendencias.fold<int>(0, (a, b) => a + b.total);

  final semanas = Exemplos.humorSemanas(s.empresa).reversed.take(6).toList().reversed.toList();
  final humorPos = [
    for (final w in semanas)
      ((w.$2[Humor.otimo]! + w.$2[Humor.bom]!) * 100 / w.$2.values.fold<int>(0, (a, b) => a + b)),
  ];
  final humorRot = Exemplos.datasHumorInicio.sublist(Exemplos.datasHumorInicio.length - semanas.length);

  return [
    LfDefBloco(
      'presenca',
      gestor ? 'Atrasos e faltas do time nos últimos 14 dias úteis' : 'Atrasos e faltas nos últimos 14 dias úteis',
      Icons.stacked_bar_chart,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LegendaG([
            SerieG('Atrasos', LfCores.aviso),
            SerieG('Faltas', LfCores.erro),
          ]),
          const SizedBox(height: 10),
          ColunasG(
            rotulosX: Exemplos.ultimosDiasUteisInicio(14),
            series: const [
              SerieG('Atrasos', LfCores.aviso),
              SerieG('Faltas', LfCores.erro),
            ],
            valores: gestor
                ? [
                    for (final linha in [presenca[1], presenca[2]])
                      [for (final v in linha) (v * total / 100).roundToDouble()],
                  ]
                : [presenca[1], presenca[2]],
            max: gestor ? 3 : 12,
            meta: gestor ? null : 8,
            formato: (v) => gestor ? '${v.round()} ${v.round() == 1 ? 'pessoa' : 'pessoas'}' : fmtPct(v),
            passoRotulo: 2,
            altura: 168,
          ),
        ],
      ),
      descricao: gestor ? 'Pessoas do time por dia' : '% dos escalados · $escopo · linha tracejada: meta de até 8%',
      base: 2,
    ),
    LfDefBloco(
      'equipe',
      gestor ? 'Equipe agora' : 'Hoje na empresa',
      Icons.groups_outlined,
      BarraDia(
        presentes: n({SituacaoPonto.presente}),
        naoIniciou: n({SituacaoPonto.naoIniciou}),
        ausentes: n({SituacaoPonto.ausente}),
        afastados: n({SituacaoPonto.folga, SituacaoPonto.ferias, SituacaoPonto.licenca}),
        total: total,
      ),
      descricao: escopo,
    ),
    LfDefBloco(
      'pend',
      'Precisa de você',
      Icons.task_alt,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PendenciasIdadeG(pendencias),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: LfBotao.contorno(rotulo: 'Abrir pendências', pequeno: true, aoTocar: () {}),
          ),
        ],
      ),
      descricao: '$totalPend pendências por tempo de espera',
    ),
    LfDefBloco(
      'extras',
      'Horas extras $por',
      Icons.more_time_outlined,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LegendaG([
            SerieG('Dentro do teto', LfCores.primaria),
            SerieG('Acima do teto de 10h', LfCores.aviso),
          ]),
          const SizedBox(height: 8),
          BarrasHG(
            itens: extras,
            max: 16,
            limite: 10,
            formato: (v) => '${fmtNum(v, casas: 1)}h',
          ),
        ],
      ),
      descricao: 'Média de horas por pessoa no mês',
    ),
    LfDefBloco(
      'fecha',
      'Fechamento de novembro',
      Icons.lock_clock_outlined,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LegendaG([
            SerieG('Na meta', LfCores.primaria),
            SerieG('Abaixo da meta de 90%', LfCores.aviso),
          ]),
          const SizedBox(height: 8),
          BarrasHG(
            itens: fechamento,
            max: 100,
            limite: 90,
            acimaSe: false,
            formato: (v) => fmtPct(v),
          ),
        ],
      ),
      descricao: 'Espelhos assinados $por · fecha em 05/12',
    ),
    if (!gestor)
      LfDefBloco(
        'ferias',
        'Férias nos próximos 6 meses',
        Icons.beach_access_outlined,
        CalorG(
          linhas: recortes,
          colunas: Exemplos.mesesFeriasInicio,
          valores: [
            for (final r in recortes)
              [
                for (final m in Exemplos.mesesFeriasInicio)
                  Exemplos.sementeInicio('$r$m', 0.04, m == 'Jan' ? 0.40 : 0.30),
              ],
          ],
          limite: 0.25,
        ),
        descricao: '% da equipe de férias, por departamento',
        base: 2,
      ),
    if (!gestor)
      LfDefBloco(
        'mov',
        'Entradas e saídas',
        Icons.swap_vert,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const LegendaG([
              SerieG('Admissões', LfCores.primaria),
              SerieG('Desligamentos', LfCores.textoFraco),
            ]),
            const SizedBox(height: 8),
            ColunasG(
              rotulosX: Exemplos.mesesMovInicio,
              series: const [
                SerieG('Admissões', LfCores.primaria),
                SerieG('Desligamentos', LfCores.textoFraco),
              ],
              valores: const [Exemplos.admissoesInicio, Exemplos.desligamentosInicio],
              max: 5,
              empilhado: false,
              formato: (v) => fmtNum(v),
              altura: 140,
            ),
          ],
        ),
        descricao: 'Últimos 6 meses · rotatividade de 12 meses: 8,4%',
      ),
    if (s.liberado(Modulo.humorometro))
      LfDefBloco(
        'humor',
        'Humor nas últimas semanas',
        Icons.sentiment_satisfied_outlined,
        LinhaG(
          rotulosX: humorRot,
          valores: humorPos,
          formato: (v) => fmtPct(v),
          nome: 'Positivo',
          altura: 140,
        ),
        descricao: '% de respostas positivas (Ótimo + Bom)',
      ),
    LfDefBloco(
      'prox',
      'Próximos no ponto',
      Icons.event_note_outlined,
      const ProximosInicio(),
    ),
    if (gestor && s.liberado(Modulo.humorometro))
      LfDefBloco(
        'humorhoje',
        'Como você está hoje?',
        Icons.sentiment_satisfied_outlined,
        const HumorHojeInicio(),
        descricao: 'Só você vê a sua resposta',
        base: 3,
      ),
  ];
}

class BarraDia extends StatelessWidget {
  const BarraDia({
    super.key,
    required this.presentes,
    required this.naoIniciou,
    required this.ausentes,
    required this.afastados,
    required this.total,
  });
  final int presentes, naoIniciou, ausentes, afastados, total;

  @override
  Widget build(BuildContext context) {
    Widget trecho(Color c, int v) => Expanded(
          flex: v == 0 ? 0 : v,
          child: Container(height: 10, color: c),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('$presentes', style: LfTexto.kpi),
            const SizedBox(width: 6),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text('de $total presentes', maxLines: 2, overflow: TextOverflow.ellipsis, style: LfTexto.rotulo),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta),
          child: Row(
            children: [
              trecho(LfCores.ok, presentes),
              trecho(LfCores.aviso, naoIniciou),
              trecho(LfCores.erro, ausentes),
              trecho(LfCores.primaria2, afastados),
            ],
          ),
        ),
        const SizedBox(height: 10),
        for (final l in [
          (LfCores.ok, 'Presentes', presentes),
          (LfCores.aviso, 'Não iniciaram', naoIniciou),
          (LfCores.erro, 'Ausentes', ausentes),
          (LfCores.primaria2, 'Folga, férias e licença', afastados),
        ])
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(color: l.$1, borderRadius: BorderRadius.circular(2)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(l.$2, maxLines: 1, overflow: TextOverflow.ellipsis, style: LfTexto.rotulo.copyWith(color: LfCores.texto)),
                ),
                Text(
                  '${l.$3}',
                  style: LfTexto.rotulo.copyWith(
                    color: LfCores.texto,
                    fontWeight: FontWeight.w700,
                    fontFeatures: tabFig,
                  ),
                ),
                SizedBox(
                  width: 44,
                  child: Text(
                    '${(l.$3 * 100 / total).round()}%',
                    textAlign: TextAlign.right,
                    style: LfTexto.rotulo.copyWith(fontFeatures: tabFig),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class ProximosInicio extends StatelessWidget {
  const ProximosInicio({super.key});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          for (var i = 0; i < Exemplos.proximosPonto.length; i++) ...[
            if (i > 0) const LfRegra(),
            LfLinhaDado(
              icone: Exemplos.proximosPonto[i].$1,
              rotulo: Exemplos.proximosPonto[i].$2,
              valor: Exemplos.proximosPonto[i].$3,
            ),
          ],
        ],
      );
}

class HumorHojeInicio extends StatefulWidget {
  const HumorHojeInicio({super.key});

  @override
  State<HumorHojeInicio> createState() => _HumorHojeInicioState();
}

class _HumorHojeInicioState extends State<HumorHojeInicio> {
  Humor? _h;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              for (final h in Humor.values.reversed)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: InkWell(
                      onTap: () => setState(() => _h = h),
                      borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
                      child: Container(
                        height: 92,
                        decoration: BoxDecoration(
                          color: _h == h ? corDoHumor(h).withValues(alpha: 0.10) : LfCores.superficie,
                          border: Border.all(color: _h == h ? corDoHumor(h) : LfCores.borda, width: _h == h ? 2 : 1),
                          borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(h.icone, size: 36, color: corDoHumor(h)),
                            const SizedBox(height: 8),
                            Text(
                              h.rotulo,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: LfTexto.rotulo.copyWith(color: LfCores.texto, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          AnimatedSize(
            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 200),
            child: _h == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle, size: 18, color: LfCores.okTexto),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Obrigado! Sua resposta de hoje (${_h!.rotulo}) foi registrada. Você pode mudar até o fim do dia.',
                            style: LfTexto.rotulo.copyWith(color: LfCores.okTexto, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      );
}

String _horasComSinal(double v) =>
    '${v >= 0 ? '+' : '−'}${v.abs().toStringAsFixed(1).replaceAll('.', ',')}h';

List<LfDefBloco> blocosColaborador(SessaoDemo s) {
  final j = Exemplos.jornada(s.eu);
  const pend = Exemplos.pendenciasColaboradorInicio;
  return [
    LfDefBloco(
      'jornada',
      'Minha jornada hoje',
      Icons.schedule_outlined,
      MinhaJornadaInicio(j),
      descricao: j.escala,
    ),
    LfDefBloco(
      'semana',
      'Minha semana',
      Icons.bar_chart,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LegendaG([SerieG('Trabalhadas', LfCores.primaria)]),
          const SizedBox(height: 10),
          ColunasG(
            rotulosX: const ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'],
            series: const [SerieG('Trabalhadas', LfCores.primaria)],
            valores: const [Exemplos.semanaColaboradorInicio],
            max: 10,
            empilhado: false,
            meta: 8.8,
            formato: (v) => '${fmtNum(v, casas: 1)}h',
            altura: 190,
          ),
        ],
      ),
      descricao: 'Horas trabalhadas por dia · previsto 8h48',
      base: 2,
    ),
    LfDefBloco(
      'banco',
      'Banco de horas',
      Icons.hourglass_bottom_outlined,
      const LinhaG(
        rotulosX: Exemplos.mesesBancoInicio,
        valores: Exemplos.bancoMesesInicio,
        formato: _horasComSinal,
        nome: 'Saldo',
        altura: 150,
      ),
      descricao: 'Saldo no fim de cada mês',
    ),
    LfDefBloco(
      'pend',
      'Precisa de você',
      Icons.task_alt,
      const ListaPendenciasInicio(pend),
      descricao: '${pend.length} itens',
    ),
    LfDefBloco(
      'prox',
      'Próximos no ponto',
      Icons.event_note_outlined,
      const ProximosInicio(),
    ),
    if (s.liberado(Modulo.humorometro))
      LfDefBloco(
        'humorhoje',
        'Como você está hoje?',
        Icons.sentiment_satisfied_outlined,
        const HumorHojeInicio(),
        descricao: 'Só você vê a sua resposta',
        base: 3,
      ),
  ];
}

class MinhaJornadaInicio extends StatelessWidget {
  const MinhaJornadaInicio(this.j, {super.key});
  final JornadaHoje j;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(j.horasFeitas, style: LfTexto.kpi),
              const SizedBox(width: 6),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(
                    'de ${j.horasPrevistas} hoje',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: LfTexto.rotulo,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta),
            child: const LinearProgressIndicator(
              value: Exemplos.progressoJornadaInicio,
              minHeight: 10,
              backgroundColor: LfCores.regra,
              valueColor: AlwaysStoppedAnimation(LfCores.primaria),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final m in j.marcacoes)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: LfCores.primaria50,
                    borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta),
                  ),
                  child: Text(
                    m,
                    style: LfTexto.rotulo.copyWith(
                      color: LfCores.primaria,
                      fontWeight: FontWeight.w600,
                      fontFeatures: tabFig,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          const LfRegra(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Expanded(child: Text('Intervalo', style: LfTexto.rotulo)),
                Text(
                  Exemplos.intervaloJornadaInicio,
                  style: LfTexto.rotulo.copyWith(color: LfCores.texto, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const LfRegra(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Expanded(child: Text('Banco de horas hoje', style: LfTexto.rotulo)),
                Text(
                  Exemplos.bancoHojeInicio,
                  style: LfTexto.rotulo.copyWith(color: LfCores.texto, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: Text(j.proxima ?? '', style: LfTexto.rotulo)),
              LfBotao(
                rotulo: 'Bater ponto',
                icone: Icons.touch_app_outlined,
                pequeno: true,
                aoTocar: () {},
              ),
            ],
          ),
        ],
      );
}

class ListaPendenciasInicio extends StatelessWidget {
  const ListaPendenciasInicio(this.itens, {super.key});
  final List<Pendencia> itens;

  @override
  Widget build(BuildContext context) {
    if (itens.isEmpty) {
      return const LfStatus(rotulo: 'Nada pendente', tom: LfTom.ok);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < itens.length; i++) ...[
          if (i > 0) const LfRegra(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Icon(itens[i].modulo.icone, size: 18, color: LfCores.primaria),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(itens[i].titulo, style: LfTexto.forte.copyWith(fontSize: 13)),
                      Text(itens[i].detalhe, style: LfTexto.legenda),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                LfBotao.contorno(
                  rotulo: 'Resolver',
                  pequeno: true,
                  aoTocar: () {},
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
