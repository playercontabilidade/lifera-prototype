import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../core/util/formatos.dart';
import '../../../dados/exemplos.dart';
import '../../../dados/modelos.dart';
import 'tarefa_modais.dart';
import 'tarefas_pecas.dart';

/// Minhas tarefas (V7): Atrasadas, Hoje, Próximas e Concluídas.
/// Colaborador vê só as próprias; gestor, as próprias e as da equipe; RH e Admin, todas.
class MinhasTarefasTela extends StatelessWidget {
  const MinhasTarefasTela({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final gestaoModelo = s.perfil == Perfil.rh || s.perfil == Perfil.admin;
    final podeCriar = s.perfil != Perfil.colaborador;
    final hoje = soDia(Exemplos.hoje);
    final todas = s.minhasTarefas();
    final abertas = todas.where((t) => !t.feita).toList()
      ..sort((a, b) => (a.prazoDia ?? hoje).compareTo(b.prazoDia ?? hoje));
    final atrasadas = abertas.where((t) => t.atrasada).toList();
    final deHoje = abertas.where((t) => !t.atrasada && t.prazoDia != null && diasAte(t.prazoDia!, hoje) == 0).toList();
    final depois = abertas.where((t) => !t.atrasada && !deHoje.contains(t)).toList();
    final feitas = todas.where((t) => t.feita && t.concluidaPor == s.eu.id).toList()
      ..sort((a, b) => (b.concluidaEm ?? hoje).compareTo(a.concluidaEm ?? hoje));
    final minhasTodas = todas.where((t) => t.responsavelId == s.eu.id || (t.doIntegrante && t.pessoaId == s.eu.id)).toList();
    final minhasFeitas = minhasTodas.where((t) => t.feita).length;

    // O primeiro grupo não leva espaço em cima: o cartão da lateral começa na altura do primeiro cartão daqui.
    var primeiro = true;
    Widget grupo(String titulo, List<Tarefa> l, {Color? cor}) {
      if (l.isEmpty) return const SizedBox.shrink();
      final topo = primeiro ? 0.0 : 14.0;
      primeiro = false;
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        LfTituloGrupo(titulo, n: l.length, topo: topo),
        Container(
          decoration: lfCaixa.copyWith(border: Border.all(color: cor ?? LfCores.borda)),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Column(children: [
            for (final (i, t) in l.indexed) ...[if (i > 0) const LfRegra(), _Linha(tarefa: t, hoje: hoje)],
          ]),
        ),
      ]);
    }

    final temTitulo = abertas.isNotEmpty || feitas.isNotEmpty;
    final principal = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (abertas.isEmpty && feitas.isEmpty)
        LfVazio(
          titulo: 'Tudo em dia',
          texto: podeCriar ? 'Quando chegar gente nova, as suas tarefas aparecem aqui.' : 'Nenhuma tarefa esperando por você.',
          icone: Icons.task_alt,
        )
      else if (abertas.isEmpty)
        const Padding(padding: EdgeInsets.only(bottom: 14), child: LfVazio(titulo: 'Tudo em dia', texto: 'Nenhuma tarefa esperando por você.', icone: Icons.task_alt)),
      grupo('Atrasadas', atrasadas, cor: LfCores.erro),
      grupo('Hoje', deHoje),
      grupo('Próximas', depois),
      grupo(gestaoModelo ? 'Concluídas por você' : 'Concluídas', feitas),
    ]);

    // Quem espera por você: pessoas em integração com tarefas abertas para quem está logado.
    final espera = <(String, int)>[
      for (final id in s.pessoasEmIntegracao())
        if (abertas.where((t) => t.pessoaId == id).isNotEmpty) (id, abertas.where((t) => t.pessoaId == id).length),
    ];

    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (temTitulo) const LfTituloGrupo.espaco(),
      if (podeCriar && espera.isNotEmpty) ...[
        LfCartao(
          titulo: 'Quem espera por você',
          icone: Icons.group_add_outlined,
          semPadding: true,
          filho: Column(children: [
            for (final (i, e) in espera.indexed) ...[
              if (i > 0) const LfRegra(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(children: [
                  LfAvatar(id: e.$1, nome: s.nomeIntegrante(e.$1), tamanho: 32),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s.nomeIntegrante(e.$1), style: LfTexto.forte),
                      Text(_entrada(s.entradaDe(e.$1), hoje), style: LfTexto.legenda),
                    ]),
                  ),
                  LfSelo(texto: Fmt.plural(e.$2, 'tarefa', 'tarefas')),
                ]),
              ),
            ],
          ]),
        ),
        const SizedBox(height: 16),
      ],
      const TarefasNota(texto: 'Tarefa atrasada avisa você e o RH todo dia às 08:00 até ser concluída.', icone: Icons.notifications_active_outlined),
      if (gestaoModelo) ...[
        const SizedBox(height: 16),
        LfCartao(
          titulo: 'Modelo de checklist',
          descricao: 'Só para a gestão',
          icone: Icons.checklist_rtl_outlined,
          destaque: LfCores.aviso,
          filho: LfBotao.contorno(rotulo: 'Editar modelo', icone: Icons.edit_outlined, expandir: true, aoTocar: () => context.go('/tarefas/modelo')),
        ),
      ],
    ]);

    return LfPagina(filhos: [
      if (podeCriar) TarefasTrilha(folha: 'Minhas tarefas', voltar: () => context.go('/tarefas')),
      if (podeCriar) const SizedBox(height: 10),
      LfCabecalhoTela(
        titulo: 'Minhas tarefas',
        descricao: podeCriar ? 'O que a integração de cada pessoa espera de você' : 'O que falta para você ficar em dia no primeiro mês',
        acoes: [if (podeCriar) LfBotao(rotulo: 'Nova tarefa', icone: Icons.add, aoTocar: () => abrirNovaTarefa(context))],
      ),
      const SizedBox(height: LfMedidas.e14),
      LfHeroi(
        cor: atrasadas.isNotEmpty ? LfCores.erroTexto : LfCores.primaria,
        icone: Icons.task_alt,
        etiqueta: atrasadas.isNotEmpty ? Fmt.plural(atrasadas.length, 'atrasada', 'atrasadas') : 'Em dia',
        titulo: podeCriar
            ? (abertas.length == 1 ? '1 tarefa espera por você' : '${abertas.length} tarefas esperam por você')
            : (minhasTodas.isEmpty
                ? 'Nenhuma tarefa sua agora'
                : '$minhasFeitas de ${minhasTodas.length} ${minhasTodas.length == 1 ? 'tarefa sua feita' : 'tarefas suas feitas'}'),
        texto: !podeCriar && minhasTodas.isEmpty
            ? 'Quando o RH ou o seu gestor pedir algo, aparece aqui.'
            : '${deHoje.length} para hoje · ${depois.length} nos próximos dias · ${Fmt.plural(feitas.length, 'já concluída', 'já concluídas')}',
      ),
      const SizedBox(height: LfMedidas.e16),
      LfLayoutLateral(principal: principal, lateral: lateral, larguraLateral: 380),
    ]);
  }

  static String _entrada(DateTime entrada, DateTime hoje) {
    final d = diasAte(entrada, hoje);
    if (d > 0) return 'entra em ${Fmt.plural(d, 'dia', 'dias')}';
    if (d == 0) return 'entra hoje';
    return 'entrou há ${Fmt.plural(-d, 'dia', 'dias')}';
  }
}

class _Linha extends StatelessWidget {
  const _Linha({required this.tarefa, required this.hoje});

  final Tarefa tarefa;
  final DateTime hoje;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final t = tarefa;
    final feito = t.feita;
    final emDias = t.prazoDia == null ? 0 : diasAte(t.prazoDia!, hoje);
    final pode = s.podeAgirNaTarefa(t);
    final quemFez = t.concluidaPor == null ? null : s.pessoa(t.concluidaPor!)?.nome;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(children: [
        Semantics(
          button: true,
          label: 'Concluir ${t.titulo}',
          child: InkWell(
            onTap: feito || !pode ? null : () => abrirConcluirTarefa(context, t),
            customBorder: const CircleBorder(),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Icon(feito ? Icons.check_circle : Icons.radio_button_unchecked, color: feito ? LfCores.ok : LfCores.primaria, size: 24),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              t.titulo,
              style: LfTexto.forte.copyWith(decoration: feito ? TextDecoration.lineThrough : null, color: feito ? LfCores.textoFraco : null),
            ),
            const SizedBox(height: 2),
            Text(
              feito
                  ? 'Concluída ${t.concluidaEm == null ? '' : Fmt.data(t.concluidaEm!)}${quemFez == null ? '' : ' por $quemFez'}${t.comentario == null ? '' : ' · "${t.comentario}"'}'
                  : '${s.nomeIntegrante(t.pessoaId ?? '')} · ${t.fase}',
              style: LfTexto.rotulo,
            ),
          ]),
        ),
        if (!feito) ...[
          if (!t.obrigatoria) ...[const LfSelo(texto: 'Opcional'), const SizedBox(width: 8)],
          Text(
            quandoPrazo(emDias),
            style: LfTexto.rotulo.copyWith(
              fontWeight: FontWeight.w600,
              color: emDias < 0 ? LfCores.erroTexto : (emDias == 0 ? LfCores.avisoTexto : LfCores.texto2),
            ),
          ),
        ],
      ]),
    );
  }
}
