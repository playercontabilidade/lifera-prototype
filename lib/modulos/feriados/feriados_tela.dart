import 'package:flutter/material.dart';

import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';
import '../../core/util/formatos.dart';
import '../../dados/ponto/agenda_ponto.dart';
import 'feriado_modal.dart';
import 'lembrete_modal.dart';

class _Ev {
  _Ev.feriado(Feriado f)
      : data = f.data,
        titulo = f.descricao,
        feriado = f,
        lembrete = null;
  _Ev.lembrete(Lembrete l)
      : data = l.data,
        titulo = l.titulo,
        feriado = null,
        lembrete = l;

  final DateTime data;
  final String titulo;
  final Feriado? feriado;
  final Lembrete? lembrete;
}

/// Ponto F4 · Feriados e lembretes (`/feriados`). Só Admin e RH; nada grava.
class FeriadosTela extends StatefulWidget {
  const FeriadosTela({super.key});

  @override
  State<FeriadosTela> createState() => _FeriadosTelaState();
}

class _FeriadosTelaState extends State<FeriadosTela> {
  String _filtro = 'todos';
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final eventos = <_Ev>[
      for (final f in s.feriados) _Ev.feriado(f),
      for (final l in s.lembretes) _Ev.lembrete(l),
    ]..sort((a, b) => a.data.compareTo(b.data));
    final nFer = s.feriados.length;
    final nLem = s.lembretes.length;
    final ano = DateTime.now().year;
    final lista = [
      for (final e in eventos)
        if ((_filtro == 'todos' || (_filtro == 'feriados') == (e.feriado != null)) && Fmt.casa(_busca, [e.titulo])) e,
    ];
    final marcas = <DateTime, Set<LfMarca>>{};
    for (final e in eventos) {
      (marcas[DateTime(e.data.year, e.data.month, e.data.day)] ??= {}).add(e.feriado != null ? LfMarca.feriado : LfMarca.lembrete);
    }
    final agora = DateTime.now();
    final hoje = DateTime(agora.year, agora.month, agora.day);
    final proximo = eventos.where((e) => !e.data.isBefore(hoje)).firstOrNull;

    final principal = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LfTituloGrupo('Eventos de $ano', n: lista.length),
      if (lista.isEmpty)
        const LfCartao(filho: LfVazio(icone: Icons.event_busy_outlined, titulo: 'Nada por aqui', texto: 'Nenhum evento combina com o filtro.'))
      else
        LfCartao(
          semPadding: true,
          filho: Column(children: [
            for (final (i, e) in lista.indexed) ...[
              if (i > 0) const Divider(height: 1, color: LfCores.borda),
              _LinhaEvento(
                ev: e,
                locais: {for (final l in s.locais) l.id: l.apelido},
                aoTocar: () => e.feriado != null ? abrirFeriadoModal(context, feriado: e.feriado) : abrirLembreteModal(context, lembrete: e.lembrete),
              ),
            ],
          ]),
        ),
    ]);

    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const LfTituloGrupo('Calendário'),
      LfCartao(filho: LfCalendarioMes(marcas: marcas)),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: LfCores.nota,
          borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
          border: Border.all(color: LfCores.notaBorda),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.info_outline, size: 18, color: LfCores.avisoTexto),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'A Agenda da Intranet mostra estes feriados, só para leitura. Quem contrata só a Intranet não depende do Ponto.',
              style: LfTexto.corpo2.copyWith(color: LfCores.avisoTexto),
            ),
          ),
        ]),
      ),
    ]);

    return LfPagina(filhos: [
      const LfCabecalhoTela(titulo: 'Feriados e lembretes', descricao: 'Dias sem expediente por local de trabalho e avisos do RH'),
      const SizedBox(height: LfMedidas.e14),
      LfAbas<String>(
        abas: [
          LfAba('todos', 'Todos', contagem: nFer + nLem),
          LfAba('feriados', 'Feriados', contagem: nFer),
          LfAba('lembretes', 'Lembretes', contagem: nLem),
        ],
        selecionada: _filtro,
        aoTrocar: (v) => setState(() => _filtro = v),
        direita: LfBusca(dica: 'Pesquisar', largura: 220, compacta: true, aoMudar: (v) => setState(() => _busca = v)),
      ),
      const SizedBox(height: LfMedidas.e16),
      LfHeroi(
        cor: LfCores.primaria,
        icone: Icons.event_available_outlined,
        etiqueta: 'Ponto · Feriados e lembretes',
        titulo: '${Fmt.plural(nFer, 'feriado', 'feriados')} e ${Fmt.plural(nLem, 'lembrete', 'lembretes')} em $ano',
        texto: proximo == null
            ? 'Nenhum evento à frente.'
            : 'Próximo: ${proximo.titulo}, ${Fmt.diaMes(proximo.data)}. Feriado vale para todos os locais, a não ser que você escolha locais.',
        acao: Wrap(spacing: 8, runSpacing: 8, children: [
          LfBotao.claro(rotulo: 'Novo feriado', icone: Icons.add, aoTocar: () => abrirFeriadoModal(context)),
          LfBotao.claro(rotulo: 'Novo lembrete', icone: Icons.add_alert_outlined, aoTocar: () => abrirLembreteModal(context)),
        ]),
      ),
      const SizedBox(height: LfMedidas.e16),
      LfLayoutLateral(principal: principal, lateral: lateral, larguraLateral: 380),
    ]);
  }
}

class _LinhaEvento extends StatelessWidget {
  const _LinhaEvento({required this.ev, required this.locais, required this.aoTocar});

  final _Ev ev;
  final Map<String, String> locais;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final f = ev.feriado;
    final cor = f != null ? LfCores.erro : LfCores.primaria;
    final onde = f == null
        ? '${ev.lembrete!.hora} · ${Fmt.plural(ev.lembrete!.destinatarioIds.length, 'destinatário', 'destinatários')}'
        : f.localIds.isEmpty
            ? 'Todos os locais'
            : [for (final id in f.localIds) locais[id] ?? id].join(', ');
    final origem = f == null ? 'Lembrete' : '${f.tipo.rotulo} · ${f.automatico ? 'Automático' : 'Manual'}';
    return InkWell(
      onTap: aoTocar,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(children: [
          Container(
            width: 46,
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(color: cor.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(6)),
            child: Column(children: [
              Text(Fmt.mesCurto(ev.data.month).toUpperCase(), style: LfTexto.legenda.copyWith(color: cor, fontWeight: FontWeight.w700)),
              Text('${ev.data.day}', style: LfTexto.tituloCartao.copyWith(color: cor)),
            ]),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(ev.titulo, style: LfTexto.forte),
              const SizedBox(height: 2),
              Text('$origem · $onde', style: LfTexto.rotulo, maxLines: 1, overflow: TextOverflow.ellipsis),
            ]),
          ),
          if (f != null && f.recorrente) ...[const LfSelo(icone: Icons.repeat, texto: 'Todo ano'), const SizedBox(width: 8)],
          if (f != null && !f.ativo) const LfSelo(texto: 'Inativo'),
          const SizedBox(width: 8),
          const Icon(Icons.edit_outlined, size: 18, color: LfCores.textoFraco),
        ]),
      ),
    );
  }
}
