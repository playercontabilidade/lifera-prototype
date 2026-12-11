import 'package:flutter/material.dart';

import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';
import '../../core/util/formatos.dart';
import '../../dados/ponto/agenda_ponto.dart';

/// Modal Novo/Editar lembrete (Ponto F4). Nada grava: salvar só avisa.
void abrirLembreteModal(BuildContext context, {Lembrete? lembrete}) {
  final titulo = TextEditingController(text: lembrete?.titulo ?? '');
  final desc = TextEditingController(text: lembrete?.descricao ?? '');
  final data = TextEditingController(text: LfCampoData.formatar(lembrete?.data ?? DateTime.now()));
  final hora = TextEditingController(text: lembrete?.hora ?? '09:00');
  final marcados = <String>{...?lembrete?.destinatarioIds};
  var busca = '';
  final pessoas = context.sessao.pessoas;
  var tentou = false;
  StateSetter? atualizar;

  Widget erro(String texto) => Padding(padding: const EdgeInsets.only(top: 6), child: Text(texto, style: LfTexto.rotulo.copyWith(color: LfCores.erroTexto)));

  lfAbrirModal<void>(
    context,
    titulo: lembrete == null ? 'Novo lembrete' : 'Editar lembrete',
    subtitulo: 'Aviso do RH que chega aos destinatários na data e hora',
    formulario: true,
    rotuloAcao: 'Salvar',
    validar: () {
      tentou = true;
      atualizar?.call(() {});
      return titulo.text.trim().isNotEmpty && LfCampoData.ler(data.text.trim()) != null;
    },
    aoConfirmar: () => lfAviso(context, 'Protótipo: nada foi salvo'),
    corpo: StatefulBuilder(builder: (context, set) {
      atualizar = set;
      final vistos = [for (final p in pessoas) if (Fmt.casa(busca, [p.nome, p.cargo])) p];
      return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        LfCampo(rotulo: 'Título', obrigatorio: true, dica: 'Até 150 caracteres', controlador: titulo, aoMudar: (_) => set(() {})),
        if (tentou && titulo.text.trim().isEmpty) erro('Título é obrigatório'),
        const SizedBox(height: 14),
        LfCampo(rotulo: 'Descrição', dica: 'Até 500 caracteres', linhas: 3, controlador: desc),
        const SizedBox(height: 14),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              LfCampoData(rotulo: 'Data', obrigatorio: true, controlador: data, aoMudar: (_) => set(() {})),
              if (tentou && LfCampoData.ler(data.text.trim()) == null) erro('Data é obrigatória'),
            ]),
          ),
          const SizedBox(width: 12),
          SizedBox(width: 130, child: LfCampo(rotulo: 'Hora', controlador: hora)),
        ]),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: Text('Destinatários', style: LfTexto.rotulo)),
          Text(Fmt.plural(marcados.length, 'selecionado', 'selecionados'), style: LfTexto.rotulo),
        ]),
        const SizedBox(height: 6),
        LfBusca(dica: 'Buscar colaborador', aoMudar: (v) => set(() => busca = v)),
        const SizedBox(height: 6),
        Container(
          height: 190,
          decoration: BoxDecoration(border: Border.all(color: LfCores.borda), borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa)),
          child: ListView(children: [
            for (final p in vistos)
              InkWell(
                key: ValueKey('dest-${p.id}'),
                onTap: () => set(() => marcados.contains(p.id) ? marcados.remove(p.id) : marcados.add(p.id)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(children: [
                    Checkbox(value: marcados.contains(p.id), onChanged: (v) => set(() => v == true ? marcados.add(p.id) : marcados.remove(p.id))),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(p.nome, style: LfTexto.corpo2),
                        Text(p.cargo, style: LfTexto.rotulo),
                      ]),
                    ),
                  ]),
                ),
              ),
          ]),
        ),
      ]);
    }),
  );
}
