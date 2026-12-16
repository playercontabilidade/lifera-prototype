import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/acesso/modulo.dart';
import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';
import '../../core/util/formatos.dart';
import '../../dados/ponto/agenda_ponto.dart';
import '../../dados/ponto/enums_ponto.dart';
import 'ferias_coletivas_modal.dart';

/// Estado de quem não é RH nem Admin nas telas de gestão do Ponto (F5).
Widget pontoSemAcesso(String titulo, String descricao) => LfPagina(filhos: [
      LfCabecalhoTela(titulo: titulo, descricao: descricao),
      const SizedBox(height: LfMedidas.e14),
      const LfCartao(
        filho: LfVazio(
          icone: Icons.lock_outline,
          titulo: 'Só o RH e o Admin acessam esta área',
          texto: 'Para mudar esse cadastro, fale com o RH.',
        ),
      ),
    ]);

bool pontoGestao(SessaoDemo s) => s.perfil == Perfil.admin || s.perfil == Perfil.rh;

/// Ponto F5 · Férias (`/ferias`). Só Admin e RH veem a gestão; nada grava.
class FeriasTela extends StatefulWidget {
  const FeriasTela({super.key});

  @override
  State<FeriasTela> createState() => _FeriasTelaState();
}

class _FeriasTelaState extends State<FeriasTela> {
  SituacaoFerias _ind = SituacaoFerias.emGozo;
  int _sel = 0;

  static IconData _icone(SituacaoFerias i) => switch (i) {
        SituacaoFerias.pedido => Icons.inbox_outlined,
        SituacaoFerias.aVencer => Icons.hourglass_bottom,
        SituacaoFerias.programada => Icons.event_outlined,
        SituacaoFerias.emGozo => Icons.beach_access_outlined,
      };

  static String _dias(int n) => Fmt.plural(n, 'dia', 'dias');

  static String _detalhe(PeriodoFerias x) => switch (x.situacao) {
        SituacaoFerias.emGozo => 'Em gozo · ${_dias(x.dias)}',
        SituacaoFerias.programada => 'Programadas · ${_dias(x.dias)}',
        SituacaoFerias.pedido => 'Pedido de ${_dias(x.dias)}',
        SituacaoFerias.aVencer => 'Vence em ${x.venceEm == null ? '—' : Fmt.data(x.venceEm!)}',
      };

  static String _periodo(PeriodoFerias x) =>
      x.inicio == null ? 'Saldo de ${_dias(x.dias)}' : '${Fmt.data(x.inicio!)} a ${Fmt.data(x.fim!)}';

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    if (!pontoGestao(s)) return pontoSemAcesso('Férias', 'Pedidos, períodos e férias coletivas');

    final todos = s.ferias;
    int conta(SituacaoFerias i) => todos.where((x) => x.situacao == i).length;
    final lista = [for (final x in todos) if (x.situacao == _ind) x];
    final sel = lista.isEmpty ? null : lista[_sel.clamp(0, lista.length - 1)];
    final pessoaSel = sel == null ? null : s.pessoa(sel.pessoaId);

    final marcas = <DateTime, Set<LfMarca>>{};
    for (final x in todos) {
      if (x.inicio == null) continue;
      if (x.situacao != SituacaoFerias.emGozo && x.situacao != SituacaoFerias.programada) continue;
      for (var d = 0; d < x.dias; d++) {
        final dia = x.inicio!.add(Duration(days: d));
        (marcas[DateTime(dia.year, dia.month, dia.day)] ??= {}).add(LfMarca.ferias);
      }
    }

    final indicadores = LayoutBuilder(builder: (context, c) {
      final col = c.maxWidth < 700 ? 2 : 4;
      final w = (c.maxWidth - 12 * (col - 1)) / col;
      return Wrap(spacing: 12, runSpacing: 12, children: [
        for (final i in SituacaoFerias.values)
          SizedBox(
            width: w,
            child: Semantics(
              button: true,
              selected: _ind == i,
              label: '${i.rotulo}, ${conta(i)}',
              child: InkWell(
                key: ValueKey('ferias-ind-${i.name}'),
                onTap: () => setState(() {
                  _ind = i;
                  _sel = 0;
                }),
                borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: LfCores.superficie,
                    borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
                    border: Border.all(color: _ind == i ? LfCores.primaria : LfCores.borda, width: _ind == i ? 2 : 1),
                  ),
                  child: Row(children: [
                    Icon(_icone(i), size: 22, color: _ind == i ? LfCores.primaria : LfCores.textoFraco),
                    const SizedBox(width: 12),
                    Expanded(child: Text(i.rotulo, style: LfTexto.corpo2, maxLines: 2)),
                    Text('${conta(i)}', style: LfTexto.kpi),
                  ]),
                ),
              ),
            ),
          ),
      ]);
    });

    final principal = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LfTituloGrupo(_ind.rotulo, n: lista.length),
      if (lista.isEmpty)
        const LfCartao(filho: LfVazio(icone: Icons.beach_access_outlined, titulo: 'Nenhum período aqui', texto: 'Nada nesta situação agora.'))
      else
        LfCartao(
          semPadding: true,
          filho: Column(children: [
            for (final (i, x) in lista.indexed) ...[
              if (i > 0) const Divider(height: 1, color: LfCores.borda),
              InkWell(
                key: ValueKey('ferias-linha-${x.id}'),
                onTap: () => setState(() => _sel = i),
                child: Container(
                  color: x == sel ? LfCores.primaria50 : null,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(children: [
                    LfAvatar(nome: s.pessoa(x.pessoaId)?.nome ?? '—', tamanho: 36),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(s.pessoa(x.pessoaId)?.nome ?? '—', style: LfTexto.forte, overflow: TextOverflow.ellipsis),
                        Text(_detalhe(x), style: LfTexto.rotulo),
                      ]),
                    ),
                    if (x.inicio != null) ...[
                      const SizedBox(width: 12),
                      Flexible(child: Text(_periodo(x), style: LfTexto.corpo2, textAlign: TextAlign.right)),
                    ],
                  ]),
                ),
              ),
            ],
          ]),
        ),
      const SizedBox(height: 16),
      LfCartao(
        titulo: 'Calendário de férias',
        descricao: 'Em gozo e programadas',
        icone: Icons.calendar_month_outlined,
        filho: LfCalendarioMes(marcas: marcas),
      ),
    ]);

    final departamentos = s.departamentos;
    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const LfTituloGrupo.espaco(),
      LfCartao(
        titulo: pessoaSel?.nome ?? 'Colaborador',
        descricao: pessoaSel == null ? 'Escolha uma linha da lista' : '${pessoaSel.departamento} · ${pessoaSel.cargo}',
        icone: Icons.person_outline,
        filho: sel == null
            ? Text('Os dados aparecem aqui.', style: LfTexto.rotulo)
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                LfLinhaDado(icone: Icons.event_outlined, rotulo: 'Período', valor: _periodo(sel)),
                LfLinhaDado(icone: Icons.timelapse, rotulo: 'Situação', valor: _detalhe(sel)),
                const SizedBox(height: 6),
                const LfRegra(),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  if (sel.situacao == SituacaoFerias.pedido) ...[
                    // D5: proposta do mockup; só avisa.
                    LfBotao(rotulo: 'Aprovar', icone: Icons.check, pequeno: true, aoTocar: () => lfAviso(context, 'Protótipo: nada foi salvo')),
                    LfBotao.contorno(rotulo: 'Recusar', pequeno: true, aoTocar: () => lfAviso(context, 'Protótipo: nada foi salvo')),
                  ],
                  LfBotao.fantasma(
                    rotulo: 'Ver perfil',
                    icone: Icons.person_outline,
                    pequeno: true,
                    aoTocar: () => context.go('/pessoas/colaboradores/${sel.pessoaId}'),
                  ),
                ]),
              ]),
      ),
      const SizedBox(height: 16),
      LfCartao(
        titulo: 'Férias coletivas',
        descricao: Fmt.plural(s.feriasColetivas.length, 'período cadastrado', 'períodos cadastrados'),
        icone: Icons.groups_outlined,
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final c in s.feriasColetivas)
            LfLinhaDado(
              icone: Icons.event_repeat_outlined,
              rotulo: '${Fmt.data(c.inicio)} a ${Fmt.data(c.fim)}',
              valor: '${_dias(c.dias)} · ${[for (final d in departamentos) if (c.departamentoIds.contains(d.id)) d.nome].join(', ')}',
            ),
          const SizedBox(height: 8),
          LfBotao.contorno(rotulo: 'Nova férias coletivas', icone: Icons.add, pequeno: true, aoTocar: () => abrirFeriasColetivasModal(context)),
        ]),
      ),
    ]);

    return LfPagina(filhos: [
      const LfCabecalhoTela(titulo: 'Férias', descricao: 'Pedidos, períodos e férias coletivas'),
      const SizedBox(height: LfMedidas.e14),
      indicadores,
      const SizedBox(height: LfMedidas.e16),
      LfHeroi(
        cor: LfCores.primaria,
        icone: Icons.beach_access_outlined,
        etiqueta: 'Ponto · Férias',
        titulo: '${Fmt.plural(conta(SituacaoFerias.emGozo), 'pessoa', 'pessoas')} em gozo e '
            '${conta(SituacaoFerias.aVencer)} com período prestes a vencer',
        texto: 'Férias coletivas respeitam a CLT: no mínimo 10 dias e comunicação aos empregados 15 dias antes.',
        acao: LfBotao.claro(rotulo: 'Férias coletivas', icone: Icons.groups_outlined, aoTocar: () => abrirFeriasColetivasModal(context)),
      ),
      const SizedBox(height: LfMedidas.e16),
      LfLayoutLateral(principal: principal, lateral: lateral, larguraLateral: 420),
    ]);
  }
}
