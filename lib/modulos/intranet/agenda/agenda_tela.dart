import 'package:flutter/material.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../core/util/formatos.dart';
import '../../../dados/exemplos.dart';
import '../../../dados/modelos.dart';

class AgendaTela extends StatefulWidget {
  const AgendaTela({super.key});

  @override
  State<AgendaTela> createState() => _AgendaTelaState();
}

class _AgendaTelaState extends State<AgendaTela> {
  bool _salas = false;
  late int _dia = Exemplos.hoje.day;

  List<Evento> get _eventos => Exemplos.eventos();

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final gestao = s.perfil == Perfil.rh || s.perfil == Perfil.admin;
    return LfPagina(filhos: [
      LfCabecalhoTela(
        titulo: 'Agenda e salas',
        descricao: 'Eventos da empresa e reserva das salas de reunião',
        acoes: [
          if (gestao || _salas)
            LfBotao(
              rotulo: _salas ? 'Reservar sala' : 'Novo evento',
              icone: _salas ? Icons.meeting_room_outlined : Icons.add,
              aoTocar: () => _salas ? _abrirReserva(context, 0, 14) : lfAviso(context, 'Novo evento em breve', ok: false),
            ),
        ],
      ),
      const SizedBox(height: LfMedidas.e14),
      LfAbas<bool>(
        abas: [
          LfAba(false, 'Agenda', contagem: _eventos.length),
          const LfAba(true, 'Salas', contagem: 4),
        ],
        selecionada: _salas,
        aoTrocar: (v) => setState(() => _salas = v),
      ),
      const SizedBox(height: LfMedidas.e16),
      if (_salas) _SalasPainel(key: ValueKey(s.reservasAtivas().length)) else _agenda(context),
    ]);
  }

  Widget _agenda(BuildContext context) {
    final h = Exemplos.hoje;
    final doDia = _eventos.where((e) => _diaNoMes(e) == _dia).toList();
    final proximos = _eventos.where((e) => _emDias(e) >= 0).toList()..sort((a, b) => a.data.compareTo(b.data));

    final calendario = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const LfTituloGrupo.espaco(),
      _CalendarioMes(
        eventos: _eventos,
        selecionado: _dia,
        aoEscolher: (d) => setState(() => _dia = d),
      ),
    ]);

    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LfTituloGrupo(_dia == h.day ? 'Hoje · ${Fmt.diaMes(DateTime(h.year, h.month, _dia))}' : Fmt.diaMes(DateTime(h.year, h.month, _dia)), n: doDia.length),
      if (doDia.isEmpty)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: LfCores.superficie, borderRadius: BorderRadius.circular(LfMedidas.cantoKpi), border: Border.all(color: LfCores.borda)),
          child: Text('Nada marcado neste dia.', style: LfTexto.corpo2),
        )
      else
        for (final e in doDia)
          Padding(padding: const EdgeInsets.only(bottom: 8), child: _CartaoEvento(evento: e)),
      LfTituloGrupo('Próximos', topo: 14),
      Container(
        decoration: BoxDecoration(color: LfCores.superficie, borderRadius: BorderRadius.circular(LfMedidas.cantoKpi), border: Border.all(color: LfCores.borda)),
        child: Column(children: [
          for (final (i, e) in proximos.take(5).indexed) ...[
            if (i > 0) const LfRegra(),
            InkWell(
              onTap: _diaNoMes(e) > 0 ? () => setState(() => _dia = _diaNoMes(e)) : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(children: [
                  LfBlocoData(data: e.data, ativo: _diaNoMes(e) == _dia),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(e.titulo, style: LfTexto.forte, maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text('${e.hora} · ${e.local}', style: LfTexto.rotulo, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ]),
                  ),
                  Text(_rotuloQuando(e), style: LfTexto.rotulo.copyWith(fontWeight: FontWeight.w600, color: _emDias(e) <= 2 ? LfCores.secundariaTexto : LfCores.texto2)),
                ]),
              ),
            ),
          ],
        ]),
      ),
    ]);

    return LfLayoutLateral(principal: calendario, lateral: lateral, larguraLateral: 380);
  }

  static int _diaNoMes(Evento e) {
    final h = Exemplos.hoje;
    return e.data.year == h.year && e.data.month == h.month ? e.data.day : -1;
  }

  static int _emDias(Evento e) {
    final h = Exemplos.hoje;
    return DateTime(e.data.year, e.data.month, e.data.day).difference(DateTime(h.year, h.month, h.day)).inDays;
  }

  static String _rotuloQuando(Evento e) {
    final d = _emDias(e);
    if (d == 0) return 'hoje';
    if (d == 1) return 'amanhã';
    return 'em $d dias';
  }
}

class _CalendarioMes extends StatelessWidget {
  const _CalendarioMes({required this.eventos, required this.selecionado, required this.aoEscolher});
  final List<Evento> eventos;
  final int selecionado;
  final ValueChanged<int> aoEscolher;

  @override
  Widget build(BuildContext context) {
    final h = Exemplos.hoje;
    final primeiro = DateTime(h.year, h.month, 1);
    final ultimo = DateTime(h.year, h.month + 1, 0).day;
    final vazio = primeiro.weekday % 7;
    const semana = ['Dom', 'Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb'];
    return Container(
      decoration: BoxDecoration(color: LfCores.superficie, borderRadius: BorderRadius.circular(LfMedidas.cantoKpi), border: Border.all(color: LfCores.borda)),
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const LfBotaoIcone(icone: Icons.chevron_left, dica: 'Mês anterior', aoTocar: null),
          Expanded(child: Center(child: Text('${Fmt.mes(h.month)} de ${h.year}', style: LfTexto.tituloCartao.copyWith(fontSize: 17)))),
          const LfBotaoIcone(icone: Icons.chevron_right, dica: 'Próximo mês', aoTocar: null),
        ]),
        const SizedBox(height: 10),
        Row(children: [for (final d in semana) Expanded(child: Center(child: Text(d, style: LfTexto.legenda.copyWith(fontWeight: FontWeight.w700))))]),
        const SizedBox(height: 6),
        for (var l = 0; l * 7 < vazio + ultimo; l++)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var c = 0; c < 7; c++)
                Expanded(
                  child: Builder(builder: (context) {
                    final dia = l * 7 + c - vazio + 1;
                    if (dia < 1 || dia > ultimo) return const SizedBox(height: 78);
                    final evs = eventos.where((e) => _AgendaTelaState._diaNoMes(e) == dia).toList();
                    final sel = dia == selecionado;
                    final hoje = dia == h.day;
                    return InkWell(
                      onTap: () => aoEscolher(dia),
                      borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
                      child: Container(
                        height: 78,
                        margin: const EdgeInsets.all(2),
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: sel ? LfCores.primaria50 : (c == 0 || c == 6 ? LfCores.superficie2 : LfCores.superficie),
                          borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
                          border: Border.all(color: sel ? LfCores.primaria : LfCores.regra, width: sel ? 1.5 : 1),
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Container(
                            width: 22,
                            height: 22,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: hoje ? LfCores.primaria : null, shape: BoxShape.circle),
                            child: Text(
                              '$dia',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: hoje || sel ? FontWeight.w700 : FontWeight.w500,
                                color: hoje ? Colors.white : (dia < h.day ? LfCores.textoFraco : LfCores.texto),
                              ),
                            ),
                          ),
                          const SizedBox(height: 3),
                          for (final e in evs.take(2))
                            Container(
                              margin: const EdgeInsets.only(bottom: 2),
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                              decoration: BoxDecoration(color: e.cor, borderRadius: BorderRadius.circular(3)),
                              child: Text(e.titulo, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.white)),
                            ),
                        ]),
                      ),
                    );
                  }),
                ),
            ],
          ),
      ]),
    );
  }
}

class _CartaoEvento extends StatelessWidget {
  const _CartaoEvento({required this.evento});
  final Evento evento;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final participa = s.vai(evento.id);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: LfCores.superficie, borderRadius: BorderRadius.circular(LfMedidas.cantoKpi), border: Border.all(color: LfCores.borda)),
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(width: 4, color: evento.cor),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(evento.titulo, style: LfTexto.forte),
                const SizedBox(height: 4),
                Wrap(spacing: 6, runSpacing: 4, children: [
                  LfPilula(icone: Icons.schedule_outlined, texto: evento.hora),
                  LfPilula(icone: Icons.place_outlined, texto: evento.local),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(child: Text('${s.confirmados(evento)} confirmados', style: LfTexto.rotulo)),
                  participa
                      ? LfBotao.fantasma(rotulo: 'Vou participar', icone: Icons.check_circle, pequeno: true, aoTocar: () => s.alternarPresenca(evento.id))
                      : LfBotao.contorno(rotulo: 'Vou participar', icone: Icons.add_circle_outline, pequeno: true, aoTocar: () => s.alternarPresenca(evento.id)),
                ]),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

class _SalasPainel extends StatefulWidget {
  const _SalasPainel({super.key});
  @override
  State<_SalasPainel> createState() => _SalasPainelState();
}

class _SalasPainelState extends State<_SalasPainel> {
  int _offset = 0;

  DateTime get _diaSel {
    final h = Exemplos.hoje;
    return DateTime(h.year, h.month, h.day + _offset);
  }

  bool _mesmoDia(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final h = Exemplos.hoje;
    final dias = [for (var i = 0; i < 5; i++) DateTime(h.year, h.month, h.day + i)];
    final minhas = s.minhasReservas;
    final doDia = s.reservasAtivas().where((r) => _mesmoDia(r.dia, _diaSel)).toList();

    final grade = Container(
      decoration: BoxDecoration(color: LfCores.superficie, borderRadius: BorderRadius.circular(LfMedidas.cantoKpi), border: Border.all(color: LfCores.borda)),
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            for (final (i, d) in dias.indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              LfFiltroChip(
                rotulo: i == 0 ? 'Hoje ${Fmt.diaMes(d)}' : (i == 1 ? 'Amanhã ${Fmt.diaMes(d)}' : Fmt.diaMes(d)),
                ativo: _offset == i,
                aoTocar: () => setState(() => _offset = i),
              ),
            ],
          ]),
        ),
        const SizedBox(height: 14),
        LayoutBuilder(builder: (context, c) {
          const rotuloW = 150.0;
          const horas = 10;
          final largura = c.maxWidth < 760 ? 760.0 : c.maxWidth;
          final porHora = (largura - rotuloW) / horas;
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: largura,
              child: Column(children: [
                Row(children: [
                  const SizedBox(width: rotuloW),
                  for (var k = 0; k < horas; k++)
                    SizedBox(width: porHora, child: Text('${8 + k}h', style: LfTexto.legenda.copyWith(fontWeight: FontWeight.w600))),
                ]),
                const SizedBox(height: 6),
                for (final (si, sala) in Exemplos.salas.indexed)
                  Container(
                    height: 62,
                    margin: const EdgeInsets.only(bottom: 6),
                    child: Row(children: [
                      SizedBox(
                        width: rotuloW,
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                          Text(sala.nome, style: LfTexto.forte.copyWith(fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                          Text('até ${sala.capacidade} p.', style: LfTexto.legenda, maxLines: 1, overflow: TextOverflow.ellipsis),
                        ]),
                      ),
                      Expanded(
                        child: Stack(children: [
                          Row(children: [
                            for (var k = 0; k < horas; k++)
                              InkWell(
                                onTap: () => _abrirReserva(context, si, 8 + k),
                                child: Container(
                                  width: porHora,
                                  decoration: BoxDecoration(
                                    color: LfCores.superficie2,
                                    border: Border(left: BorderSide(color: LfCores.regra, width: k == 0 ? 0 : 1)),
                                  ),
                                ),
                              ),
                          ]),
                          for (final r in doDia.where((r) => r.salaIdx == si))
                            Positioned(
                              left: (r.inicio - 8) * porHora + 2,
                              width: (r.fim - r.inicio) * porHora - 4,
                              top: 4,
                              bottom: 4,
                              child: Tooltip(
                                message: '${r.assunto} · ${s.pessoa(r.autorId)?.nome ?? ''}',
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: r.autorId == s.eu.id ? LfCores.secundaria50 : LfCores.primaria50,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border(left: BorderSide(color: r.autorId == s.eu.id ? LfCores.secundaria : LfCores.primaria, width: 3)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(r.assunto, maxLines: 1, overflow: TextOverflow.ellipsis, style: LfTexto.forte.copyWith(fontSize: 12)),
                                      Text(r.autorId == s.eu.id ? 'Sua reserva' : (s.pessoa(r.autorId)?.nome ?? ''), maxLines: 1, overflow: TextOverflow.ellipsis, style: LfTexto.legenda),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ]),
                      ),
                    ]),
                  ),
              ]),
            ),
          );
        }),
        const SizedBox(height: 6),
        Row(children: [
          Container(width: 12, height: 12, decoration: BoxDecoration(color: LfCores.superficie2, border: Border.all(color: LfCores.regra), borderRadius: BorderRadius.circular(3))),
          Text('  livre (toque para reservar)   ', style: LfTexto.legenda),
          Container(width: 12, height: 12, decoration: BoxDecoration(color: LfCores.primaria50, borderRadius: BorderRadius.circular(3))),
          Text('  ocupado   ', style: LfTexto.legenda),
          Container(width: 12, height: 12, decoration: BoxDecoration(color: LfCores.secundaria50, borderRadius: BorderRadius.circular(3))),
          Text('  sua reserva', style: LfTexto.legenda),
        ]),
      ]),
    );

    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LfCartao(
        titulo: 'Suas reservas',
        descricao: '${minhas.length} nos próximos dias',
        icone: Icons.event_available_outlined,
        filho: Column(children: [
          for (final r in minhas)
            LfLinhaDado(
              icone: Icons.meeting_room_outlined,
              rotulo: '${Exemplos.salas[r.salaIdx].nome} · ${Fmt.diaMes(r.dia)}',
              valor: '${r.inicio.toInt()}h às ${r.fim % 1 == 0.5 ? '${r.fim.toInt()}h30' : '${r.fim.toInt()}h'} · ${r.assunto}',
              direita: LfBotao.fantasma(rotulo: 'Cancelar', pequeno: true, aoTocar: () => s.cancelarReserva(r.id)),
            ),
        ]),
      ),
      const SizedBox(height: 16),
      LfCartao(
        titulo: 'As salas',
        icone: Icons.info_outline,
        filho: Column(children: [
          for (final (i, sala) in Exemplos.salas.indexed) ...[
            if (i > 0) const LfRegra(),
            LfLinhaDado(icone: Icons.meeting_room_outlined, rotulo: 'até ${sala.capacidade} pessoas', valor: sala.nome, direita: Text(sala.recursos, style: LfTexto.legenda)),
          ],
        ]),
      ),
    ]);

    return LfLayoutLateral(principal: grade, lateral: lateral, larguraLateral: 380);
  }
}

void _abrirReserva(BuildContext context, int salaIdx, int horaInicio) {
  final s = context.sessao;
  final rascunho = _RascunhoReserva(horaInicio);
  final assunto = TextEditingController();
  final chave = GlobalKey<FormState>();
  lfAbrirModal<void>(
    context,
    titulo: 'Reservar ${Exemplos.salas[salaIdx].nome}',
    formulario: true,
    validar: () => chave.currentState?.validate() ?? false,
    rotuloAcao: 'Reservar',
    aoConfirmar: () {
      s.reservar(s.novaReserva(
        salaIdx: salaIdx,
        dia: DateTime(Exemplos.hoje.year, Exemplos.hoje.month, Exemplos.hoje.day),
        inicio: rascunho.inicio.toDouble(),
        fim: rascunho.fim.toDouble(),
        assunto: assunto.text.trim(),
      ));
      lfAviso(context, '${Exemplos.salas[salaIdx].nome} reservada');
    },
    corpo: StatefulBuilder(builder: (context, setLocal) {
      return SizedBox(
        width: 420,
        child: Form(
          key: chave,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: 140,
                child: LfSelecao<int>(
                  rotulo: 'Início',
                  valor: rascunho.inicio,
                  opcoes: [for (var k = 8; k < 18; k++) k],
                  rotuloDe: (x) => '${x}h',
                  aoMudar: (v) => setLocal(() {
                    rascunho.inicio = v;
                    if (rascunho.fim <= rascunho.inicio) rascunho.fim = rascunho.inicio + 1;
                  }),
                ),
              ),
              SizedBox(
                width: 140,
                child: LfSelecao<int>(
                  rotulo: 'Fim',
                  valor: rascunho.fim,
                  opcoes: [for (var k = 9; k <= 18; k++) k],
                  rotuloDe: (x) => '${x}h',
                  aoMudar: (v) => setLocal(() => rascunho.fim = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LfCampo(
            rotulo: 'Assunto',
            obrigatorio: true,
            controlador: assunto,
            dica: 'Ex.: Reunião com fornecedor',
            validador: (v) => (v ?? '').trim().isEmpty ? 'Informe o assunto da reunião' : null,
          ),
          const SizedBox(height: 10),
          Row(children: [
            const Icon(Icons.check_circle_outline, size: 16, color: LfCores.ok),
            const SizedBox(width: 6),
            Expanded(child: Text('Horário livre. Quem estiver na reunião pode ser convidado depois.', style: LfTexto.rotulo)),
          ]),
        ]),
        ),
      );
    }),
  );
}

class _RascunhoReserva {
  _RascunhoReserva(this.inicio) : fim = inicio + 1;
  int inicio;
  int fim;
}