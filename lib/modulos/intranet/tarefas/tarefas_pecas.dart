import 'package:flutter/material.dart';

import '../../../core/design_system/lf.dart';
import '../../../core/util/formatos.dart';

/// Rótulo do prazo relativo à entrada: negativo = antes.
String prazoRelativo(int dias) =>
    dias == 0 ? 'No 1º dia' : dias < 0 ? '${-dias} ${-dias == 1 ? 'dia' : 'dias'} antes' : '$dias ${dias == 1 ? 'dia' : 'dias'} depois';

/// Opções de prazo oferecidas nos formulários.
const prazosRelativos = [-3, -2, -1, 0, 1, 2, 3, 4, 5, 7, 14, 30];

/// "atrasada há 3 dias", "hoje", "amanhã", "em 4 dias". [emDias] negativo = já passou.
String quandoPrazo(int emDias) => emDias < 0
    ? 'atrasada há ${Fmt.plural(-emDias, 'dia', 'dias')}'
    : emDias == 0
        ? 'hoje'
        : emDias == 1
            ? 'amanhã'
            : 'em $emDias dias';

DateTime soDia(DateTime d) => DateTime(d.year, d.month, d.day);

int diasAte(DateTime prazo, DateTime hoje) => DateTime.utc(prazo.year, prazo.month, prazo.day).difference(DateTime.utc(hoje.year, hoje.month, hoje.day)).inDays;

/// Trilha de volta: "Tarefas > folha".
class TarefasTrilha extends StatelessWidget {
  const TarefasTrilha({super.key, required this.folha, required this.voltar});

  final String folha;
  final VoidCallback voltar;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: voltar,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.arrow_back, size: 16, color: LfCores.primaria),
          const SizedBox(width: 6),
          Text('Tarefas', style: LfTexto.forte.copyWith(color: LfCores.primaria)),
          const Icon(Icons.chevron_right, size: 16, color: LfCores.textoFraco),
          Text(folha, style: LfTexto.rotulo),
        ]),
      );
}

/// Nota de rodapé em caixa amarela (aviso) ou azul (informação).
class TarefasNota extends StatelessWidget {
  const TarefasNota({super.key, required this.texto, this.icone = Icons.info_outline, this.aviso = true});

  final String texto;
  final IconData icone;
  final bool aviso;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: aviso ? LfCores.nota : LfCores.primaria50,
          borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
          border: aviso ? Border.all(color: LfCores.notaBorda) : null,
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icone, size: 18, color: aviso ? LfCores.avisoTexto : LfCores.primaria),
          const SizedBox(width: 10),
          Expanded(child: Text(texto, style: LfTexto.rotulo)),
        ]),
      );
}
