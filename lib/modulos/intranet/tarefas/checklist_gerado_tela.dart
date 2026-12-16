import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../core/util/formatos.dart';
import '../../../dados/modelos.dart';
import 'tarefas_pecas.dart';

/// Checklist criado ao cadastrar a pessoa (V7): tarefas por fase com data calculada,
/// quem faz o quê e os avisos por responsável (contagens calculadas das tarefas).
class ChecklistGeradoTela extends StatelessWidget {
  const ChecklistGeradoTela({super.key, required this.pessoaId});

  final String pessoaId;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    if (!s.pessoasEmIntegracao().contains(pessoaId)) {
      return LfPagina(filhos: [
        LfVazio(
          titulo: 'Integração não encontrada',
          icone: Icons.search_off,
          acao: LfBotao.contorno(rotulo: 'Voltar às tarefas', aoTocar: () => context.go('/tarefas')),
        ),
      ]);
    }
    final nome = s.nomeIntegrante(pessoaId);
    final entrada = s.entradaDe(pessoaId);
    final tarefas = s.tarefasIntegracao(pessoaId);
    final fases = <String>{for (final t in tarefas) t.fase}.toList();
    final rhOuAdmin = s.perfil == Perfil.rh || s.perfil == Perfil.admin;
    final porResp = {for (final r in RespTarefa.values) r: tarefas.where((t) => s.respDe(t) == r).length};
    final gestorId = tarefas.where((t) => s.respDe(t) == RespTarefa.gestor && t.responsavelId != null).map((t) => t.responsavelId!).firstOrNull;
    final gestorNome = gestorId == null ? null : s.pessoa(gestorId)?.nome;
    final primeiroNome = nome.split(' ').first;

    final principal = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final (i, fase) in fases.indexed) ...[
        if (i > 0) const SizedBox(height: 16),
        LfCartao(
          titulo: fase,
          descricao: Fmt.plural(tarefas.where((t) => t.fase == fase).length, 'tarefa', 'tarefas'),
          icone: Icons.flag_outlined,
          filho: Column(children: [
            for (final (j, t) in tarefas.where((t) => t.fase == fase).indexed) ...[
              if (j > 0) const LfRegra(),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(children: [
                  Icon(t.feita ? Icons.check_circle : Icons.radio_button_unchecked, size: 18, color: t.feita ? LfCores.ok : LfCores.textoFraco),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(t.titulo, style: LfTexto.corpo2),
                      Text(
                        '${s.respDe(t) == RespTarefa.escolhida && t.responsavelId != null ? (s.pessoa(t.responsavelId!)?.nome ?? 'Outra pessoa') : s.respDe(t).rotulo}'
                        ' · ${t.prazoDia == null ? t.prazo : Fmt.data(t.prazoDia!)}',
                        style: LfTexto.legenda,
                      ),
                    ]),
                  ),
                  if (t.atrasada) const LfSelo(icone: Icons.schedule, texto: 'Atrasada', cor: LfCores.erroTexto, fundo: LfCores.superficie2),
                  if (!t.obrigatoria) const LfSelo(texto: 'Opcional'),
                ]),
              ),
            ],
          ]),
        ),
      ],
    ]);

    final avisos = <String>[
      if (porResp[RespTarefa.rh]! > 0) 'RH: ${Fmt.plural(porResp[RespTarefa.rh]!, 'tarefa', 'tarefas')} para você',
      if (porResp[RespTarefa.ti]! > 0) 'TI: ${Fmt.plural(porResp[RespTarefa.ti]!, 'tarefa', 'tarefas')} para você',
      if (porResp[RespTarefa.gestor]! > 0)
        '${gestorNome ?? 'Gestor'} (gestor): ${Fmt.plural(porResp[RespTarefa.gestor]!, 'tarefa', 'tarefas')} para você',
      if (porResp[RespTarefa.propria]! > 0) '$primeiroNome: recebe ${Fmt.plural(porResp[RespTarefa.propria]!, 'tarefa própria', 'tarefas próprias')} no 1º dia',
      if (porResp[RespTarefa.escolhida]! > 0) 'Outras pessoas: ${Fmt.plural(porResp[RespTarefa.escolhida]!, 'tarefa', 'tarefas')}',
    ];

    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LfCartao(
        titulo: 'Quem faz o quê',
        descricao: 'Cada um recebe só as suas tarefas',
        icone: Icons.groups_outlined,
        filho: Column(children: [
          for (final (i, e) in porResp.entries.where((e) => e.value > 0).indexed) ...[
            if (i > 0) const LfRegra(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(children: [
                Expanded(child: Text(e.key.rotulo, style: LfTexto.corpo2)),
                Text(Fmt.plural(e.value, 'tarefa', 'tarefas'), style: LfTexto.forte),
              ]),
            ),
          ],
        ]),
      ),
      const SizedBox(height: 16),
      LfCartao(
        titulo: 'Avisos enviados agora',
        icone: Icons.notifications_active_outlined,
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final a in avisos)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                const Icon(Icons.check_circle_outline, size: 16, color: LfCores.okTexto),
                const SizedBox(width: 8),
                Expanded(child: Text(a, style: LfTexto.rotulo)),
              ]),
            ),
        ]),
      ),
      const SizedBox(height: 16),
      TarefasNota(
        texto: 'Os prazos contam a partir de ${Fmt.data(entrada)}. Se a data de entrada mudar, o Lifera recalcula as tarefas que ainda não foram feitas.',
        aviso: false,
      ),
    ]);

    return LfPagina(filhos: [
      TarefasTrilha(folha: 'Checklist de $nome', voltar: () => context.go('/tarefas')),
      const SizedBox(height: 10),
      LfHeroi(
        cor: LfCores.secundariaTexto,
        icone: Icons.checklist_rtl_outlined,
        etiqueta: 'Cadastro concluído',
        titulo: 'Checklist de integração criado para $nome',
        texto: '${Fmt.plural(tarefas.length, 'tarefa', 'tarefas')} · entrada em ${Fmt.data(entrada)} · geradas do modelo da empresa',
        inicio: Container(
          padding: const EdgeInsets.all(3),
          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          child: LfAvatar(id: pessoaId, nome: nome, tamanho: 56),
        ),
        acao: LfBotao.claro(rotulo: 'Ver minhas tarefas', icone: Icons.task_alt, aoTocar: () => context.go('/tarefas/minhas')),
        rodape: rhOuAdmin
            ? Wrap(spacing: 8, children: [LfBotao.claro(rotulo: 'Editar modelo', icone: Icons.edit_outlined, pequeno: true, aoTocar: () => context.go('/tarefas/modelo'))])
            : null,
      ),
      const SizedBox(height: LfMedidas.e16),
      LfLayoutLateral(principal: principal, lateral: lateral, larguraLateral: 380),
    ]);
  }
}
