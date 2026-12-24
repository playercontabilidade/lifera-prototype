import 'package:flutter/material.dart';

import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';
import '../../core/util/formatos.dart';
import '../../dados/exemplos.dart';
import '../../dados/modelos.dart';
import '../../dados/ponto/espelho_abas.dart';

/// Aba Ciências do Espelho. O filtro aplica no Filtrar.
class EspelhoCiencias extends StatefulWidget {
  const EspelhoCiencias({super.key, required this.pessoas});

  final List<Pessoa> pessoas;

  @override
  State<EspelhoCiencias> createState() => _EspelhoCienciasState();
}

class _EspelhoCienciasState extends State<EspelhoCiencias> {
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

  DateTime get _inicioPadrao => _hoje.subtract(const Duration(days: 30));

  @override
  void initState() {
    super.initState();
    _inicioAplicado = _inicioPadrao;
    _fimAplicado = _hoje;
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

  bool _entra(CienciaPonto c, Map<String, Pessoa> porId) {
    final p = porId[c.pessoaId];
    if (p == null) return false;
    if (_depAplicado.isNotEmpty && p.departamento != _depAplicado) return false;
    if (_pessoaAplicada.isNotEmpty && p.id != _pessoaAplicada) return false;
    final dia = DateTime(c.quando.year, c.quando.month, c.quando.day);
    return !dia.isBefore(_inicioAplicado) && !dia.isAfter(_fimAplicado);
  }

  List<CienciaPonto> _aplicada(SessaoDemo s) {
    final porId = {for (final p in widget.pessoas) p.id: p};
    final lista = [for (final c in s.ciencias) if (_entra(c, porId)) c];
    lista.sort((a, b) => b.quando.compareTo(a.quando));
    return lista;
  }

  void _limpar() {
    setState(() {
      _pessoaRascunho = '';
      _pessoaAplicada = '';
      _depRascunho = '';
      _depAplicado = '';
      _inicioAplicado = _inicioPadrao;
      _fimAplicado = _hoje;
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

  String _tituloHeroi(int n) {
    final r = n == 1 ? '1 registro' : '$n registros';
    return '$r de ${Fmt.diaMes(_inicioAplicado)} a ${Fmt.diaMes(_fimAplicado)}';
  }

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final lista = _aplicada(s);
    final aberta = lista.where((c) => c.id == _abertaId).firstOrNull ?? lista.firstOrNull;
    final pessoasSel = _pessoasDoDep(_depRascunho);

    final selecao = LfSelecao<String>(
      largura: double.infinity,
      rotulo: 'Usuário',
      comBusca: true,
      valor: _pessoaRascunho,
      opcoes: ['', for (final p in pessoasSel) p.id],
      rotuloDe: (id) {
        if (id.isEmpty) return 'Todos';
        return s.pessoa(id)?.nome ?? '—';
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
      icone: Icons.fact_check_outlined,
      etiqueta: 'Ponto · Ciências',
      titulo: _tituloHeroi(lista.length),
      texto: 'Auditoria de ciências registradas na empresa.',
    );

    final principal = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LfTituloGrupo('Ciências', n: lista.length),
      if (lista.isEmpty)
        const LfCartao(
          filho: LfVazio(
            icone: Icons.inbox_outlined,
            titulo: 'Nenhuma ciência no período',
            texto: 'Troque o usuário ou as datas e filtre de novo.',
          ),
        )
      else
        LfCartao(
          semPadding: true,
          filho: LayoutBuilder(builder: (context, c) {
            final larga = c.maxWidth >= 640;
            final linhas = <Widget>[];
            for (var i = 0; i < lista.length; i++) {
              final item = lista[i];
              if (i > 0) linhas.add(const Divider(height: 1, color: LfCores.regra));
              linhas.add(_LinhaCiencia(
                ciencia: item,
                nome: s.pessoa(item.pessoaId)?.nome ?? '—',
                selecionada: aberta != null && aberta.id == item.id,
                larga: larga,
                aoTocar: () => setState(() => _abertaId = item.id),
              ));
            }
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (larga) const _CabecalhoCiencias(),
              ...linhas,
            ]);
          }),
        ),
    ]);

    final conteudo = aberta == null
        ? principal
        : LfLayoutLateral(
            principal: principal,
            lateral: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const LfTituloGrupo('Comprovante'),
              _Comprovante(ciencia: aberta, nome: s.pessoa(aberta.pessoaId)?.nome ?? '—'),
            ]),
            larguraLateral: 440,
          );

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      filtro,
      const SizedBox(height: LfMedidas.e16),
      heroi,
      const SizedBox(height: LfMedidas.e16),
      conteudo,
    ]);
  }
}

/// Cabeçalho da tabela de ciências (só com o cartão largo).
class _CabecalhoCiencias extends StatelessWidget {
  const _CabecalhoCiencias();

  @override
  Widget build(BuildContext context) {
    const estilo = TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: LfCores.texto2, height: 1.3);
    return Container(
      color: LfCores.superficie2,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: const Row(children: [
        Expanded(flex: 3, child: Text('Publicação', style: estilo)),
        Expanded(flex: 2, child: Text('Usuário', style: estilo)),
        SizedBox(width: 56, child: Text('NSC', style: estilo)),
        Expanded(flex: 2, child: Text('Ciência', style: estilo)),
        Expanded(flex: 2, child: Text('Dispositivo', style: estilo)),
      ]),
    );
  }
}

class _LinhaCiencia extends StatelessWidget {
  const _LinhaCiencia({
    required this.ciencia,
    required this.nome,
    required this.selecionada,
    required this.aoTocar,
    this.larga = true,
  });

  final CienciaPonto ciencia;
  final String nome;
  final bool selecionada;
  final VoidCallback aoTocar;
  final bool larga;

  @override
  Widget build(BuildContext context) {
    final c = ciencia;
    final quando = '${Fmt.data(c.quando)} ${Fmt.hora(c.quando)}';
    final conteudo = larga
        ? Row(children: [
            Expanded(flex: 3, child: Text(c.publicacao, style: LfTexto.forte, maxLines: 2, overflow: TextOverflow.ellipsis)),
            Expanded(flex: 2, child: Text(nome, style: LfTexto.corpo)),
            SizedBox(width: 56, child: Text('${c.nsc}', style: LfTexto.corpo)),
            Expanded(
              flex: 2,
              child: Text(quando, style: LfTexto.corpo.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
            ),
            Expanded(flex: 2, child: Text(c.dispositivo, style: LfTexto.corpo)),
          ])
        : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(c.publicacao, style: LfTexto.forte),
            const SizedBox(height: 2),
            Text('$nome · NSC ${c.nsc}', style: LfTexto.legenda),
            const SizedBox(height: 2),
            Text('$quando · ${c.dispositivo}', style: LfTexto.rotulo),
          ]);
    return InkWell(
      onTap: aoTocar,
      child: Container(
        color: selecionada ? LfCores.primaria50 : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: conteudo,
      ),
    );
  }
}

class _Comprovante extends StatelessWidget {
  const _Comprovante({required this.ciencia, required this.nome});

  final CienciaPonto ciencia;
  final String nome;

  String get _hashCurto {
    final h = ciencia.hash;
    return '${h.substring(0, 12)}…${h.substring(h.length - 6)}';
  }

  @override
  Widget build(BuildContext context) {
    final c = ciencia;
    return LfCartao(
      titulo: c.publicacao,
      filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        LfLinhaDado(icone: Icons.notes_outlined, rotulo: 'Resumo', valor: c.resumo),
        LfLinhaDado(icone: Icons.person_outline, rotulo: 'Colaborador', valor: nome),
        LfLinhaDado(icone: Icons.devices_outlined, rotulo: 'Dispositivo', valor: c.dispositivo),
        LfLinhaDado(icone: Icons.schedule_outlined, rotulo: 'Horário do dispositivo', valor: c.horarioDispositivo),
        LfLinhaDado(icone: Icons.public_outlined, rotulo: 'Fuso', valor: c.fuso),
        LfLinhaDado(icone: Icons.lan_outlined, rotulo: 'IP', valor: c.ip, copiar: c.ip),
        LfLinhaDado(icone: Icons.fingerprint, rotulo: 'Hash', valor: _hashCurto, copiar: c.hash),
        LfLinhaDado(icone: Icons.info_outline, rotulo: 'Versão do app', valor: c.versaoApp),
      ]),
    );
  }
}
