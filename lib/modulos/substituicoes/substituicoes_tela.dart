import 'package:flutter/material.dart';

import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';
import '../../core/util/formatos.dart';
import '../../dados/exemplos.dart';
import '../../dados/ponto/enums_ponto.dart';
import '../ferias/ferias_tela.dart' show pontoGestao, pontoSemAcesso;
import 'substituicao_modal.dart';

/// Ponto F5 · Substituições de jornada (`/substituicoes`). Só Admin e RH; nada grava.
class SubstituicoesTela extends StatefulWidget {
  const SubstituicoesTela({super.key});

  @override
  State<SubstituicoesTela> createState() => _SubstituicoesTelaState();
}

class _SubstituicoesTelaState extends State<SubstituicoesTela> {
  static DateTime get _hoje => DateTime(Exemplos.hoje.year, Exemplos.hoje.month, Exemplos.hoje.day);

  String _pessoa = 'todos';
  final _ini = TextEditingController(text: LfCampoData.formatar(_hoje.subtract(const Duration(days: 30))));
  final _fim = TextEditingController(text: LfCampoData.formatar(_hoje.add(const Duration(days: 30))));
  var _aplicado = (
    pessoa: 'todos',
    ini: _hoje.subtract(const Duration(days: 30)),
    fim: _hoje.add(const Duration(days: 30)),
  );

  @override
  void dispose() {
    _ini.dispose();
    _fim.dispose();
    super.dispose();
  }

  /// O filtro só vale ao tocar em "Filtrar" (spec §6.4).
  void _filtrar() => setState(() => _aplicado = (
        pessoa: _pessoa,
        ini: LfCampoData.ler(_ini.text.trim()) ?? _aplicado.ini,
        fim: LfCampoData.ler(_fim.text.trim()) ?? _aplicado.fim,
      ));

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    if (!pontoGestao(s)) return pontoSemAcesso('Substituições de jornada', 'Quem cobre quem, e em qual dia');
    String nome(String id) => s.pessoa(id)?.nome ?? '—';
    final todas = s.substituicoes;
    final lista = [
      for (final x in todas)
        if ((_aplicado.pessoa == 'todos' || x.originalId == _aplicado.pessoa || x.substitutoId == _aplicado.pessoa) &&
            !x.data.isBefore(_aplicado.ini) &&
            !x.data.isAfter(_aplicado.fim))
          x,
    ]..sort((a, b) => a.data.compareTo(b.data));

    final colaborador = LfSelecao<String>(
      largura: double.infinity,
      rotulo: 'Colaborador (opcional)',
      valor: _pessoa,
      opcoes: ['todos', for (final p in s.pessoas) p.id],
      rotuloDe: (id) => id == 'todos' ? 'Todos' : nome(id),
      aoMudar: (v) => setState(() => _pessoa = v),
    );
    final inicio = LfCampoData(rotulo: 'Início', controlador: _ini);
    final fim = LfCampoData(rotulo: 'Fim', controlador: _fim);
    final filtrar = LfBotao.contorno(rotulo: 'Filtrar', icone: Icons.filter_alt_outlined, aoTocar: _filtrar);

    final filtros = LfCartao(
      filho: LayoutBuilder(builder: (context, c) {
        if (c.maxWidth < 640) {
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            colaborador,
            const SizedBox(height: 12),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(child: inicio),
              const SizedBox(width: 12),
              Expanded(child: fim),
            ]),
            const SizedBox(height: 12),
            Align(alignment: Alignment.centerLeft, child: filtrar),
          ]);
        }
        return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(flex: 2, child: colaborador),
          const SizedBox(width: 12),
          Expanded(child: inicio),
          const SizedBox(width: 12),
          Expanded(child: fim),
          const SizedBox(width: 12),
          filtrar,
        ]);
      }),
    );

    final principal = LfCartao(
      titulo: 'Substituições no período',
      descricao: Fmt.plural(lista.length, 'registro', 'registros'),
      icone: Icons.swap_horiz,
      semPadding: true,
      filho: lista.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(16),
              child: LfVazio(icone: Icons.swap_horiz, titulo: 'Nenhuma substituição no período', texto: 'Mude as datas ou o colaborador.'),
            )
          : Column(children: [
              for (final x in lista) ...[
                const Divider(height: 1, color: LfCores.borda),
                Padding(
                  key: ValueKey('substituicao-${x.id}'),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(children: [
                    Container(
                      width: 46,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(color: LfCores.primaria50, borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa)),
                      child: Column(children: [
                        Text(Fmt.mesCurto(x.data.month).toUpperCase(),
                            style: LfTexto.legenda.copyWith(color: LfCores.primaria, fontWeight: FontWeight.w700)),
                        Text('${x.data.day}', style: LfTexto.tituloCartao.copyWith(color: LfCores.primaria)),
                      ]),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 6, children: [
                          Text(nome(x.originalId), style: LfTexto.forte),
                          const Icon(Icons.arrow_forward, size: 16, color: LfCores.texto),
                          Text(nome(x.substitutoId), style: LfTexto.forte),
                        ]),
                        Text(
                          'Jornada ${Fmt.horaDoDia(x.jornada.entrada)} às ${Fmt.horaDoDia(x.jornada.saida)}'
                          '${x.motivo.isEmpty ? '' : ' · ${x.motivo}'}',
                          style: LfTexto.rotulo,
                        ),
                      ]),
                    ),
                    const SizedBox(width: 12),
                    Flexible(child: LfSelo(texto: x.tipo.rotulo)),
                  ]),
                ),
              ],
            ]),
    );

    final lateral = LfCartao(
      titulo: 'Por tipo',
      descricao: 'No período filtrado',
      icone: Icons.pie_chart_outline,
      filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final t in TipoSubstituicao.values)
          LfLinhaDado(
            icone: Icons.swap_horiz,
            rotulo: t.rotulo,
            valor: Fmt.plural(lista.where((x) => x.tipo == t).length, 'registro', 'registros'),
          ),
        const SizedBox(height: 6),
        const LfRegra(),
        const SizedBox(height: 10),
        Text(
          'Substituição programada: o substituto assume a jornada do original numa data. '
          'Troca de turno: dois colaboradores trocam as jornadas. Cobertura por ausência: alguém cobre uma falta.',
          style: LfTexto.rotulo,
        ),
      ]),
    );

    return LfPagina(filhos: [
      const LfCabecalhoTela(titulo: 'Substituições de jornada', descricao: 'Quem cobre quem, e em qual dia'),
      const SizedBox(height: LfMedidas.e14),
      filtros,
      const SizedBox(height: LfMedidas.e16),
      LfHeroi(
        cor: LfCores.primaria,
        icone: Icons.swap_horiz,
        etiqueta: 'Ponto · Substituições',
        titulo: '${Fmt.plural(todas.length, 'substituição', 'substituições')} nos últimos e próximos 30 dias',
        texto: 'A jornada que o substituto assume vem da escala do colaborador original.',
        acao: LfBotao.claro(rotulo: 'Nova substituição', icone: Icons.add, aoTocar: () => abrirSubstituicaoModal(context)),
      ),
      const SizedBox(height: LfMedidas.e16),
      LfLayoutLateral(principal: principal, lateral: lateral, larguraLateral: 380),
    ]);
  }
}
