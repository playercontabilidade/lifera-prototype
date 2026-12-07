import 'package:flutter/material.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../dados/exemplos.dart';
import '../../../dados/modelos.dart';

/// Humorômetro v3 (F13): filtros, 5 humores, anônimo ou identificado por empresa.
class HumorometroTela extends StatefulWidget {
  const HumorometroTela({super.key});

  @override
  State<HumorometroTela> createState() => _HumorometroTelaState();
}

enum _Periodo {
  d7('7 dias', 7),
  d30('30 dias', 30),
  d90('90 dias', 90),
  personalizado('Personalizado', 30);

  const _Periodo(this.rotulo, this.dias);
  final String rotulo;
  final int dias;
}

class _HumorometroTelaState extends State<HumorometroTela> {
  _Periodo _periodo = _Periodo.d30;
  DateTimeRange? _faixa;
  String? _dep;
  String? _pessoaId;

  int get _dias => _periodo == _Periodo.personalizado && _faixa != null ? _faixa!.duration.inDays + 1 : _periodo.dias;

  Future<void> _escolherFaixa() async {
    final hoje = Exemplos.hoje;
    final r = await showDateRangePicker(
      context: context,
      firstDate: DateTime(hoje.year - 1),
      lastDate: hoje,
      initialDateRange: _faixa ?? DateTimeRange(start: hoje.subtract(const Duration(days: 29)), end: hoje),
      helpText: 'Escolha o período',
      saveText: 'Aplicar',
    );
    if (r != null) {
      setState(() {
        _periodo = _Periodo.personalizado;
        _faixa = r;
      });
    }
  }

  String _rotuloPeriodo() {
    if (_periodo == _Periodo.personalizado && _faixa != null) {
      String d(DateTime x) => '${x.day.toString().padLeft(2, '0')}/${x.month.toString().padLeft(2, '0')}';
      return '${d(_faixa!.start)} a ${d(_faixa!.end)}';
    }
    return 'últimos ${_periodo.dias} dias';
  }

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final identificado = s.humorIdentificado;
    final gestor = s.perfil == Perfil.gestor;
    final rhAdmin = s.perfil == Perfil.admin || s.perfil == Perfil.rh;
    final responde = s.perfil == Perfil.colaborador || gestor;
    final gestao = s.perfil != Perfil.colaborador;

    if (!gestao) {
      return LfPagina(filhos: [
        const LfCabecalhoTela(titulo: 'Humorômetro', descricao: 'Como você está se sentindo'),
        const SizedBox(height: LfMedidas.e14),
        _Voto(identificado: identificado),
      ]);
    }

    final deps = _departamentos(s, identificado);
    final pessoasFiltro = s.pessoas.where((p) => _dep == null || p.departamento == _dep).toList()
      ..sort((a, b) => a.nome.compareTo(b.nome));
    final pessoa = identificado && rhAdmin && _pessoaId != null ? s.pessoa(_pessoaId!) : null;

    final semente = pessoa != null ? pessoa.id.hashCode % 97 : (_dep == null ? 3 : Exemplos.departamentos(s.empresa).indexOf(_dep!) * 11 + 5);
    final basePessoa = 2.9 + (semente % 5) * 0.3;
    final serie = Exemplos.serieHumor(_dias, semente, base: pessoa != null ? basePessoa : 3.4);
    final anterior = Exemplos.serieHumor(_dias, semente + 41, base: 3.5);
    final porDia = pessoa != null ? 1 : (_dep == null ? 98 : 14);
    final dist = Exemplos.distribuicaoHumor(serie, porDia);
    final positivo = Exemplos.positivoHumor(dist);
    final variacao = positivo - Exemplos.positivoHumor(Exemplos.distribuicaoHumor(anterior, porDia));
    final registros = dist.values.fold<int>(0, (a, b) => a + b);
    final burnout = _risco(s, deps, identificado, pessoa != null ? serie : null);

    return LfPagina(filhos: [
      LfCabecalhoTela(
        titulo: 'Humorômetro',
        descricao: pessoa != null ? 'Humor de ${pessoa.nome} · ${_rotuloPeriodo()}' : '${_dep ?? 'Toda a empresa'} · ${_rotuloPeriodo()}',
        acoes: [
          LfBotao.contorno(
            rotulo: 'Exportar PDF',
            icone: Icons.picture_as_pdf_outlined,
            aoTocar: () => lfAviso(context, 'PDF gerado com os filtros atuais'),
          ),
        ],
      ),
      const SizedBox(height: LfMedidas.e14),
      _Modo(
        identificado: identificado,
        admin: s.perfil == Perfil.admin,
        aoTrocar: (v) {
          s.alterarModoHumor(v);
          if (!v) setState(() => _pessoaId = null);
        },
      ),
      const SizedBox(height: LfMedidas.e12),
      _BarraFiltros(
        periodo: _periodo,
        faixa: _faixa,
        aoPeriodo: (p) => p == _Periodo.personalizado ? _escolherFaixa() : setState(() => _periodo = p),
        deps: deps,
        dep: _dep,
        aoDep: (d) => setState(() {
          _dep = d;
          if (_pessoaId != null && s.pessoa(_pessoaId!)?.departamento != d && d != null) _pessoaId = null;
        }),
        pessoas: pessoasFiltro,
        pessoaId: identificado && rhAdmin ? _pessoaId : null,
        aoPessoa: (id) => setState(() => _pessoaId = id),
        identificado: identificado,
        mostraPessoa: rhAdmin,
        limpar: () => setState(() {
          _dep = null;
          _pessoaId = null;
          _periodo = _Periodo.d30;
          _faixa = null;
        }),
      ),
      const SizedBox(height: LfMedidas.e16),
      if (pessoa != null) ...[
        _CabecaPessoa(p: pessoa, aoFechar: () => setState(() => _pessoaId = null)),
        const SizedBox(height: LfMedidas.e16),
      ],
      if (responde) ...[
        _Voto(identificado: identificado),
        const SizedBox(height: LfMedidas.e16),
      ],
      _Indicadores(
        positivo: positivo,
        variacao: variacao,
        registros: registros,
        burnout: burnout,
        identificado: identificado,
        pessoa: pessoa != null,
      ),
      const SizedBox(height: LfMedidas.e16),
      _LadoALado(
        largura: 400,
        altura: 344,
        principal: _Evolucao(serie: serie, periodo: _rotuloPeriodo()),
        lateral: _Distribuicao(dist: dist),
      ),
      if (pessoa == null) ...[
        const SizedBox(height: LfMedidas.e16),
        if (rhAdmin)
          _LadoALado(
            largura: 440,
            altura: identificado ? 500 : null,
            principal: _Departamentos(
              deps: deps,
              dias: _dias,
              identificado: identificado,
              selecionado: _dep,
              aoEscolher: (d) => setState(() {
                _dep = d;
                _pessoaId = null;
              }),
            ),
            lateral: identificado
                ? _Atencao(pessoas: pessoasFiltro, dias: _dias, aoEscolher: (id) => setState(() => _pessoaId = id))
                : const _AnonimoAviso(),
          )
        else
          _Departamentos(
            deps: deps,
            dias: _dias,
            identificado: identificado,
            selecionado: _dep,
            aoEscolher: (d) => setState(() => _dep = d),
          ),
      ],
    ]);
  }

  List<String> _departamentos(SessaoDemo s, bool identificado) {
    final todos = Exemplos.departamentos(s.empresa);
    final daEquipe = s.perfil == Perfil.gestor
        ? {...s.pessoas.where((p) => p.gestorId == s.eu.id).map((p) => p.departamento), s.eu.departamento}
        : null;
    return [
      for (final d in todos)
        if ((daEquipe == null || daEquipe.contains(d)) &&
            (identificado || s.pessoas.where((p) => p.departamento == d).length >= Exemplos.minimoGrupoAnonimo))
          d,
    ];
  }

  int _risco(SessaoDemo s, List<String> deps, bool identificado, List<double>? seriePessoa) {
    if (seriePessoa != null) return Exemplos.sequenciaRuim(seriePessoa) ? 1 : 0;
    if (!identificado) {
      final todos = Exemplos.departamentos(s.empresa);
      var n = 0;
      for (final d in deps) {
        final i = todos.indexOf(d);
        if (Exemplos.sequenciaRuim(Exemplos.serieHumor(_dias, i * 11 + 5))) n++;
      }
      return n;
    }
    final pessoas = s.pessoas.where((p) => deps.contains(p.departamento) && (_dep == null || p.departamento == _dep));
    var n = 0;
    for (final p in pessoas) {
      final sem = p.id.hashCode % 97;
      if (Exemplos.sequenciaRuim(Exemplos.serieHumor(_dias, sem, base: 2.9 + (sem % 5) * 0.3))) n++;
    }
    return n;
  }
}

class _LadoALado extends StatelessWidget {
  const _LadoALado({required this.principal, required this.lateral, required this.largura, this.altura});
  final Widget principal;
  final Widget lateral;
  final double largura;
  final double? altura;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final caixa = c.maxWidth >= 960 && altura != null;
        Widget w(Widget filho) => caixa ? SizedBox(height: altura, child: filho) : filho;
        return LfLayoutLateral(larguraLateral: largura, principal: w(principal), lateral: w(lateral));
      });
}

class _Modo extends StatelessWidget {
  const _Modo({required this.identificado, required this.admin, required this.aoTrocar});
  final bool identificado;
  final bool admin;
  final ValueChanged<bool> aoTrocar;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: identificado ? LfCores.nota : LfCores.secundaria50,
          borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
          border: Border.all(color: identificado ? LfCores.notaBorda : LfCores.secundaria200),
        ),
        child: Row(children: [
          Icon(identificado ? Icons.badge_outlined : Icons.lock_outline, size: 18, color: identificado ? LfCores.avisoTexto : LfCores.secundariaTexto),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              identificado
                  ? 'Respostas identificadas: RH e Administrador veem o humor por pessoa. O colaborador é avisado ao votar.'
                  : 'Respostas anônimas: sem nomes; grupos com menos de 5 pessoas não aparecem.',
              style: LfTexto.corpo2.copyWith(color: LfCores.texto),
            ),
          ),
          if (admin) ...[
            const SizedBox(width: 12),
            Text('Configuração da empresa', style: LfTexto.legenda),
            const SizedBox(width: 8),
            SizedBox(
              width: 230,
              child: LfAbas<bool>(
                abas: const [LfAba(true, 'Identificado'), LfAba(false, 'Anônimo')],
                selecionada: identificado,
                aoTrocar: aoTrocar,
              ),
            ),
          ],
        ]),
      );
}

class _BarraFiltros extends StatelessWidget {
  const _BarraFiltros({
    required this.periodo,
    required this.faixa,
    required this.aoPeriodo,
    required this.deps,
    required this.dep,
    required this.aoDep,
    required this.pessoas,
    required this.pessoaId,
    required this.aoPessoa,
    required this.identificado,
    required this.mostraPessoa,
    required this.limpar,
  });

  final _Periodo periodo;
  final DateTimeRange? faixa;
  final ValueChanged<_Periodo> aoPeriodo;
  final List<String> deps;
  final String? dep;
  final ValueChanged<String?> aoDep;
  final List<Pessoa> pessoas;
  final String? pessoaId;
  final ValueChanged<String?> aoPessoa;
  final bool identificado;
  final bool mostraPessoa;
  final VoidCallback limpar;

  @override
  Widget build(BuildContext context) {
    final ativos = (dep != null ? 1 : 0) + (pessoaId != null ? 1 : 0) + (periodo != _Periodo.d30 ? 1 : 0);
    final pessoa = LfSelecao<String>(
      rotulo: 'Pessoa',
      largura: 260,
      valor: pessoaId ?? '',
      opcoes: ['', ...pessoas.map((p) => p.id)],
      rotuloDe: (id) => id.isEmpty
          ? (identificado ? 'Todas as pessoas' : 'Indisponível (anônimo)')
          : pessoas.firstWhere((p) => p.id == id).nome,
      aoMudar: (id) => aoPessoa(id.isEmpty ? null : id),
      habilitado: identificado,
    );
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LfCores.superficie,
        borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
        border: Border.all(color: LfCores.borda),
      ),
      child: Wrap(spacing: 16, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.start, children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text('Período', style: LfTexto.rotulo.copyWith(color: LfCores.texto, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          SizedBox(
            height: LfMedidas.campo,
            child: Wrap(spacing: 6, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
              for (final p in _Periodo.values)
                LfFiltroChip(
                  rotulo: p == _Periodo.personalizado && periodo == p && faixa != null
                      ? '${faixa!.start.day.toString().padLeft(2, '0')}/${faixa!.start.month.toString().padLeft(2, '0')} – ${faixa!.end.day.toString().padLeft(2, '0')}/${faixa!.end.month.toString().padLeft(2, '0')}'
                      : p.rotulo,
                  ativo: periodo == p,
                  aoTocar: () => aoPeriodo(p),
                ),
            ]),
          ),
        ]),
        LfSelecao<String>(
          rotulo: 'Departamento',
          largura: 220,
          valor: dep ?? '',
          opcoes: ['', ...deps],
          rotuloDe: (d) => d.isEmpty ? 'Todos os departamentos' : d,
          aoMudar: (d) => aoDep(d.isEmpty ? null : d),
        ),
        if (mostraPessoa)
          identificado
              ? pessoa
              : Tooltip(message: 'A empresa usa humor anônimo: não há filtro por pessoa', child: pessoa),
        if (ativos > 0)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: LfBotao.fantasma(rotulo: 'Limpar filtros ($ativos)', icone: Icons.filter_alt_off_outlined, pequeno: true, aoTocar: limpar),
          ),
      ]),
    );
  }
}

class _CabecaPessoa extends StatelessWidget {
  const _CabecaPessoa({required this.p, required this.aoFechar});
  final Pessoa p;
  final VoidCallback aoFechar;

  @override
  Widget build(BuildContext context) => LfHeroi(
        cor: LfCores.primaria,
        icone: Icons.person_search_outlined,
        etiqueta: 'Humor individual · visível só para RH e Administrador',
        titulo: p.nome,
        texto: '${p.cargo} · ${p.departamento}',
        inicio: Container(
          padding: const EdgeInsets.all(3),
          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          child: LfAvatar(nome: p.nome, tamanho: 56),
        ),
        acao: LfBotao.claro(rotulo: 'Voltar para todos', icone: Icons.close, aoTocar: aoFechar),
      );
}

class _Voto extends StatelessWidget {
  const _Voto({required this.identificado});
  final bool identificado;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final r = s.humorHoje;
    return Container(
      decoration: BoxDecoration(
        color: LfCores.superficie,
        borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
        border: Border.all(color: LfCores.borda),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          color: LfCores.primaria,
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  r == null ? 'Como você está hoje, ${s.eu.primeiroNome}?' : 'Obrigado por responder!',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white),
                ),
                const SizedBox(height: 2),
                Text(
                  identificado ? 'O RH vê a sua resposta, para poder ajudar quando precisar.' : 'Ninguém vê o seu nome, nem o RH.',
                  style: const TextStyle(fontSize: 13, color: LfCores.sobreCapaTexto),
                ),
              ]),
            ),
            Icon(identificado ? Icons.visibility_outlined : Icons.lock_outline, color: LfCores.sobreCapaTexto),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(18),
          child: Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center, children: [
            for (final h in Humor.values)
              InkWell(
                onTap: () => s.responderHumor(h),
                borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 104,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: r == h ? corDoHumor(h).withValues(alpha: 0.10) : LfCores.superficie,
                    borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
                    border: Border.all(color: r == h ? corDoHumor(h) : LfCores.borda, width: r == h ? 2 : 1),
                  ),
                  child: Opacity(
                    opacity: r != null && r != h ? 0.5 : 1,
                    child: Column(children: [
                      Icon(h.icone, size: 36, color: corDoHumor(h)),
                      const SizedBox(height: 4),
                      Text(h.rotulo, style: LfTexto.forte.copyWith(fontSize: 13)),
                    ]),
                  ),
                ),
              ),
          ]),
        ),
      ]),
    );
  }
}

class _Indicadores extends StatelessWidget {
  const _Indicadores({
    required this.positivo,
    required this.variacao,
    required this.registros,
    required this.burnout,
    required this.identificado,
    required this.pessoa,
  });
  final int positivo;
  final int variacao;
  final int registros;
  final int burnout;
  final bool identificado;
  final bool pessoa;

  @override
  Widget build(BuildContext context) {
    final itens = [
      _Ind(Icons.sentiment_satisfied_outlined, '$positivo%', 'Humor positivo', 'Bom + Ótimo sobre as respostas do período', LfCores.secundaria),
      _Ind(
        variacao >= 0 ? Icons.trending_up : Icons.trending_down,
        '${variacao >= 0 ? '+' : ''}$variacao pts',
        'Vs. período anterior',
        'Mesmo número de dias, logo antes',
        variacao >= 0 ? LfCores.ok : LfCores.erro,
      ),
      _Ind(
        Icons.warning_amber_rounded,
        pessoa ? (burnout > 0 ? 'Atenção' : 'Sem sinal') : '$burnout',
        pessoa ? 'Risco de burnout' : (identificado ? 'Pessoas em risco de burnout' : 'Grupos em risco de burnout'),
        '3 ou mais respostas Ruim/Muito ruim seguidas',
        burnout > 0 ? LfCores.erro : LfCores.ok,
      ),
      _Ind(Icons.how_to_vote_outlined, _milhar(registros), 'Registros no período', 'Respostas recebidas, inclusive "não informou"', LfCores.primaria),
    ];
    return LfGrade(larguraMinima: 240, maxColunas: 4, filhos: [for (final i in itens) _CartaoInd(i: i)]);
  }
}

String _milhar(int n) => n.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.');

class _Ind {
  const _Ind(this.icone, this.valor, this.rotulo, this.dica, this.cor);
  final IconData icone;
  final String valor;
  final String rotulo;
  final String dica;
  final Color cor;
}

class _CartaoInd extends StatelessWidget {
  const _CartaoInd({required this.i});
  final _Ind i;

  @override
  Widget build(BuildContext context) => Container(
        height: 124,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: LfCores.superficie,
          borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
          border: Border.all(color: LfCores.borda),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: i.cor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(LfMedidas.cantoKpi)),
            child: Icon(i.icone, color: i.cor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(i.valor, style: LfTexto.kpi),
              const SizedBox(height: 2),
              Text(i.rotulo, style: LfTexto.forte.copyWith(fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(i.dica, style: LfTexto.legenda, maxLines: 1, overflow: TextOverflow.ellipsis),
            ]),
          ),
          Tooltip(message: i.dica, child: const Icon(Icons.info_outline, size: 16, color: LfCores.textoFraco)),
        ]),
      );
}

class _Evolucao extends StatefulWidget {
  const _Evolucao({required this.serie, required this.periodo});
  final List<double> serie;
  final String periodo;

  @override
  State<_Evolucao> createState() => _EvolucaoState();
}

class _EvolucaoState extends State<_Evolucao> {
  int? _foco;

  @override
  Widget build(BuildContext context) {
    final quedas = <int>{
      for (var i = 1; i < widget.serie.length; i++)
        if (widget.serie[i - 1] - widget.serie[i] >= 0.7) i,
    };
    final media = widget.serie.reduce((a, b) => a + b) / widget.serie.length;
    return LfCartao(
      titulo: 'Evolução do humor',
      descricao: 'Média diária de 1 a 5 · ${widget.periodo} · média ${media.toStringAsFixed(1).replaceAll('.', ',')}',
      icone: Icons.show_chart,
      acao: LfBotao.fantasma(
        rotulo: 'Como calculamos',
        icone: Icons.functions,
        pequeno: true,
        aoTocar: () => lfAbrirModal<void>(
          context,
          titulo: 'Como calculamos',
          soFechar: true,
          corpo: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Nota de cada humor: Muito ruim 1 · Ruim 2 · Neutro 3 · Bom 4 · Ótimo 5. "Não informou" não entra na média.', style: LfTexto.corpo),
            const SizedBox(height: 8),
            Text('Média diária = soma das notas do dia ÷ respostas do dia.', style: LfTexto.corpo),
            const SizedBox(height: 8),
            Text('Humor positivo = (Bom + Ótimo) ÷ respostas com humor.', style: LfTexto.corpo),
            const SizedBox(height: 8),
            Text('Queda brusca (círculo no gráfico) = a média caiu 0,7 ou mais de um dia para o outro.', style: LfTexto.corpo),
            const SizedBox(height: 8),
            Text('Risco de burnout = 3 ou mais respostas Ruim ou Muito ruim seguidas.', style: LfTexto.corpo),
          ]),
        ),
      ),
      filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          height: 220,
          child: LayoutBuilder(
            builder: (context, c) => MouseRegion(
              onHover: (e) {
                final larg = c.maxWidth - 28;
                final i = (((e.localPosition.dx - 28) / larg) * (widget.serie.length - 1)).round().clamp(0, widget.serie.length - 1);
                if (i != _foco) setState(() => _foco = i);
              },
              onExit: (_) => setState(() => _foco = null),
              child: CustomPaint(size: Size(c.maxWidth, 220), painter: _LinhaHumor(widget.serie, quedas, _foco)),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(children: [
          Container(width: 18, height: 3, color: LfCores.primaria),
          Text('  média do dia    ', style: LfTexto.legenda),
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(shape: BoxShape.circle, color: LfCores.superficie, border: Border.all(color: LfCores.erro, width: 2)),
          ),
          Text('  queda brusca (${quedas.length})', style: LfTexto.legenda),
          const Spacer(),
          if (_foco != null) Text('Dia ${_foco! + 1}: ${widget.serie[_foco!].toStringAsFixed(1).replaceAll('.', ',')}', style: LfTexto.forte.copyWith(fontSize: 13)),
        ]),
      ]),
    );
  }
}

class _LinhaHumor extends CustomPainter {
  _LinhaHumor(this.serie, this.quedas, this.foco);
  final List<double> serie;
  final Set<int> quedas;
  final int? foco;

  @override
  void paint(Canvas canvas, Size size) {
    const esq = 28.0, baixo = 20.0, topo = 6.0;
    final w = size.width - esq, h = size.height - baixo - topo;
    final grade = Paint()
      ..color = LfCores.regra
      ..strokeWidth = 1;
    final tp = TextPainter(textDirection: TextDirection.ltr);
    for (var v = 1; v <= 5; v++) {
      final y = topo + h - (v - 1) / 4 * h;
      canvas.drawLine(Offset(esq, y), Offset(size.width, y), grade);
      tp.text = TextSpan(text: '$v', style: const TextStyle(fontSize: 10, color: LfCores.texto2));
      tp.layout();
      tp.paint(canvas, Offset(8, y - 6));
    }
    Offset pt(int i) => Offset(esq + (serie.length == 1 ? 0 : i / (serie.length - 1)) * w, topo + h - (serie[i] - 1) / 4 * h);
    final caminho = Path()..moveTo(pt(0).dx, pt(0).dy);
    for (var i = 1; i < serie.length; i++) {
      caminho.lineTo(pt(i).dx, pt(i).dy);
    }
    final area = Path.from(caminho)
      ..lineTo(pt(serie.length - 1).dx, topo + h)
      ..lineTo(esq, topo + h)
      ..close();
    canvas.drawPath(area, Paint()..color = LfCores.primaria50);
    canvas.drawPath(
      caminho,
      Paint()
        ..color = LfCores.primaria
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
    for (final i in quedas) {
      canvas.drawCircle(pt(i), 5, Paint()..color = LfCores.superficie);
      canvas.drawCircle(
        pt(i),
        5,
        Paint()
          ..color = LfCores.erro
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke,
      );
    }
    final passo = serie.length <= 10 ? 1 : (serie.length / 8).ceil();
    for (var i = 0; i < serie.length; i += passo) {
      tp.text = TextSpan(text: '${i + 1}', style: const TextStyle(fontSize: 10, color: LfCores.texto2));
      tp.layout();
      tp.paint(canvas, Offset(pt(i).dx - tp.width / 2, size.height - 14));
    }
    if (foco != null) {
      final p = pt(foco!);
      canvas.drawLine(Offset(p.dx, topo), Offset(p.dx, topo + h), Paint()..color = LfCores.bordaForte);
      canvas.drawCircle(p, 4, Paint()..color = LfCores.primaria);
    }
  }

  @override
  bool shouldRepaint(_LinhaHumor old) => old.serie != serie || old.foco != foco || old.quedas.length != quedas.length;
}

class _Distribuicao extends StatelessWidget {
  const _Distribuicao({required this.dist});
  final Map<Humor?, int> dist;

  @override
  Widget build(BuildContext context) {
    final total = dist.values.fold<int>(0, (a, b) => a + b);
    final ordem = [Humor.otimo, Humor.bom, Humor.neutro, Humor.ruim, Humor.muitoRuim, null];
    return LfCartao(
      titulo: 'Distribuição por humor',
      descricao: '$total respostas no período',
      icone: Icons.pie_chart_outline,
      filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: SizedBox(
            height: 14,
            child: Row(children: [
              for (final h in ordem)
                if (dist[h]! > 0) Expanded(flex: dist[h]!, child: Container(color: corDoHumor(h))),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        for (final h in ordem)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(children: [
              Icon(h?.icone ?? Icons.remove_circle_outline, size: 20, color: corDoHumor(h)),
              const SizedBox(width: 8),
              Expanded(child: Text(h?.rotulo ?? 'Não informou', style: LfTexto.corpo)),
              Text('${dist[h]} ', style: LfTexto.rotulo),
              SizedBox(
                width: 44,
                child: Text(
                  '${total == 0 ? 0 : (dist[h]! * 100 / total).round()}%',
                  textAlign: TextAlign.right,
                  style: LfTexto.forte.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                ),
              ),
            ]),
          ),
      ]),
    );
  }
}

class _Departamentos extends StatelessWidget {
  const _Departamentos({
    required this.deps,
    required this.dias,
    required this.identificado,
    required this.selecionado,
    required this.aoEscolher,
  });
  final List<String> deps;
  final int dias;
  final bool identificado;
  final String? selecionado;
  final ValueChanged<String?> aoEscolher;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final todos = Exemplos.departamentos(s.empresa);
    final linhas = [
      for (final d in deps)
        () {
          final i = todos.indexOf(d);
          final n = s.pessoas.where((p) => p.departamento == d).length;
          final pct = Exemplos.positivoHumor(Exemplos.distribuicaoHumor(Exemplos.serieHumor(dias, i * 11 + 5), 14));
          final antes = Exemplos.positivoHumor(Exemplos.distribuicaoHumor(Exemplos.serieHumor(dias, i * 11 + 5 + 41, base: 3.5), 14));
          return (d, n, pct, pct - antes);
        }(),
    ]..sort((a, b) => a.$3.compareTo(b.$3));
    return LfCartao(
      titulo: 'Humor por departamento',
      descricao: identificado ? 'Do menor para o maior · toque para filtrar' : 'Do menor para o maior · só departamentos com 5 pessoas ou mais',
      icone: Icons.apartment_outlined,
      semPadding: true,
      filho: Column(children: [
        for (final (j, (d, n, pct, delta)) in linhas.indexed) ...[
          if (j > 0) const LfRegra(),
          InkWell(
            onTap: () => aoEscolher(selecionado == d ? null : d),
            child: Container(
              color: selecionado == d ? LfCores.primaria50 : null,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(d, style: LfTexto.forte),
                    Text('$n pessoas', style: LfTexto.rotulo),
                  ]),
                ),
                SizedBox(
                  width: 180,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: pct / 100,
                      minHeight: 8,
                      backgroundColor: LfCores.regra,
                      valueColor: AlwaysStoppedAnimation(pct >= 70 ? LfCores.secundaria : pct >= 50 ? LfCores.aviso : LfCores.erro),
                    ),
                  ),
                ),
                SizedBox(
                  width: 56,
                  child: Text('$pct%', textAlign: TextAlign.right, style: LfTexto.forte.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
                ),
                const SizedBox(width: 12),
                LfSelo(
                  icone: delta >= 0 ? Icons.trending_up : Icons.trending_down,
                  texto: '${delta >= 0 ? '+' : ''}$delta pts',
                  cor: delta >= 0 ? LfCores.okTexto : LfCores.erroTexto,
                  fundo: delta >= 0 ? LfCores.secundaria50 : LfCores.nota,
                ),
                const Icon(Icons.chevron_right, color: LfCores.textoFraco),
              ]),
            ),
          ),
        ],
      ]),
    );
  }
}

class _Atencao extends StatefulWidget {
  const _Atencao({required this.pessoas, required this.dias, required this.aoEscolher});
  final List<Pessoa> pessoas;
  final int dias;
  final ValueChanged<String> aoEscolher;

  @override
  State<_Atencao> createState() => _AtencaoState();
}

class _AtencaoState extends State<_Atencao> {
  bool _melhores = false;

  @override
  Widget build(BuildContext context) {
    final lista = [
      for (final p in widget.pessoas)
        (
          p,
          Exemplos.positivoHumor(
            Exemplos.distribuicaoHumor(
              Exemplos.serieHumor(widget.dias, p.id.hashCode % 97, base: 2.9 + (p.id.hashCode % 97 % 5) * 0.3),
              1,
            ),
          ),
        ),
    ]..sort((a, b) => _melhores ? b.$2.compareTo(a.$2) : a.$2.compareTo(b.$2));
    return LfCartao(
      titulo: _melhores ? 'Mais satisfeitos' : 'Quem precisa de atenção',
      descricao: 'Só RH e Administrador · toque para ver a pessoa',
      icone: Icons.person_search_outlined,
      destaque: LfCores.aviso,
      filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        LfAbas<bool>(
          abas: const [LfAba(false, 'Precisam de atenção'), LfAba(true, 'Mais satisfeitos')],
          selecionada: _melhores,
          aoTrocar: (v) => setState(() => _melhores = v),
        ),
        const SizedBox(height: 8),
        for (final (p, pct) in lista.take(6))
          InkWell(
            onTap: () => widget.aoEscolher(p.id),
            borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Row(children: [
                LfAvatar(nome: p.nome, tamanho: 34),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.nome, style: LfTexto.forte, overflow: TextOverflow.ellipsis),
                    Text(p.departamento, style: LfTexto.rotulo),
                  ]),
                ),
                if (!_melhores && pct < 35) ...[
                  const LfSelo(icone: Icons.warning_amber_rounded, texto: 'risco', cor: LfCores.erroTexto, fundo: LfCores.nota),
                  const SizedBox(width: 8),
                ],
                SizedBox(
                  width: 48,
                  child: Text(
                    '$pct%',
                    textAlign: TextAlign.right,
                    style: LfTexto.forte.copyWith(color: pct >= 70 ? LfCores.okTexto : pct >= 50 ? LfCores.avisoTexto : LfCores.erroTexto),
                  ),
                ),
              ]),
            ),
          ),
        const SizedBox(height: 4),
        Text('% = respostas Bom ou Ótimo da pessoa no período.', style: LfTexto.legenda),
      ]),
    );
  }
}

class _AnonimoAviso extends StatelessWidget {
  const _AnonimoAviso();

  @override
  Widget build(BuildContext context) => LfCartao(
        titulo: 'Por pessoa',
        icone: Icons.lock_outline,
        filho: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('A empresa usa humor anônimo.', style: LfTexto.forte),
          const SizedBox(height: 4),
          Text(
            'Ninguém vê o humor de uma pessoa. Departamentos com menos de 5 pessoas ficam de fora para não dar para adivinhar quem respondeu.',
            style: LfTexto.corpo2,
          ),
          const SizedBox(height: 10),
          Text('Quem muda isso: Administrador, em Administração › Humorômetro.', style: LfTexto.legenda),
        ]),
      );
}
