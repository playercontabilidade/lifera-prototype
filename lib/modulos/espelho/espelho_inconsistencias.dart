import 'package:flutter/material.dart';

import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';
import '../../core/util/formatos.dart';
import '../../dados/exemplos.dart';
import '../../dados/modelos.dart';
import '../../dados/ponto/espelho_abas.dart';

/// Aba Inconsistências do Espelho. O filtro aplica no Filtrar.
class EspelhoInconsistencias extends StatefulWidget {
  const EspelhoInconsistencias({super.key, required this.pessoas});

  final List<Pessoa> pessoas;

  @override
  State<EspelhoInconsistencias> createState() => _EspelhoInconsistenciasState();
}

class _EspelhoInconsistenciasState extends State<EspelhoInconsistencias> {
  late final DateTime _hoje = DateTime(Exemplos.hoje.year, Exemplos.hoje.month, Exemplos.hoje.day);
  late final TextEditingController _ini;
  late final TextEditingController _fim;
  late DateTime _inicioAplicado;
  late DateTime _fimAplicado;
  String _pessoaRascunho = '';
  String _pessoaAplicada = '';
  String _depRascunho = '';
  String _depAplicado = '';
  String? _abertaId;
  String? _erroDatas;

  @override
  void initState() {
    super.initState();
    _inicioAplicado = DateTime(_hoje.year, _hoje.month, 1);
    _fimAplicado = DateTime(_hoje.year, _hoje.month + 1, 0);
    _ini = TextEditingController(text: LfCampoData.formatar(_inicioAplicado));
    _fim = TextEditingController(text: LfCampoData.formatar(_fimAplicado));
  }

  @override
  void dispose() {
    _ini.dispose();
    _fim.dispose();
    super.dispose();
  }

  List<String> get _departamentos {
    final vistos = <String>{};
    return [for (final p in widget.pessoas) if (vistos.add(p.departamento)) p.departamento];
  }

  List<Pessoa> _pessoasDoDep(String dep) =>
      [for (final p in widget.pessoas) if (dep.isEmpty || p.departamento == dep) p];

  List<InconsistenciaDia> _todas(SessaoDemo s, DateTime inicio, DateTime fim) => inconsistenciasDoPeriodo(
        pessoas: widget.pessoas,
        inicio: inicio,
        fim: fim,
        hoje: Exemplos.hoje,
        escalas: s.escalas,
        vigencias: s.vigenciasEscala,
        feriados: s.feriados,
        marcacoes: s.marcacoes,
        ciencias: s.ciencias,
      );

  List<InconsistenciaDia> _aplicada(SessaoDemo s) => [
        for (final i in _todas(s, _inicioAplicado, _fimAplicado))
          if ((_depAplicado.isEmpty || i.pessoa.departamento == _depAplicado) &&
              (_pessoaAplicada.isEmpty || i.pessoa.id == _pessoaAplicada))
            i,
      ];

  void _limpar() {
    setState(() {
      _pessoaRascunho = '';
      _pessoaAplicada = '';
      _depRascunho = '';
      _depAplicado = '';
      _inicioAplicado = DateTime(_hoje.year, _hoje.month, 1);
      _fimAplicado = DateTime(_hoje.year, _hoje.month + 1, 0);
      _ini.text = LfCampoData.formatar(_inicioAplicado);
      _fim.text = LfCampoData.formatar(_fimAplicado);
      _erroDatas = null;
      _abertaId = null;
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
      _depAplicado = _depRascunho;
      _abertaId = null;
    });
  }

  String _tituloHeroi(int ausentes, int dias) {
    final m = ausentes == 1 ? '1 marcação ausente' : '$ausentes marcações ausentes';
    final d = dias == 1 ? '1 dia' : '$dias dias';
    return '$m em $d';
  }

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final lista = _aplicada(s);
    final aberta = lista.where((i) => _id(i) == _abertaId).firstOrNull ?? lista.firstOrNull;
    final ausentes = lista.fold<int>(0, (n, i) => n + i.ausentes);
    final pessoasSel = _pessoasDoDep(_depRascunho);

    final selecao = LfSelecao<String>(
      largura: double.infinity,
      rotulo: 'Colaborador',
      comBusca: true,
      valor: _pessoaRascunho,
      opcoes: ['', for (final p in pessoasSel) p.id],
      rotuloDe: (id) {
        if (id.isEmpty) return 'Todos';
        final p = s.pessoa(id);
        return p == null ? '—' : '${p.nome} · ${p.cargo} · ${p.departamento}';
      },
      aoMudar: (v) => setState(() => _pessoaRascunho = v),
    );
    final depSel = LfSelecao<String>(
      largura: double.infinity,
      rotulo: 'Departamento',
      valor: _depRascunho,
      opcoes: ['', ..._departamentos],
      rotuloDe: (d) => d.isEmpty ? 'Todos' : d,
      aoMudar: (v) => setState(() {
        _depRascunho = v;
        final atual = _pessoaRascunho.isEmpty ? null : s.pessoa(_pessoaRascunho);
        if (atual != null && v.isNotEmpty && atual.departamento != v) _pessoaRascunho = '';
      }),
    );
    final botoes = [
      LfBotao.fantasma(rotulo: 'Limpar', aoTocar: _limpar),
      const SizedBox(width: 8),
      LfBotao.contorno(rotulo: 'Filtrar', icone: Icons.filter_alt_outlined, aoTocar: _filtrar),
    ];

    final filtro = LfCartao(
      filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        LayoutBuilder(builder: (context, c) {
          if (c.maxWidth < 900) {
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              selecao,
              const SizedBox(height: 12),
              depSel,
              const SizedBox(height: 12),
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
            Expanded(flex: 3, child: selecao),
            const SizedBox(width: 12),
            SizedBox(width: 200, child: depSel),
            const SizedBox(width: 12),
            SizedBox(width: 160, child: LfCampoData(rotulo: 'Data inicial', controlador: _ini)),
            const SizedBox(width: 12),
            SizedBox(width: 160, child: LfCampoData(rotulo: 'Data final', controlador: _fim)),
            const SizedBox(width: 12),
            ...botoes,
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
      icone: Icons.report_gmailerrorred_outlined,
      etiqueta: 'Ponto · Inconsistências',
      titulo: _tituloHeroi(ausentes, lista.length),
      texto: 'Batidas esperadas e reais, por pessoa e dia. Sem publicação ainda não teve ciência.',
    );

    final principal = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LfTituloGrupo('Dias com inconsistência', n: lista.length),
      if (lista.isEmpty)
        const LfCartao(
          filho: LfVazio(
            icone: Icons.check_circle_outline,
            titulo: 'Nenhuma inconsistência no período',
            texto: 'Troque o colaborador ou as datas e filtre de novo.',
          ),
        )
      else
        for (final item in lista) ...[
          _CartaoInconsistencia(
            item: item,
            selecionado: aberta != null && _id(aberta) == _id(item),
            aoTocar: () => setState(() => _abertaId = _id(item)),
          ),
          const SizedBox(height: 12),
        ],
    ]);

    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const LfTituloGrupo('Dia aberto'),
      if (aberta == null)
        const LfCartao(
          filho: LfVazio(
            icone: Icons.touch_app_outlined,
            titulo: 'Escolha um dia',
            texto: 'A tabela e a linha do tempo aparecem aqui.',
          ),
        )
      else
        _DetalheInconsistencia(item: aberta),
    ]);

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      filtro,
      const SizedBox(height: LfMedidas.e16),
      heroi,
      const SizedBox(height: LfMedidas.e16),
      LfLayoutLateral(principal: principal, lateral: lateral, larguraLateral: 440),
    ]);
  }
}

String _id(InconsistenciaDia i) => '${i.pessoa.id}|${i.data.toIso8601String()}';

class _CartaoInconsistencia extends StatelessWidget {
  const _CartaoInconsistencia({required this.item, required this.selecionado, required this.aoTocar});

  final InconsistenciaDia item;
  final bool selecionado;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final p = item.pessoa;
    final aus = item.ausentes;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
        border: Border.all(color: selecionado ? LfCores.primaria : LfCores.borda, width: selecionado ? 1.6 : 1),
      ),
      child: LfCartao(
        filho: InkWell(
          onTap: aoTocar,
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.nome, style: LfTexto.forte),
                const SizedBox(height: 2),
                Text('${p.cargo} · ${p.departamento}'.toUpperCase(), style: LfTexto.legenda),
                const SizedBox(height: 8),
                Wrap(spacing: 6, runSpacing: 6, children: [
                  LfSelo(
                    texto: item.ciente ? 'Ciente' : 'Sem publicação',
                    icone: item.ciente ? Icons.verified_outlined : Icons.mark_email_unread_outlined,
                    cor: item.ciente ? LfCores.okTexto : LfCores.texto2,
                    fundo: item.ciente ? LfCores.secundaria50 : LfCores.superficie2,
                  ),
                  LfSelo(
                    texto: '$aus ${aus == 1 ? 'ausente' : 'ausentes'}',
                    icone: Icons.error_outline,
                    cor: LfCores.erroTexto,
                    fundo: LfCores.humorRuimFundo,
                  ),
                ]),
              ]),
            ),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text('Referência', style: LfTexto.legenda),
              Text(Fmt.data(item.data), style: LfTexto.forte.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
              const SizedBox(height: 8),
              Icon(selecionado ? Icons.chevron_right : Icons.expand_more, color: LfCores.texto2),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _DetalheInconsistencia extends StatelessWidget {
  const _DetalheInconsistencia({required this.item});

  final InconsistenciaDia item;

  @override
  Widget build(BuildContext context) {
    final aus = item.ausentes;
    final tab = LfTexto.rotulo.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    return LfCartao(
      filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(item.pessoa.nome, style: LfTexto.tituloCartao),
        Text('${Fmt.data(item.data)} · $aus ${aus == 1 ? 'ausente' : 'ausentes'}', style: LfTexto.rotulo),
        const SizedBox(height: 12),
        for (final b in item.batidas)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(child: Text(b.nome, style: LfTexto.forte)),
                Text(
                  b.ausente ? 'AUSENTE' : 'OK',
                  style: LfTexto.rotulo.copyWith(
                    color: b.ausente ? LfCores.erroTexto : LfCores.okTexto,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ]),
              const SizedBox(height: 2),
              Text(
                'Esperado ${Fmt.horaDoDia(b.esperadoMin)} · Registro real ${b.real == null ? '—' : Fmt.hora(b.real!)}',
                style: tab,
              ),
            ]),
          ),
        const SizedBox(height: 16),
        Text('LINHA DO TEMPO', style: LfTexto.legenda.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.7)),
        const SizedBox(height: 10),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final b in item.batidas)
            Expanded(
              child: Column(children: [
                Icon(
                  b.ausente ? Icons.error_outline : Icons.check_circle_outline,
                  color: b.ausente ? LfCores.erroTexto : LfCores.okTexto,
                  size: 22,
                ),
                const SizedBox(height: 4),
                Text(Fmt.horaDoDia(b.esperadoMin), style: tab),
                Text(b.nome, style: LfTexto.legenda, textAlign: TextAlign.center, maxLines: 2),
              ]),
            ),
        ]),
      ]),
    );
  }
}
