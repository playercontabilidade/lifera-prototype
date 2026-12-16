import 'package:flutter/material.dart';

import '../../../core/design_system/lf.dart';

String agendaHh(double h) {
  final m = ((h - h.floor()) * 60).round();
  return '${h.floor().toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
}

final agendaHoras = [for (var h = 7.0; h <= 20.0; h += 0.5) h];

class AgendaTrilha extends StatelessWidget {
  const AgendaTrilha({super.key, required this.folha, required this.voltar});
  final String folha;
  final VoidCallback voltar;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: voltar,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.arrow_back, size: 16, color: LfCores.primaria),
          const SizedBox(width: 6),
          Text('Agenda e salas', style: LfTexto.forte.copyWith(color: LfCores.primaria)),
          const Icon(Icons.chevron_right, size: 16, color: LfCores.textoFraco),
          Text(folha, style: LfTexto.rotulo),
        ]),
      );
}

class AgendaAviso extends StatelessWidget {
  const AgendaAviso({
    super.key,
    required this.tom,
    required this.fundo,
    required this.icone,
    required this.titulo,
    required this.texto,
    this.acao,
  });
  final Color tom;
  final Color fundo;
  final IconData icone;
  final String titulo;
  final String texto;
  final Widget? acao;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: fundo, borderRadius: BorderRadius.circular(LfMedidas.cantoKpi)),
        child: Row(children: [
          Icon(icone, color: tom),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(titulo, style: LfTexto.forte.copyWith(color: tom)),
              Text(texto, style: LfTexto.rotulo),
            ]),
          ),
          if (acao != null) ...[const SizedBox(width: 10), acao!],
        ]),
      );
}

class AgendaLiga extends StatelessWidget {
  const AgendaLiga({
    super.key,
    required this.icone,
    required this.titulo,
    required this.texto,
    required this.valor,
    required this.aoMudar,
  });
  final IconData icone;
  final String titulo;
  final String texto;
  final bool valor;
  final ValueChanged<bool> aoMudar;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: LfCores.primaria50, borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa)),
            child: Icon(icone, size: 18, color: LfCores.primaria),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(titulo, style: LfTexto.forte),
              Text(texto, style: LfTexto.rotulo),
            ]),
          ),
          Switch(value: valor, onChanged: aoMudar),
        ]),
      );
}
