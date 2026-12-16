import 'package:flutter/material.dart';

import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../dados/exemplos.dart';
import 'agenda_pecas.dart';

/// Reservar sala com conflito, limite, repetição e convidados (V5).
class ReservaSalaTela extends StatefulWidget {
  const ReservaSalaTela({super.key, this.salaIdx = 0, this.horaInicio = 14, required this.aoFechar});
  final int salaIdx;
  final double horaInicio;
  final VoidCallback aoFechar;

  @override
  State<ReservaSalaTela> createState() => _ReservaSalaTelaState();
}

class _ReservaSalaTelaState extends State<ReservaSalaTela> {
  late int _sala = widget.salaIdx;
  late final _data = TextEditingController(text: LfCampoData.formatar(Exemplos.hoje));
  late double _ini = widget.horaInicio;
  late double _fim = widget.horaInicio + 1;
  final _assunto = TextEditingController();
  String _repete = 'Não repete';
  late final _ate = TextEditingController(
    text: LfCampoData.formatar(DateTime(Exemplos.hoje.year, Exemplos.hoje.month + 1, Exemplos.hoje.day)),
  );
  final _convidados = <String>[];
  String _add = 'Convidar uma pessoa';

  @override
  void dispose() {
    _data.dispose();
    _assunto.dispose();
    _ate.dispose();
    super.dispose();
  }

  int _ocorrencias(DateTime ini, DateTime ate) {
    if (_repete == 'Não repete') return 1;
    var n = 0;
    var d = DateTime(ini.year, ini.month, ini.day);
    final f = DateTime(ate.year, ate.month, ate.day);
    while (!d.isAfter(f)) {
      final util = d.weekday >= DateTime.monday && d.weekday <= DateTime.friday;
      final ok = switch (_repete) {
        'Todo dia útil' => util,
        'Toda semana' => d.weekday == ini.weekday,
        'Todo mês' => d.day == ini.day,
        _ => false,
      };
      if (ok) n++;
      d = d.add(const Duration(days: 1));
    }
    return n.clamp(1, 999);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final todas = s.salas();
    final indicesAtivos = [for (var i = 0; i < todas.length; i++) if (todas[i].ativa) i];
    if (!indicesAtivos.contains(_sala)) _sala = indicesAtivos.isEmpty ? 0 : indicesAtivos.first;
    final salaIdxGlobal = _sala;
    final sala = todas[salaIdxGlobal];
    final data = LfCampoData.ler(_data.text) ?? Exemplos.hoje;
    final conf = s.conflitoDeSala(salaIdx: salaIdxGlobal, dia: data, inicio: _ini, fim: _fim);
    final dur = _fim - _ini;
    final excede = dur > sala.limiteHoras;
    final ok = conf == null && !excede && _fim > _ini && _assunto.text.trim().isNotEmpty;
    final pessoas = ['Convidar uma pessoa', ...s.pessoas.map((p) => p.nome)];
    final ate = LfCampoData.ler(_ate.text) ?? data;
    final ocorrencias = _ocorrencias(data, ate);
    final doDia = s.reservasAtivas().where((r) {
      return r.salaIdx == salaIdxGlobal && r.dia.year == data.year && r.dia.month == data.month && r.dia.day == data.day;
    });

    final form = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const LfTituloGrupo.espaco(),
      LfBlocoNumerado(
        numero: 1,
        titulo: 'Sala e horário',
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Wrap(spacing: 12, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.end, children: [
            LfSelecao<int>(
              rotulo: 'Sala',
              valor: _sala,
              largura: 240,
              opcoes: indicesAtivos,
              rotuloDe: (i) => todas[i].nome,
              aoMudar: (v) => setState(() => _sala = v),
            ),
            SizedBox(width: 160, child: LfCampoData(rotulo: 'Data', controlador: _data, obrigatorio: true, aoMudar: (_) => setState(() {}))),
            LfSelecao<double>(rotulo: 'Início', valor: _ini, largura: 120, opcoes: agendaHoras, rotuloDe: agendaHh, aoMudar: (v) => setState(() => _ini = v)),
            LfSelecao<double>(rotulo: 'Fim', valor: _fim, largura: 120, opcoes: agendaHoras, rotuloDe: agendaHh, aoMudar: (v) => setState(() => _fim = v)),
          ]),
          const SizedBox(height: 12),
          LfCampo(rotulo: 'Assunto', obrigatorio: true, controlador: _assunto, aoMudar: (_) => setState(() {})),
          const SizedBox(height: 12),
          if (conf != null)
            AgendaAviso(
              tom: LfCores.erroTexto,
              fundo: LfCores.humorRuimFundo,
              icone: Icons.event_busy_outlined,
              titulo: s.mensagemConflito(conf),
              texto: '${s.pessoa(conf.autorId)?.nome ?? ''} reservou para "${conf.assunto}". Próximo horário livre: ${agendaHh(conf.fim)}.',
              acao: LfBotao.contorno(
                rotulo: 'Usar ${agendaHh(conf.fim)}',
                pequeno: true,
                aoTocar: () => setState(() {
                  final d = _fim - _ini;
                  _ini = conf.fim;
                  _fim = conf.fim + d;
                }),
              ),
            )
          else if (excede)
            AgendaAviso(
              tom: LfCores.avisoTexto,
              fundo: LfCores.humorNeutroFundo,
              icone: Icons.timer_outlined,
              titulo: 'Limite de ${sala.limiteHoras} h por reserva nesta sala',
              texto: 'Reduza o horário ou peça ao RH para liberar.',
            )
          else
            AgendaAviso(
              tom: LfCores.okTexto,
              fundo: LfCores.humorBomFundo,
              icone: Icons.check_circle_outline,
              titulo: 'Sala livre das ${agendaHh(_ini)} às ${agendaHh(_fim)}',
              texto: '${sala.nome} · ${sala.capacidade} lugares · ${sala.recursos}',
            ),
        ]),
      ),
      const SizedBox(height: 16),
      LfBlocoNumerado(
        numero: 2,
        titulo: 'Repetição',
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Wrap(spacing: 12, runSpacing: 12, children: [
            LfSelecao<String>(
              rotulo: 'Repetir',
              valor: _repete,
              largura: 220,
              opcoes: const ['Não repete', 'Todo dia útil', 'Toda semana', 'Todo mês'],
              rotuloDe: (x) => x,
              aoMudar: (v) => setState(() => _repete = v),
            ),
            if (_repete != 'Não repete') SizedBox(width: 160, child: LfCampoData(rotulo: 'Até', controlador: _ate, aoMudar: (_) => setState(() {}))),
          ]),
          if (_repete != 'Não repete') ...[
            const SizedBox(height: 8),
            Text('Cria $ocorrencias reservas. Se alguma data estiver ocupada, o Lifera pula e segue.', style: LfTexto.rotulo),
          ],
        ]),
      ),
      const SizedBox(height: 16),
      LfBlocoNumerado(
        numero: 3,
        titulo: 'Pessoas na reunião',
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          LfSelecao<String>(
            rotulo: 'Convidar',
            valor: _add,
            largura: 300,
            opcoes: pessoas,
            rotuloDe: (x) => x,
            aoMudar: (v) => setState(() {
              if (v != pessoas.first && !_convidados.contains(v) && _convidados.length < sala.capacidade) {
                _convidados.add(v);
              }
              _add = pessoas.first;
            }),
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final p in _convidados) LfFiltroChip(rotulo: p, ativo: true, aoTocar: () => setState(() => _convidados.remove(p))),
          ]),
          const SizedBox(height: 6),
          Text('${_convidados.length + 1} de ${sala.capacidade} lugares', style: LfTexto.legenda),
        ]),
      ),
    ]);

    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const LfTituloGrupo('Regras desta sala'),
      Container(
        decoration: BoxDecoration(
          color: LfCores.superficie,
          borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
          border: Border.all(color: LfCores.borda),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Column(children: [
          LfLinhaDado(icone: Icons.lock_open_outlined, rotulo: 'Quem pode reservar', valor: sala.quemPodeReservar),
          const LfRegra(),
          LfLinhaDado(icone: Icons.timer_outlined, rotulo: 'Limite por reserva', valor: '${sala.limiteHoras} horas'),
          const LfRegra(),
          LfLinhaDado(icone: Icons.groups_outlined, rotulo: 'Capacidade', valor: '${sala.capacidade} pessoas'),
        ]),
      ),
      const LfTituloGrupo('Neste dia', topo: 14),
      Container(
        decoration: BoxDecoration(
          color: LfCores.superficie,
          borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
          border: Border.all(color: LfCores.borda),
        ),
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final o in doDia)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                SizedBox(width: 96, child: Text('${agendaHh(o.inicio)} – ${agendaHh(o.fim)}', style: LfTexto.forte.copyWith(fontSize: 13))),
                Expanded(
                  child: Text(
                    '${o.assunto} · ${s.pessoa(o.autorId)?.nome ?? ''}',
                    style: LfTexto.rotulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ]),
            ),
          if (doDia.isEmpty) Text('Livre o dia todo.', style: LfTexto.rotulo),
        ]),
      ),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: LfCores.superficie,
          borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
          border: Border.all(color: LfCores.borda),
        ),
        child: Row(children: [
          Expanded(child: LfBotao.contorno(rotulo: 'Cancelar', expandir: true, aoTocar: widget.aoFechar)),
          const SizedBox(width: 8),
          Expanded(
            child: LfBotao(
              rotulo: 'Reservar',
              icone: Icons.meeting_room_outlined,
              expandir: true,
              aoTocar: !ok
                  ? null
                  : () {
                      final criadas = s.reservarRecorrente(
                        salaIdx: salaIdxGlobal,
                        inicio: data,
                        ate: _repete == 'Não repete' ? data : ate,
                        horaIni: _ini,
                        horaFim: _fim,
                        assunto: _assunto.text.trim(),
                        repeticao: _repete,
                      );
                      lfAviso(context, criadas.length > 1 ? '${criadas.length} reservas criadas' : 'Sala reservada');
                      widget.aoFechar();
                    },
            ),
          ),
        ]),
      ),
    ]);

    return LfPagina(filhos: [
      AgendaTrilha(folha: 'Reservar sala', voltar: widget.aoFechar),
      const SizedBox(height: 10),
      const LfCabecalhoTela(titulo: 'Reservar sala', descricao: 'O Lifera impede reserva em horário ocupado'),
      const SizedBox(height: LfMedidas.e14),
      LfLayoutLateral(principal: form, lateral: lateral, larguraLateral: 380),
    ]);
  }
}
