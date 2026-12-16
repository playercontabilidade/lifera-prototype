import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../core/util/formatos.dart';
import '../../../dados/modelos.dart';
import 'minhas_tarefas_tela.dart';
import 'tarefa_modais.dart';

class TarefasTela extends StatefulWidget {
  const TarefasTela({super.key});

  @override
  State<TarefasTela> createState() => _TarefasTelaState();
}

class _TarefasTelaState extends State<TarefasTela> {
  bool _quadro = false;
  int _novoIdx = 1;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final gestao = s.perfil != Perfil.colaborador;
    // Colaborador só vê as próprias tarefas (V7), nunca o checklist de outra pessoa.
    if (!gestao) return const MinhasTarefasTela();
    final integracao = s.pessoasEmIntegracao();
    if (_novoIdx >= integracao.length) _novoIdx = integracao.length - 1;
    final pessoaId = integracao[_novoIdx];
    final nome = s.nomeIntegrante(pessoaId);
    final tarefas = s.tarefasIntegracao(pessoaId);
    final visiveis = tarefas;
    final feitas = tarefas.where((t) => t.feita).length;
    final atrasadas = tarefas.where((t) => t.atrasada).length;
    final concluida = s.integracaoConcluida(pessoaId);
    final entrada = s.entradaDe(pessoaId);
    final rhOuAdmin = s.perfil == Perfil.rh || s.perfil == Perfil.admin;

    final conteudo = _quadro && gestao
        ? _QuadroTarefas(tarefas: visiveis, onChange: () => setState(() {}))
        : _ListaTarefas(tarefas: visiveis, gestao: gestao, pessoaId: pessoaId, onChange: () => setState(() {}));

    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (!_quadro) const LfTituloGrupo.espaco(),
      LfCartao(
        titulo: 'Pessoas em integração',
        descricao: 'Toque para ver o checklist',
        icone: Icons.group_add_outlined,
        semPadding: true,
        filho: Column(children: [
          for (final (i, id) in integracao.indexed) ...[
            if (i > 0) const LfRegra(),
            Builder(builder: (context) {
              final p = s.progressoDe(id);
              return InkWell(
                onTap: () => setState(() => _novoIdx = i),
                child: Container(
                  color: i == _novoIdx ? LfCores.primaria50 : null,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(children: [
                    LfAvatar(id: id, nome: s.nomeIntegrante(id), tamanho: 34),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(s.nomeIntegrante(id), style: LfTexto.forte),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: LinearProgressIndicator(
                            value: p.total == 0 ? 0 : p.feitas / p.total,
                            minHeight: 6,
                            backgroundColor: LfCores.regra,
                            valueColor: AlwaysStoppedAnimation(p.feitas == p.total ? LfCores.secundaria : LfCores.primaria2),
                          ),
                        ),
                      ]),
                    ),
                    const SizedBox(width: 10),
                    Text('${p.feitas}/${p.total}', style: LfTexto.rotulo.copyWith(fontWeight: FontWeight.w600)),
                  ]),
                ),
              );
            }),
          ],
        ]),
      ),
      const SizedBox(height: 16),
      LfCartao(
        titulo: 'Modelo de checklist',
        descricao: 'Usado para toda pessoa nova',
        icone: Icons.checklist_rtl_outlined,
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final f in s.modeloChecklist.fases)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                Expanded(child: Text(f.nome, style: LfTexto.corpo)),
                Text(Fmt.plural(f.tarefas.length, 'tarefa', 'tarefas'), style: LfTexto.rotulo),
              ]),
            ),
          if (rhOuAdmin) ...[
            const SizedBox(height: 10),
            LfBotao.contorno(rotulo: 'Editar modelo', icone: Icons.edit_outlined, pequeno: true, aoTocar: () => context.go('/tarefas/modelo')),
          ],
        ]),
      ),
    ]);

    return LfPagina(filhos: [
      LfCabecalhoTela(
        titulo: 'Tarefas',
        descricao: 'Checklist de integração de quem está chegando',
        acoes: [
          LfBotao.contorno(rotulo: 'Minhas tarefas', icone: Icons.task_alt, aoTocar: () => context.go('/tarefas/minhas')),
          LfBotao(rotulo: 'Nova tarefa', icone: Icons.add, aoTocar: () => abrirNovaTarefa(context, pessoaId: pessoaId)),
        ],
      ),
      const SizedBox(height: LfMedidas.e14),
      LfHeroi(
        cor: concluida ? LfCores.secundariaTexto : (atrasadas > 0 ? LfCores.primaria : LfCores.secundariaTexto),
        icone: concluida ? Icons.verified_outlined : Icons.checklist_rtl_outlined,
        etiqueta: concluida ? 'Integração concluída' : 'Integração · entrada em ${Fmt.data(entrada)}',
        titulo: nome,
        texto: '${s.cargoIntegrante(pessoaId)} · $feitas de ${tarefas.length} tarefas feitas',
        acao: LfBotao.claro(rotulo: 'Resumo e prazos', icone: Icons.event_note_outlined, aoTocar: () => context.go('/tarefas/gerado/$pessoaId')),
        inicio: Container(
          padding: const EdgeInsets.all(3),
          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          child: LfAvatar(id: pessoaId, nome: nome, tamanho: 56),
        ),
        rodape: Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
          SizedBox(
            width: 220,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: tarefas.isEmpty ? 0 : feitas / tarefas.length,
                minHeight: 8,
                backgroundColor: LfCores.sobreCapaFaixa,
                valueColor: const AlwaysStoppedAnimation(Colors.white),
              ),
            ),
          ),
          if (atrasadas > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: LfCores.erro, borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta)),
              child: Text(Fmt.plural(atrasadas, 'atrasada', 'atrasadas'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
            ),
        ]),
      ),
      const SizedBox(height: LfMedidas.e16),
      if (gestao) ...[
        LfAbas<bool>(
          abas: [
            LfAba(false, 'Lista', contagem: visiveis.length),
            const LfAba(true, 'Quadro'),
          ],
          selecionada: _quadro,
          aoTrocar: (v) => setState(() => _quadro = v),
        ),
        const SizedBox(height: LfMedidas.e16),
      ],
      LfLayoutLateral(principal: conteudo, lateral: lateral, larguraLateral: 360),
    ]);
  }
}

class _ListaTarefas extends StatelessWidget {
  const _ListaTarefas({required this.tarefas, required this.gestao, required this.pessoaId, required this.onChange});
  final List<Tarefa> tarefas;
  final bool gestao;
  final String pessoaId;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final fases = <String>{for (final t in tarefas) t.fase}.toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final (i, f) in fases.indexed) ...[
        LfTituloGrupo(f, n: tarefas.where((t) => t.fase == f).length, topo: i == 0 ? 0 : 14),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(color: LfCores.superficie, borderRadius: BorderRadius.circular(LfMedidas.cantoKpi), border: Border.all(color: LfCores.borda)),
          child: Column(children: [
            for (final (j, t) in tarefas.where((t) => t.fase == f).indexed) ...[
              if (j > 0) const Padding(padding: EdgeInsets.only(left: 52), child: LfRegra()),
              _LinhaTarefa(tarefa: t, gestao: gestao, pessoaId: pessoaId, onChange: onChange),
            ],
          ]),
        ),
      ],
    ]);
  }
}

class _LinhaTarefa extends StatelessWidget {
  const _LinhaTarefa({required this.tarefa, required this.gestao, required this.pessoaId, required this.onChange});
  final Tarefa tarefa;
  final bool gestao;
  final String pessoaId;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final status = s.statusTarefa(tarefa.id, padrao: tarefa.status);
    final feito = status == StatusTarefa.feito;
    final podeMarcar = gestao || (tarefa.doIntegrante && pessoaId == s.eu.id);
    final resp = tarefa.doIntegrante
        ? (gestao ? 'A pessoa nova' : 'Você')
        : (s.pessoa(tarefa.responsavelId!)?.nome ?? 'RH');
    final respPessoa = tarefa.responsavelId == null ? null : s.pessoa(tarefa.responsavelId!);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
      child: Row(children: [
        Semantics(
          checked: feito,
          label: tarefa.titulo,
          child: InkWell(
            onTap: podeMarcar
                ? () {
                    s.mudarTarefa(tarefa.id, feito ? StatusTarefa.aFazer : StatusTarefa.feito);
                    onChange();
                  }
                : null,
            customBorder: const CircleBorder(),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: feito ? LfCores.secundaria : LfCores.superficie,
                border: Border.all(color: feito ? LfCores.secundaria : (tarefa.atrasada ? LfCores.erro : LfCores.bordaForte), width: 1.5),
              ),
              child: feito ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              tarefa.titulo,
              style: LfTexto.forte.copyWith(
                fontWeight: FontWeight.w500,
                color: feito ? LfCores.texto2 : LfCores.texto,
                decoration: feito ? TextDecoration.lineThrough : null,
                decorationColor: LfCores.texto2,
              ),
            ),
            const SizedBox(height: 3),
            Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Row(mainAxisSize: MainAxisSize.min, children: [
                if (respPessoa != null) LfAvatar(id: respPessoa.id, nome: respPessoa.nome, tamanho: 18) else const Icon(Icons.person_outline, size: 16, color: LfCores.texto2),
                const SizedBox(width: 5),
                Text(resp, style: LfTexto.rotulo),
              ]),
              Text(
                '· prazo ${tarefa.prazo}',
                style: LfTexto.rotulo.copyWith(color: tarefa.atrasada ? LfCores.erroTexto : LfCores.texto2, fontWeight: tarefa.atrasada ? FontWeight.w600 : FontWeight.w400),
              ),
              if (feito && tarefa.concluidaPor != null && tarefa.concluidaEm != null)
                Text(
                  '· concluída por ${s.pessoa(tarefa.concluidaPor!)?.nome ?? 'alguém'} em ${Fmt.data(tarefa.concluidaEm!)}'
                  '${tarefa.comentario == null ? '' : ' · "${tarefa.comentario}"'}',
                  style: LfTexto.rotulo,
                ),
              if (!tarefa.obrigatoria) const LfSelo(texto: 'Opcional'),
            ]),
          ]),
        ),
        if (status == StatusTarefa.fazendo && !tarefa.atrasada) const LfSelo(texto: 'Em andamento', cor: LfCores.primaria, fundo: LfCores.primaria50),
        if (tarefa.atrasada && !feito) const LfSelo(icone: Icons.schedule, texto: 'Atrasada', cor: LfCores.erroTexto, fundo: LfCores.superficie2),
      ]),
    );
  }
}

class _QuadroTarefas extends StatelessWidget {
  const _QuadroTarefas({required this.tarefas, required this.onChange});
  final List<Tarefa> tarefas;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    const colunas = [(StatusTarefa.aFazer, 'A fazer'), (StatusTarefa.fazendo, 'Fazendo'), (StatusTarefa.feito, 'Feito')];
  final s = context.sessao;
    return LayoutBuilder(builder: (context, c) {
      final largura = c.maxWidth < 660 ? 220.0 : (c.maxWidth - 24) / 3;
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final (i, par) in colunas.indexed) ...[
            if (i > 0) const SizedBox(width: 12),
            Container(
              width: largura,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: LfCores.regra, borderRadius: BorderRadius.circular(LfMedidas.cantoKpi)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  Text(par.$2.toUpperCase(), style: LfTexto.legenda.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.7)),
                  const SizedBox(width: 6),
                  Text('${tarefas.where((t) => s.statusTarefa(t.id, padrao: t.status) == par.$1).length}', style: LfTexto.legenda),
                ]),
                const SizedBox(height: 8),
                for (final t in tarefas.where((t) => s.statusTarefa(t.id, padrao: t.status) == par.$1))
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: LfCores.superficie,
                      borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
                      border: Border(
                        left: BorderSide(
                          color: t.atrasada ? LfCores.erro : (par.$1 == StatusTarefa.feito ? LfCores.secundaria : LfCores.primaria2),
                          width: 3,
                        ),
                      ),
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(t.fase.toUpperCase(), style: LfTexto.legenda.copyWith(fontSize: 10, letterSpacing: 0.5)),
                      const SizedBox(height: 2),
                      Text(t.titulo, style: LfTexto.forte.copyWith(fontSize: 13, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 6),
                      if (par.$1 != StatusTarefa.feito)
                        Align(
                          alignment: Alignment.centerRight,
                          child: LfBotao.fantasma(
                            rotulo: par.$1 == StatusTarefa.aFazer ? 'Começar' : 'Concluir',
                            icone: Icons.arrow_forward,
                            iconeDireita: true,
                            pequeno: true,
                            aoTocar: () {
                              s.mudarTarefa(t.id, par.$1 == StatusTarefa.aFazer ? StatusTarefa.fazendo : StatusTarefa.feito);
                              onChange();
                            },
                          ),
                        ),
                    ]),
                  ),
              ]),
            ),
          ],
        ]),
      );
    });
  }
}