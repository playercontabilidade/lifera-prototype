import 'package:flutter/material.dart';

import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';
import '../../core/util/formatos.dart';
import '../../dados/exemplos.dart';
import '../../dados/ponto/enums_ponto.dart';
import '../../dados/ponto/escalas_ponto.dart';

/// Jornadas que o substituto assume (spec F5, D7): vêm da escala do original no dia da data.
/// Escala de ciclo único (12x36, 24x48) usa a jornada-modelo; as outras, o dia da semana.
List<Jornada> jornadasDoOriginal(SessaoDemo s, String originalId, DateTime? data) {
  final escalaId = s.pessoa(originalId)?.escalaId;
  final escala = s.escalas.where((e) => e.id == escalaId).firstOrNull;
  if (escala == null || data == null) return const [];
  return escala.tipo.cicloUnico ? escala.jornadasDoDia(0) : escala.jornadasDoDia(data.weekday);
}

String textoJornadas(List<Jornada> js) => js.isEmpty
    ? 'Nenhuma jornada encontrada para a escala do colaborador.'
    : js.map((j) => '${Fmt.horaDoDia(j.entrada)} às ${Fmt.horaDoDia(j.saida)}').join(' e ');

/// Modal "Nova substituição" (Ponto F5, spec §6.5, D7 a D9). Nada grava.
/// Parâmetros opcionais (Espelho E2): valores iniciais de tipo, data e original.
void abrirSubstituicaoModal(BuildContext context, {TipoSubstituicao? tipo, DateTime? data, String? originalId}) {
  final s = context.sessao;
  final ativos = [for (final p in s.pessoas) if (p.ativo) p];
  var tipoSel = tipo ?? TipoSubstituicao.programada;
  final dataCtrl = TextEditingController(text: LfCampoData.formatar(data ?? Exemplos.hoje));
  var original = originalId ?? ativos.first.id;
  if (!ativos.any((p) => p.id == original)) original = ativos.first.id;
  var substituto = ativos.firstWhere((p) => p.id != original, orElse: () => ativos.first).id;
  final motivo = TextEditingController();
  final obs = TextEditingController();
  var passo = 1;
  var tentou = false;
  StateSetter? atualizar;
  String nome(String id) => s.pessoa(id)?.nome ?? '—';

  Widget erro(String texto) =>
      Padding(padding: const EdgeInsets.only(top: 6), child: Text(texto, style: LfTexto.rotulo.copyWith(color: LfCores.erroTexto)));

  bool valido() => original != substituto && LfCampoData.ler(dataCtrl.text.trim()) != null;

  lfAbrirModal<void>(
    context,
    titulo: 'Nova substituição',
    subtitulo: 'Tipo e data, colaboradores, jornada',
    formulario: true,
    rotuloAcao: 'Salvar',
    validar: () {
      tentou = true;
      if (!valido()) {
        atualizar?.call(() {});
        return false;
      }
      // D8: troca de turno passa pela confirmação antes de salvar.
      if (tipoSel == TipoSubstituicao.trocaDeTurno && passo == 1) {
        atualizar?.call(() => passo = 2);
        return false;
      }
      return true;
    },
    aoConfirmar: () => lfAviso(context, 'Protótipo: nada foi salvo'),
    corpo: StatefulBuilder(builder: (context, set) {
      atualizar = set;
      if (passo == 2) {
        return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Confirme a troca: cada um assume a jornada do outro na data.', style: LfTexto.rotulo),
          const SizedBox(height: 12),
          LfLinhaDado(icone: Icons.person_outline, rotulo: '${nome(original)} assume', valor: 'a jornada de ${nome(substituto)}'),
          LfLinhaDado(icone: Icons.person_outline, rotulo: '${nome(substituto)} assume', valor: 'a jornada de ${nome(original)}'),
          LfLinhaDado(icone: Icons.event_outlined, rotulo: 'Data', valor: dataCtrl.text),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: LfBotao.fantasma(rotulo: 'Voltar', icone: Icons.arrow_back, pequeno: true, aoTocar: () => set(() => passo = 1)),
          ),
        ]);
      }
      final jornadas = jornadasDoOriginal(s, original, LfCampoData.ler(dataCtrl.text.trim()));
      return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: LfSelecao<TipoSubstituicao>(
              largura: double.infinity,
              rotulo: 'Tipo',
              valor: tipoSel,
              opcoes: TipoSubstituicao.values,
              rotuloDe: (t) => t.rotulo,
              aoMudar: (v) => set(() => tipoSel = v),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 170,
            child: LfCampoData(rotulo: 'Data', obrigatorio: true, controlador: dataCtrl, aoMudar: (_) => set(() {})),
          ),
        ]),
        const SizedBox(height: 14),
        LfSelecao<String>(
          largura: double.infinity,
          rotulo: 'Colaborador original',
          valor: original,
          opcoes: [for (final p in ativos) p.id],
          rotuloDe: nome,
          aoMudar: (v) => set(() => original = v),
        ),
        const SizedBox(height: 14),
        LfSelecao<String>(
          largura: double.infinity,
          rotulo: 'Colaborador substituto',
          valor: substituto,
          opcoes: [for (final p in ativos) p.id],
          rotuloDe: nome,
          aoMudar: (v) => set(() => substituto = v),
        ),
        if (tentou && original == substituto) erro('Escolha duas pessoas diferentes'),
        const SizedBox(height: 14),
        Text('Jornada que o substituto assume', style: LfTexto.rotulo),
        const SizedBox(height: 4),
        Text(textoJornadas(jornadas), key: const ValueKey('substituicao-jornada'), style: LfTexto.corpo2),
        const SizedBox(height: 14),
        LfCampo(rotulo: 'Motivo', dica: 'Até 500 caracteres', controlador: motivo),
        const SizedBox(height: 14),
        LfCampo(rotulo: 'Observação', dica: 'Até 500 caracteres', linhas: 3, controlador: obs),
        if (tipoSel == TipoSubstituicao.trocaDeTurno) ...[
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: LfBotao(
              rotulo: 'Próximo',
              icone: Icons.arrow_forward,
              iconeDireita: true,
              pequeno: true,
              aoTocar: () => set(() {
                tentou = true;
                if (valido()) passo = 2;
              }),
            ),
          ),
        ],
      ]);
    }),
  );
}
