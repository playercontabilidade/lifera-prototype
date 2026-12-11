import 'package:flutter/material.dart';

import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';
import '../../dados/ponto/agenda_ponto.dart';
import '../../dados/ponto/enums_ponto.dart';
import '../pessoas/interruptor_linha.dart';

/// Modal Novo/Editar feriado (Ponto F4). Nada grava: salvar só avisa.
void abrirFeriadoModal(BuildContext context, {Feriado? feriado}) {
  final desc = TextEditingController(text: feriado?.descricao ?? '');
  final data = TextEditingController(text: feriado == null ? '' : LfCampoData.formatar(feriado.data));
  var tipo = feriado?.tipo ?? TipoFeriado.nacional;
  var recorrente = feriado?.recorrente ?? false;
  var ativo = feriado?.ativo ?? true;
  final locaisSel = <String>{...?feriado?.localIds};
  final locais = context.sessao.locais;
  var tentou = false;
  StateSetter? atualizar;

  Widget erro(String texto) => Padding(padding: const EdgeInsets.only(top: 6), child: Text(texto, style: LfTexto.rotulo.copyWith(color: LfCores.erroTexto)));

  lfAbrirModal<void>(
    context,
    titulo: feriado == null ? 'Novo feriado' : 'Editar feriado',
    subtitulo: 'Dia sem expediente ou ponto facultativo',
    formulario: true,
    rotuloAcao: 'Salvar',
    validar: () {
      tentou = true;
      atualizar?.call(() {});
      return desc.text.trim().isNotEmpty && LfCampoData.ler(data.text.trim()) != null;
    },
    aoConfirmar: () => lfAviso(context, 'Protótipo: nada foi salvo'),
    corpo: StatefulBuilder(builder: (context, set) {
      atualizar = set;
      return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        LfCampo(rotulo: 'Descrição do feriado', obrigatorio: true, dica: 'Até 100 caracteres', controlador: desc, aoMudar: (_) => set(() {})),
        if (tentou && desc.text.trim().isEmpty) erro('Descrição é obrigatória'),
        const SizedBox(height: 14),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              LfCampoData(rotulo: 'Data', obrigatorio: true, controlador: data, aoMudar: (_) => set(() {})),
              if (tentou && LfCampoData.ler(data.text.trim()) == null) erro('Data é obrigatória'),
            ]),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: LfSelecao<TipoFeriado>(
              largura: double.infinity,
              rotulo: 'Tipo de feriado',
              valor: tipo,
              opcoes: TipoFeriado.values,
              rotuloDe: (t) => t.rotulo,
              aoMudar: (v) => set(() => tipo = v),
            ),
          ),
        ]),
        const SizedBox(height: 14),
        InterruptorLinha(rotulo: 'Recorrente (todo ano)', ajuda: 'Repete na mesma data a cada ano', valor: recorrente, aoMudar: (v) => set(() => recorrente = v)),
        const SizedBox(height: 8),
        InterruptorLinha(rotulo: 'Ativo', ajuda: 'Inativo não conta nas escalas nem na Agenda da Intranet', valor: ativo, aoMudar: (v) => set(() => ativo = v)),
        const SizedBox(height: 14),
        Text('Locais de trabalho (opcional)', style: LfTexto.rotulo),
        const SizedBox(height: 6),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final l in locais)
            LfFiltroChip(
              rotulo: l.apelido,
              ativo: locaisSel.contains(l.id),
              aoTocar: () => set(() => locaisSel.contains(l.id) ? locaisSel.remove(l.id) : locaisSel.add(l.id)),
            ),
        ]),
        const SizedBox(height: 6),
        Text('Se nenhum for selecionado, o feriado vale para todos os locais de trabalho.', style: LfTexto.rotulo),
      ]);
    }),
  );
}
