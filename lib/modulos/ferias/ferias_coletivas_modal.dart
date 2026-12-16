import 'package:flutter/material.dart';

import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';

/// Modal "Nova férias coletivas" (Ponto F5, spec §6.3 e D6). Nada grava.
void abrirFeriasColetivasModal(BuildContext context) {
  final inicio = TextEditingController();
  final fim = TextEditingController();
  final deps = <String>{};
  final departamentos = context.sessao.departamentos;
  var arquivo = '';
  var tentou = false;
  StateSetter? atualizar;

  ({DateTime? ini, DateTime? fim, bool curto}) ler() {
    final a = LfCampoData.ler(inicio.text.trim());
    final b = LfCampoData.ler(fim.text.trim());
    return (ini: a, fim: b, curto: a != null && b != null && b.difference(a).inDays + 1 < 10);
  }

  Widget erro(String texto) =>
      Padding(padding: const EdgeInsets.only(top: 6), child: Text(texto, style: LfTexto.rotulo.copyWith(color: LfCores.erroTexto)));

  lfAbrirModal<void>(
    context,
    titulo: 'Nova férias coletivas',
    subtitulo: 'Artigo 139 da CLT',
    formulario: true,
    rotuloAcao: 'Salvar',
    validar: () {
      tentou = true;
      atualizar?.call(() {});
      final d = ler();
      return d.ini != null && d.fim != null && !d.curto && !d.fim!.isBefore(d.ini!) && deps.isNotEmpty;
    },
    aoConfirmar: () => lfAviso(context, 'Protótipo: nada foi salvo'),
    corpo: StatefulBuilder(builder: (context, set) {
      atualizar = set;
      final d = ler();
      return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              LfCampoData(rotulo: 'Data de início', obrigatorio: true, controlador: inicio, aoMudar: (_) => set(() {})),
              if (tentou && d.ini == null) erro('Data de início é obrigatória'),
            ]),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              LfCampoData(rotulo: 'Data final', obrigatorio: true, controlador: fim, aoMudar: (_) => set(() {})),
              if (tentou && d.fim == null) erro('Data final é obrigatória'),
            ]),
          ),
        ]),
        const SizedBox(height: 6),
        Text(
          'O período não pode ser inferior a 10 dias.',
          style: LfTexto.rotulo.copyWith(color: d.curto ? LfCores.erroTexto : LfCores.textoFraco),
        ),
        const SizedBox(height: 14),
        Text('Departamentos *', style: LfTexto.rotulo),
        const SizedBox(height: 6),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final dep in departamentos)
            LfFiltroChip(
              rotulo: dep.nome,
              ativo: deps.contains(dep.id),
              aoTocar: () => set(() => deps.contains(dep.id) ? deps.remove(dep.id) : deps.add(dep.id)),
            ),
        ]),
        if (tentou && deps.isEmpty) erro('Escolha ao menos um departamento'),
        const SizedBox(height: 10),
        Text(
          'Quem não tiver saldo recebe a inserção total ou a complementação do saldo com licença remunerada nos dias das férias coletivas.',
          style: LfTexto.rotulo,
        ),
        const SizedBox(height: 14),
        Text('Comunicação de Férias Coletivas (art. 139 da CLT)', style: LfTexto.rotulo),
        const SizedBox(height: 6),
        InkWell(
          key: const ValueKey('ferias-coletivas-arquivo'),
          onTap: () => set(() => arquivo = 'comunicado-ferias-coletivas.pdf'),
          borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: LfCores.bordaForte),
              borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
            ),
            child: Row(children: [
              Icon(arquivo.isEmpty ? Icons.upload_file_outlined : Icons.description_outlined, color: LfCores.primaria),
              const SizedBox(width: 10),
              Expanded(child: Text(arquivo.isEmpty ? 'Clique para selecionar o arquivo' : arquivo, style: LfTexto.corpo2)),
            ]),
          ),
        ),
        const SizedBox(height: 6),
        Text('A comunicação aos empregados deve ter sido feita com pelo menos 15 dias de antecedência.', style: LfTexto.rotulo),
      ]);
    }),
  );
}
