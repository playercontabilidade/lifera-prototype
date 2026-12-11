import 'package:flutter/material.dart';

import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../dados/modelos.dart';
import 'tarefas_pecas.dart';

/// Modal "Concluir tarefa" (V7): comentário opcional; fica registrado quem concluiu e quando.
void abrirConcluirTarefa(BuildContext context, Tarefa tarefa) {
  final s = context.sessao;
  final comentario = TextEditingController();
  lfAbrirModal<void>(
    context,
    titulo: 'Concluir tarefa',
    subtitulo: '${s.nomeIntegrante(tarefa.pessoaId ?? '')} · ${tarefa.fase}',
    rotuloAcao: 'Concluir',
    formulario: true,
    corpo: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(tarefa.titulo, style: LfTexto.forte),
      const SizedBox(height: 12),
      LfCampo(rotulo: 'Comentário (opcional)', linhas: 3, dica: 'Ex.: Entregue na recepção', controlador: comentario),
      const SizedBox(height: 8),
      Text('Fica registrado que foi você, com data e hora.', style: LfTexto.legenda),
    ]),
    aoConfirmar: () {
      final ok = s.concluirTarefa(tarefa.id, comentario: comentario.text);
      lfAviso(context, ok ? 'Tarefa concluída' : 'Só quem é responsável pela tarefa pode concluí-la', ok: ok);
    },
  );
}

class _EstadoNova {
  _EstadoNova(this.pessoaId, this.fase);

  String pessoaId;
  String fase;
  RespTarefa resp = RespTarefa.rh;
  String? escolhidaId;
  int prazo = 1;
  bool tentou = false;
  final titulo = TextEditingController();
  final observacao = TextEditingController();
  final chave = GlobalKey<FormState>();
}

/// Modal "Nova tarefa" (V7): vale só para a pessoa escolhida, não muda o modelo.
void abrirNovaTarefa(BuildContext context, {String? pessoaId}) {
  final s = context.sessao;
  final pessoas = s.pessoasEmIntegracao();
  if (pessoas.isEmpty) {
    lfAviso(context, 'Não há ninguém em integração', ok: false);
    return;
  }
  final fases = [for (final f in s.modeloChecklist.fases) f.nome];
  final estado = _EstadoNova(pessoaId != null && pessoas.contains(pessoaId) ? pessoaId : pessoas.first, fases.contains('1º dia') ? '1º dia' : fases.first);
  lfAbrirModal<void>(
    context,
    titulo: 'Nova tarefa',
    subtitulo: 'Só para esta pessoa. Não muda o modelo.',
    rotuloAcao: 'Criar tarefa',
    formulario: true,
    validar: () {
      estado.tentou = true;
      return estado.chave.currentState?.validate() ?? false;
    },
    corpo: _CorpoNova(estado: estado, fases: fases),
    aoConfirmar: () {
      final t = s.criarTarefa(
        pessoaId: estado.pessoaId,
        titulo: estado.titulo.text,
        fase: estado.fase,
        resp: estado.resp,
        prazoDias: estado.prazo,
        responsavelEscolhidoId: estado.escolhidaId,
        observacao: estado.observacao.text,
      );
      lfAviso(context, t == null ? 'Não foi possível criar a tarefa' : 'Tarefa criada e responsável avisado', ok: t != null);
    },
  );
}

class _CorpoNova extends StatefulWidget {
  const _CorpoNova({required this.estado, required this.fases});

  final _EstadoNova estado;
  final List<String> fases;

  @override
  State<_CorpoNova> createState() => _CorpoNovaState();
}

class _CorpoNovaState extends State<_CorpoNova> {
  _EstadoNova get e => widget.estado;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final todas = s.pessoas;
    e.escolhidaId ??= todas.first.id;
    return Form(
      key: e.chave,
      autovalidateMode: e.tentou ? AutovalidateMode.always : AutovalidateMode.disabled,
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        LfSelecao<String>(
          rotulo: 'Pessoa em integração',
          valor: e.pessoaId,
          opcoes: s.pessoasEmIntegracao(),
          rotuloDe: s.nomeIntegrante,
          aoMudar: (v) => setState(() => e.pessoaId = v),
        ),
        const SizedBox(height: 12),
        LfCampo(
          rotulo: 'Título',
          obrigatorio: true,
          dica: 'Ex.: Entregar crachá',
          controlador: e.titulo,
          validador: (v) => (v ?? '').trim().length < 3 ? 'Informe o título da tarefa' : null,
        ),
        const SizedBox(height: 12),
        Wrap(spacing: 12, runSpacing: 12, children: [
          LfSelecao<String>(rotulo: 'Fase', valor: e.fase, opcoes: widget.fases, rotuloDe: (x) => x, largura: 200, aoMudar: (v) => setState(() => e.fase = v)),
          LfSelecao<RespTarefa>(
            rotulo: 'Responsável',
            valor: e.resp,
            opcoes: RespTarefa.values,
            rotuloDe: (x) => x.rotulo,
            largura: 200,
            aoMudar: (v) => setState(() => e.resp = v),
          ),
        ]),
        if (e.resp == RespTarefa.escolhida) ...[
          const SizedBox(height: 12),
          LfSelecao<String>(
            rotulo: 'Quem faz',
            valor: e.escolhidaId!,
            opcoes: [for (final p in todas) p.id],
            rotuloDe: (id) => s.pessoa(id)?.nome ?? id,
            aoMudar: (v) => setState(() => e.escolhidaId = v),
          ),
        ],
        const SizedBox(height: 12),
        LfSelecao<int>(
          rotulo: 'Prazo (a partir da entrada)',
          valor: e.prazo,
          opcoes: prazosRelativos,
          rotuloDe: prazoRelativo,
          largura: 220,
          aoMudar: (v) => setState(() => e.prazo = v),
        ),
        const SizedBox(height: 12),
        LfCampo(rotulo: 'Observação (opcional)', linhas: 2, controlador: e.observacao),
      ]),
    );
  }
}
