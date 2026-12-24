import 'package:flutter/material.dart';

import '../../core/acesso/modulo.dart';
import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';
import '../../core/util/formatos.dart';
import '../../dados/exemplos.dart';
import '../../dados/modelos.dart';
import '../../dados/ponto/enums_ponto.dart';
import '../../dados/ponto/escalas_ponto.dart';
import '../../dados/ponto/espelho_abas.dart';
import '../../dados/ponto/espelho_ponto.dart';
import '../../dados/ponto/ponto_exemplos.dart';
import '../substituicoes/substituicao_modal.dart';
import 'espelho_batida.dart';
import 'espelho_folha.dart';
import 'espelho_ciencias.dart';
import 'espelho_inconsistencias.dart';

const _diasSemana = [
  'Segunda-feira',
  'Terça-feira',
  'Quarta-feira',
  'Quinta-feira',
  'Sexta-feira',
  'Sábado',
  'Domingo',
];

/// Ponto · Espelho de ponto (`/espelho`). E1: filtro, herói, indicadores, tabela e lateral simples.
class EspelhoTela extends StatefulWidget {
  const EspelhoTela({super.key});

  @override
  State<EspelhoTela> createState() => _EspelhoTelaState();
}

class _EspelhoTelaState extends State<EspelhoTela> {
  String _aba = 'espelho';
  late String _pessoaRascunho;
  late String _pessoaAplicada;
  late final TextEditingController _ini;
  late final TextEditingController _fim;
  late DateTime _inicioAplicado;
  late DateTime _fimAplicado;
  String? _erroDatas;
  Marcacao? _marcacao;

  bool get _gestao {
    final p = context.sessao.perfil;
    return p == Perfil.admin || p == Perfil.rh || p == Perfil.gestor;
  }

  List<Pessoa> _opcoes(SessaoDemo s) {
    final eu = s.eu;
    if (s.perfil == Perfil.colaborador) return [eu];
    if (s.perfil == Perfil.gestor) {
      final lista = [
        eu,
        for (final p in s.pessoas)
          if (p.id != eu.id && p.gestorId == eu.id && p.controlePonto) p,
      ];
      lista.sort((a, b) => a.nome.compareTo(b.nome));
      // Gestor primeiro na lista (D2: padrão = ele mesmo).
      lista.removeWhere((p) => p.id == eu.id);
      return [eu, ...lista];
    }
    final lista = [for (final p in s.pessoas) if (p.controlePonto) p]..sort((a, b) => a.nome.compareTo(b.nome));
    return lista;
  }

  @override
  void initState() {
    super.initState();
    final hoje = Exemplos.hoje;
    _inicioAplicado = DateTime(hoje.year, hoje.month, hoje.day).subtract(const Duration(days: 29));
    _fimAplicado = DateTime(hoje.year, hoje.month, hoje.day);
    _ini = TextEditingController(text: LfCampoData.formatar(_inicioAplicado));
    _fim = TextEditingController(text: LfCampoData.formatar(_fimAplicado));
    // Pessoa padrão depois do primeiro build (precisa da sessão).
    _pessoaRascunho = '';
    _pessoaAplicada = '';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ops = _opcoes(context.sessao);
    final id = ops.isEmpty ? context.sessao.eu.id : ops.first.id;
    // Troca de perfil com a tela aberta: a pessoa anterior pode sair da lista (D2).
    if (_pessoaAplicada.isEmpty || !ops.any((p) => p.id == _pessoaAplicada)) {
      _pessoaRascunho = id;
      _pessoaAplicada = id;
      _marcacao = null;
    }
  }

  @override
  void dispose() {
    _ini.dispose();
    _fim.dispose();
    super.dispose();
  }

  void _limpar() {
    final hoje = Exemplos.hoje;
    final ini = DateTime(hoje.year, hoje.month, hoje.day).subtract(const Duration(days: 29));
    final fim = DateTime(hoje.year, hoje.month, hoje.day);
    final ops = _opcoes(context.sessao);
    final id = ops.isEmpty ? context.sessao.eu.id : ops.first.id;
    setState(() {
      _ini.text = LfCampoData.formatar(ini);
      _fim.text = LfCampoData.formatar(fim);
      _inicioAplicado = ini;
      _fimAplicado = fim;
      _pessoaRascunho = id;
      _pessoaAplicada = id;
      _erroDatas = null;
      _marcacao = null;
    });
  }

  void _filtrar() {
    final ini = LfCampoData.ler(_ini.text.trim());
    final fim = LfCampoData.ler(_fim.text.trim());
    if (ini == null || fim == null || ini.isAfter(fim)) {
      setState(() => _erroDatas = 'A data inicial precisa ser antes da final');
      return;
    }
    setState(() {
      _erroDatas = null;
      _inicioAplicado = DateTime(ini.year, ini.month, ini.day);
      _fimAplicado = DateTime(fim.year, fim.month, fim.day);
      _pessoaAplicada = _pessoaRascunho;
      _marcacao = null;
    });
  }

  ResumoEspelho _resumo(SessaoDemo s, Pessoa pessoa) => calcularEspelho(
        pessoa: pessoa,
        inicio: _inicioAplicado,
        fim: _fimAplicado,
        hoje: Exemplos.hoje,
        escalas: s.escalas,
        vigencias: s.vigenciasEscala,
        feriados: s.feriados,
        marcacoes: s.marcacoes,
        saldoAnterior: PontoExemplos.saldoBancoAnterior,
      );

  Marcacao? _padraoMarcacao(ResumoEspelho r) {
    Marcacao? ultima;
    for (final d in r.dias) {
      for (final m in d.marcacoes) {
        if (ultima == null || m.quando.isAfter(ultima.quando)) ultima = m;
      }
    }
    return ultima;
  }

  String _textoJornada(Escala? e, DateTime ref) {
    if (e == null) return '—';
    final js = e.tipo.cicloUnico ? e.jornadasDoDia(0) : e.jornadasDoDia(ref.weekday);
    if (js.isEmpty) return '—';
    return [for (final j in js) '${Fmt.horaDoDia(j.entrada)} - ${Fmt.horaDoDia(j.saida)}'].join(' | ');
  }

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final gestao = _gestao;
    final ops = _opcoes(s);
    final pessoa = s.pessoa(_pessoaAplicada) ?? s.eu;

    if (!pessoa.controlePonto && s.perfil == Perfil.colaborador) {
      return LfPagina(filhos: [
        const LfCabecalhoTela(titulo: 'Espelho de ponto', descricao: 'Suas marcações, saldo e horas do período'),
        const SizedBox(height: LfMedidas.e14),
        const LfCartao(
          filho: LfVazio(
            icone: Icons.lock_outline,
            titulo: 'Seu ponto não é controlado pelo Lifera',
            texto: 'Fale com o RH se isso estiver errado.',
          ),
        ),
      ]);
    }

    final resumo = _resumo(s, pessoa);
    final hoje = Exemplos.hoje;
    final contagemInconsistencias = gestao
        ? inconsistenciasDoPeriodo(
            pessoas: ops,
            inicio: DateTime(hoje.year, hoje.month, 1),
            fim: DateTime(hoje.year, hoje.month + 1, 0),
            hoje: hoje,
            escalas: s.escalas,
            vigencias: s.vigenciasEscala,
            feriados: s.feriados,
            marcacoes: s.marcacoes,
            ciencias: s.ciencias,
          ).length
        : 0;
    final marcacao = _marcacao ?? _padraoMarcacao(resumo);
    final escalaAtual = resumo.escalasPeriodo.where((e) => e.$1.fim == null).firstOrNull ?? resumo.escalasPeriodo.firstOrNull;
    final podeCobrirModulo = s.liberado(Modulo.substituicoes);

    final selecao = LfSelecao<String>(
      largura: double.infinity,
      rotulo: 'Colaborador',
      comBusca: true,
      valor: _pessoaRascunho,
      opcoes: [for (final p in ops) p.id],
      rotuloDe: (id) {
        final p = s.pessoa(id);
        return p == null ? '—' : '${p.nome} · ${p.cargo} · ${p.departamento}';
      },
      aoMudar: (v) => setState(() => _pessoaRascunho = v),
    );

    final botoes = [
      LfBotao.fantasma(rotulo: 'Limpar', aoTocar: _limpar),
      const SizedBox(width: 8),
      LfBotao.contorno(rotulo: 'Filtrar', icone: Icons.filter_alt_outlined, aoTocar: _filtrar),
    ];

    final filtro = LfCartao(
      filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        LayoutBuilder(builder: (context, c) {
          if (c.maxWidth < 640) {
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (gestao) ...[selecao, const SizedBox(height: 12)],
              Row(children: [
                Expanded(child: LfCampoData(rotulo: 'Data inicial', controlador: _ini)),
                const SizedBox(width: 12),
                Expanded(child: LfCampoData(rotulo: 'Data final', controlador: _fim)),
              ]),
              const SizedBox(height: 12),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: botoes),
            ]);
          }
          return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            if (gestao) ...[Expanded(flex: 3, child: selecao), const SizedBox(width: 12)],
            SizedBox(width: 160, child: LfCampoData(rotulo: 'Data inicial', controlador: _ini)),
            const SizedBox(width: 12),
            SizedBox(width: 160, child: LfCampoData(rotulo: 'Data final', controlador: _fim)),
            const SizedBox(width: 12),
            ...botoes,
            if (!gestao) const Spacer(),
          ]);
        }),
        if (_erroDatas != null) ...[
          const SizedBox(height: 8),
          Text(_erroDatas!, style: LfTexto.rotulo.copyWith(color: LfCores.erroTexto)),
        ],
      ]),
    );

    final heroi = LfHeroi(
      cor: LfCores.primaria,
      icone: Icons.schedule_outlined,
      etiqueta: gestao ? 'Ponto · Espelho de ${pessoa.primeiroNome}' : 'Ponto · Meu espelho',
      titulo:
          'Saldo ${saldoHoras(resumo.saldoTotal, sinal: true)} e ${Fmt.plural(resumo.faltas, 'falta', 'faltas')} de ${Fmt.diaMes(_inicioAplicado)} a ${Fmt.diaMes(_fimAplicado)}',
      texto:
          '${pessoa.nome} · ${pessoa.cargo} · ${pessoa.departamento}. Escala em vigência: ${escalaAtual?.$2.nome ?? '—'}, jornada ${_textoJornada(escalaAtual?.$2, Exemplos.hoje)}.',
      acao: LfBotao.claro(rotulo: 'Imprimir folha', icone: Icons.print_outlined, aoTocar: () => abrirFolhaPresenca(context, pessoa, resumo)),
    );

    final indicadores = LayoutBuilder(builder: (context, c) {
      final cols = c.maxWidth >= 1608 ? 10 : (c.maxWidth >= 798 ? 5 : 2);
      return LfGrade(
        larguraMinima: 120,
        maxColunas: cols,
        filhos: [
          LfKpi(rotulo: 'Saldo total', valor: saldoHoras(resumo.saldoTotal, sinal: true), legenda: '${saldoHoras(resumo.desconsiderado)} desconsiderado (tolerância)'),
          LfKpi(rotulo: 'Crédito total', valor: saldoHoras(resumo.credito)),
          LfKpi(rotulo: 'Débito total', valor: saldoHoras(resumo.debito), legenda: 'Sem as faltas integrais'),
          LfKpi(rotulo: 'Horas trabalhadas', valor: saldoHoras(resumo.trabalhado)),
          LfKpi(rotulo: 'Faltas', valor: '${resumo.faltas}', legenda: resumo.faltas == 1 ? 'dia' : 'dias'),
          LfKpi(rotulo: 'Horas extras 50%', valor: saldoHoras(resumo.he1)),
          LfKpi(rotulo: 'Horas extras 100%', valor: saldoHoras(resumo.he2)),
          LfKpi(rotulo: 'Horas noturnas', valor: saldoHoras(resumo.noturno), legenda: 'Depois das 22:00'),
          LfKpi(
            rotulo: 'Banco de horas',
            valor: saldoHoras(resumo.banco, sinal: true),
            legenda: 'Inclui ${saldoHoras(PontoExemplos.saldoBancoAnterior, sinal: true)} anterior',
          ),
          LfKpi(rotulo: 'Horas a pagar', valor: saldoHoras(resumo.aPagar), legenda: 'Extras menos débitos'),
        ],
      );
    });

    final principal = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const LfTituloGrupo('Dias do período'),
      LfCartao(
        key: const ValueKey('espelho-cartao-dias'),
        semPadding: true,
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const _Legenda(),
          const Divider(height: 1, color: LfCores.borda),
          LayoutBuilder(builder: (context, c) => c.maxWidth < 640 ? const SizedBox.shrink() : const _CabecalhoTabela()),
          for (final d in resumo.dias.reversed) ...[
            const Divider(height: 1, color: LfCores.regra),
            _LinhaDia(
              dia: d,
              selecionada: marcacao,
              podeCobrir: podeCobrirModulo &&
                  d.tipo != TipoDiaEspelho.folga &&
                  (d.falta || d.ehHoje || (d.tipo == TipoDiaEspelho.feriado && d.marcacoes.isEmpty)),
              podeAjustar: !gestao && (d.falta || (d.faltando > 0 && !d.ehHoje)),
              aoEscolher: (m) => setState(() => _marcacao = m),
              aoCobrir: () => abrirSubstituicaoModal(
                context,
                tipo: TipoSubstituicao.coberturaPorAusencia,
                data: d.data,
                originalId: pessoa.id,
              ),
              aoPedirAjuste: () => lfAviso(context, 'No app, abre "Pedir ajuste de ponto" com a data ${Fmt.data(d.data)}.'),
            ),
          ],
        ]),
      ),
    ]);

    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const LfTituloGrupo('Marcação escolhida'),
      EspelhoBatida(marcacao: marcacao, pessoa: pessoa, gestao: gestao),
      const SizedBox(height: 16),
      LfCartao(
        titulo: 'Escalas no período',
        icone: Icons.view_week_outlined,
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final (v, esc) in resumo.escalasPeriodo)
            LfLinhaDado(
              icone: v.fim == null ? Icons.radio_button_checked : Icons.history,
              rotulo: v.fim == null ? 'Em vigência desde ${Fmt.data(v.inicio)}' : '${Fmt.data(v.inicio)} até ${Fmt.data(v.fim!)}',
              valor: esc.nome,
            ),
        ]),
      ),
    ]);

    return LfPagina(filhos: [
      LfCabecalhoTela(
        titulo: 'Espelho de ponto',
        descricao: gestao ? 'Marcações, saldo e horas de cada colaborador por período' : 'Suas marcações, saldo e horas do período',
      ),
      const SizedBox(height: LfMedidas.e14),
      if (gestao) ...[
        LfAbas<String>(
          abas: [
            const LfAba('espelho', 'Espelho'),
            LfAba('inconsistencias', 'Inconsistências', contagem: contagemInconsistencias),
            const LfAba('sincronizacao', 'Sincronização'),
            const LfAba('ciencias', 'Ciências'),
          ],
          selecionada: _aba,
          aoTrocar: (v) => setState(() => _aba = v),
        ),
        const SizedBox(height: LfMedidas.e16),
      ],
      if (_aba == 'inconsistencias')
        EspelhoInconsistencias(pessoas: ops)
      else if (_aba == 'ciencias')
        EspelhoCiencias(pessoas: ops)
      else if (_aba != 'espelho')
        LfCartao(
          filho: LfVazio(
            icone: Icons.construction_outlined,
            titulo: 'Próximo mockup',
            texto: 'Esta aba existe no sistema real e será desenhada depois do Espelho.',
            acao: LfBotao.contorno(rotulo: 'Voltar ao Espelho', aoTocar: () => setState(() => _aba = 'espelho')),
          ),
        )
      else ...[
        filtro,
        const SizedBox(height: LfMedidas.e16),
        heroi,
        const SizedBox(height: LfMedidas.e16),
        indicadores,
        const SizedBox(height: LfMedidas.e16),
        LfLayoutLateral(principal: principal, lateral: lateral, larguraLateral: 380),
      ],
    ]);
  }
}

class _Legenda extends StatelessWidget {
  const _Legenda();

  @override
  Widget build(BuildContext context) {
    Widget item(Color fundo, Color borda, String t) => Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(color: fundo, borderRadius: BorderRadius.circular(3), border: Border.all(color: borda)),
          ),
          const SizedBox(width: 6),
          Text(t, style: LfTexto.rotulo),
        ]);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Wrap(spacing: 18, runSpacing: 6, children: [
        item(LfCores.primaria50, LfCores.primaria100, 'Marcação registrada'),
        item(LfCores.nota, LfCores.notaBorda, 'Inserida por ajuste (*)'),
        item(LfCores.superficie2, LfCores.borda, 'Faltando'),
        item(LfCores.humorRuimFundo, LfCores.motivoRuim, 'Ausência'),
        item(LfCores.secundaria50, LfCores.secundaria200, 'Folga ou feriado'),
      ]),
    );
  }
}

class _CabecalhoTabela extends StatelessWidget {
  const _CabecalhoTabela();

  @override
  Widget build(BuildContext context) {
    Widget c(String t, double? w) => w == null
        ? Expanded(child: Text(t, style: LfTexto.legenda))
        : SizedBox(width: w, child: Text(t, style: LfTexto.legenda));
    return Container(
      color: LfCores.superficie2,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(children: [
        c('DIA', 132),
        c('JORNADA', 132),
        c('MARCAÇÕES E OBSERVAÇÃO', null),
        c('SALDO', 74),
        const SizedBox(width: 40),
      ]),
    );
  }
}

class _LinhaDia extends StatelessWidget {
  const _LinhaDia({
    required this.dia,
    required this.selecionada,
    required this.podeCobrir,
    required this.podeAjustar,
    required this.aoEscolher,
    required this.aoCobrir,
    required this.aoPedirAjuste,
  });

  final DiaEspelho dia;
  final Marcacao? selecionada;
  final bool podeCobrir;
  final bool podeAjustar;
  final ValueChanged<Marcacao> aoEscolher;
  final VoidCallback aoCobrir;
  final VoidCallback aoPedirAjuste;

  @override
  Widget build(BuildContext context) {
    final d = dia;
    final diaW = Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Row(mainAxisSize: MainAxisSize.min, children: [
        Text(_diasSemana[d.data.weekday - 1], style: LfTexto.forte.copyWith(fontSize: 13)),
        if (d.ehHoje) ...[const SizedBox(width: 6), const LfSelo(texto: 'Hoje', cor: LfCores.primaria, fundo: LfCores.primaria50)],
      ]),
      Text(Fmt.data(d.data), style: LfTexto.rotulo.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
    ]);

    final Widget jornadaW = switch (d.tipo) {
      TipoDiaEspelho.folga => const LfSelo(texto: 'Folga', cor: LfCores.secundariaTexto, fundo: LfCores.secundaria50),
      TipoDiaEspelho.feriado => LfSelo(texto: d.nomeFeriado ?? 'Feriado', cor: LfCores.secundariaTexto, fundo: LfCores.secundaria50),
      TipoDiaEspelho.util when d.falta => const LfSelo(texto: 'Ausência', cor: LfCores.erroTexto, fundo: LfCores.humorRuimFundo),
      _ => Text(
          [for (final j in d.jornadas) '${Fmt.horaDoDia(j.entrada)} - ${Fmt.horaDoDia(j.saida)}'].join('\n'),
          style: LfTexto.rotulo.copyWith(color: LfCores.texto, fontFeatures: const [FontFeature.tabularFigures()]),
        ),
    };

    final marcacoes = Wrap(spacing: 6, runSpacing: 6, children: [
      for (final m in d.marcacoes)
        _Pilula(marcacao: m, ativa: selecionada?.id == m.id, aoTocar: () => aoEscolher(m)),
      for (var i = 0; i < d.faltando; i++) const _PilulaFaltando(),
      if (d.marcacoes.isEmpty && d.faltando == 0) Text('Sem marcação', style: LfTexto.rotulo),
    ]);

    final saldoTxt = d.ehHoje || (d.tipo != TipoDiaEspelho.util && d.marcacoes.isEmpty) ? '—' : saldoHoras(d.saldo, sinal: true);
    final saldoW = Text(
      saldoTxt,
      style: LfTexto.forte.copyWith(
        fontSize: 13,
        color: d.saldo < 0 ? LfCores.erroTexto : (d.saldo > 0 ? LfCores.okTexto : LfCores.texto2),
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );

    final obsW = Text(d.observacao, style: LfTexto.rotulo, maxLines: 2, overflow: TextOverflow.ellipsis);
    final acaoW = podeCobrir
        ? LfBotaoIcone(icone: Icons.person_add_alt_1_outlined, dica: 'Registrar cobertura', aoTocar: aoCobrir)
        : podeAjustar
            ? LfBotaoIcone(icone: Icons.edit_calendar_outlined, dica: 'Pedir ajuste de ponto', aoTocar: aoPedirAjuste)
            : const SizedBox.shrink();

    return LayoutBuilder(builder: (context, c) {
      if (c.maxWidth < 640) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [Expanded(child: diaW), saldoW, SizedBox(width: 40, child: Center(child: acaoW))]),
            const SizedBox(height: 8),
            Align(alignment: Alignment.centerLeft, child: jornadaW),
            const SizedBox(height: 8),
            marcacoes,
            if (d.observacao.isNotEmpty) ...[const SizedBox(height: 6), obsW],
          ]),
        );
      }
      return Container(
        color: d.ehHoje ? LfCores.primaria50.withValues(alpha: 0.45) : null,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(children: [
          SizedBox(width: 132, child: diaW),
          SizedBox(width: 132, child: Align(alignment: Alignment.centerLeft, child: jornadaW)),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              marcacoes,
              if (d.observacao.isNotEmpty) ...[const SizedBox(height: 4), obsW],
            ]),
          ),
          SizedBox(width: 74, child: saldoW),
          SizedBox(width: 40, child: Center(child: acaoW)),
        ]),
      );
    });
  }
}

class _Pilula extends StatelessWidget {
  const _Pilula({required this.marcacao, required this.ativa, required this.aoTocar});
  final Marcacao marcacao;
  final bool ativa;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final aj = marcacao.ajustada;
    final fundo = aj ? LfCores.nota : LfCores.primaria50;
    final borda = ativa ? LfCores.primaria : (aj ? LfCores.notaBorda : LfCores.primaria100);
    final hm = '${marcacao.quando.hour.toString().padLeft(2, '0')}:${marcacao.quando.minute.toString().padLeft(2, '0')}';
    return Tooltip(
      message: aj ? 'Inserida por ajuste · NSR ${marcacao.nsr}' : 'NSR ${marcacao.nsr} · ver detalhes',
      child: Material(
        color: fundo,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
          side: BorderSide(color: borda, width: ativa ? 1.6 : 1),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: aoTocar,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: Text(
              '$hm${aj ? '*' : ''}',
              style: LfTexto.forte.copyWith(
                fontSize: 13,
                color: aj ? LfCores.avisoTexto : LfCores.primariaForte,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PilulaFaltando extends StatelessWidget {
  const _PilulaFaltando();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: LfCores.superficie2,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: LfCores.borda),
        ),
        child: Text('--:-- faltando', style: LfTexto.rotulo.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
      );
}
