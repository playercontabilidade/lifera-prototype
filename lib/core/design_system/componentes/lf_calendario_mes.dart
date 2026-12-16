import 'package:flutter/material.dart';

import '../lf_tokens.dart';
import 'lf_botao.dart';

/// Marcas que um dia do [LfCalendarioMes] pode ter (cada uma com sua cor).
enum LfMarca {
  feriado('Feriado', LfCores.erro),
  lembrete('Lembrete', LfCores.primaria),
  ferias('Férias', LfCores.ok);

  const LfMarca(this.rotulo, this.cor);
  final String rotulo;
  final Color cor;
}

/// Calendário do mês com pontos coloridos sob os dias marcados. As setas mudam o mês.
/// [marcas] usa a data sem hora como chave; a legenda mostra só as marcas que existem nos dados.
class LfCalendarioMes extends StatefulWidget {
  const LfCalendarioMes({super.key, required this.marcas, this.inicial});

  final Map<DateTime, Set<LfMarca>> marcas;
  final DateTime? inicial;

  @override
  State<LfCalendarioMes> createState() => _LfCalendarioMesState();
}

class _LfCalendarioMesState extends State<LfCalendarioMes> {
  static const _meses = ['janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho', 'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro'];

  late DateTime _mes = DateTime((widget.inicial ?? DateTime.now()).year, (widget.inicial ?? DateTime.now()).month);

  static String _chave(DateTime d, LfMarca m) =>
      'lf-marca-${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}-${m.name}';

  Widget _celula(DateTime d, DateTime hoje) {
    final marcas = widget.marcas[DateTime(d.year, d.month, d.day)] ?? const <LfMarca>{};
    final ehHoje = DateUtils.isSameDay(d, hoje);
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.circle, color: ehHoje ? LfCores.primaria : null),
          child: Text(
            '${d.day}',
            style: LfTexto.corpo2.copyWith(color: ehHoje ? Colors.white : LfCores.texto, fontWeight: marcas.isEmpty ? FontWeight.w400 : FontWeight.w700),
          ),
        ),
        const SizedBox(height: 2),
        SizedBox(
          height: 6,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            for (final m in LfMarca.values)
              if (marcas.contains(m))
                Container(
                  key: Key(_chave(d, m)),
                  width: 5,
                  height: 5,
                  margin: const EdgeInsets.symmetric(horizontal: 1),
                  decoration: BoxDecoration(color: m.cor, shape: BoxShape.circle),
                ),
          ]),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hoje = DateTime.now();
    final vazios = DateTime(_mes.year, _mes.month).weekday % 7; // domingo = 0
    final total = DateUtils.getDaysInMonth(_mes.year, _mes.month);
    final celulas = <Widget>[
      for (var i = 0; i < vazios; i++) const SizedBox(),
      for (var d = 1; d <= total; d++) _celula(DateTime(_mes.year, _mes.month, d), hoje),
    ];
    while (celulas.length % 7 != 0) {
      celulas.add(const SizedBox());
    }
    final nome = _meses[_mes.month - 1];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        LfBotaoIcone(icone: Icons.chevron_left, dica: 'Mês anterior', aoTocar: () => setState(() => _mes = DateTime(_mes.year, _mes.month - 1))),
        Expanded(child: Center(child: Text('${nome[0].toUpperCase()}${nome.substring(1)} de ${_mes.year}', style: LfTexto.forte))),
        LfBotaoIcone(icone: Icons.chevron_right, dica: 'Próximo mês', aoTocar: () => setState(() => _mes = DateTime(_mes.year, _mes.month + 1))),
      ]),
      const SizedBox(height: 6),
      Row(children: [
        for (final d in const ['D', 'S', 'T', 'Q', 'Q', 'S', 'S']) Expanded(child: Center(child: Text(d, style: LfTexto.rotulo))),
      ]),
      const SizedBox(height: 4),
      for (var l = 0; l < celulas.length ~/ 7; l++)
        Row(children: [for (var c = 0; c < 7; c++) Expanded(child: SizedBox(height: 40, child: celulas[l * 7 + c]))]),
      const SizedBox(height: 10),
      Wrap(spacing: 14, runSpacing: 6, children: [
        for (final m in LfMarca.values)
          if (widget.marcas.values.any((s) => s.contains(m)))
            Row(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(color: m.cor, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Text(m.rotulo, style: LfTexto.rotulo),
            ]),
      ]),
    ]);
  }
}
