import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../core/util/formatos.dart';
import '../../../dados/exemplos.dart';
import '../../../dados/modelos.dart';
import 'tarefas_pecas.dart';

const _respsDoModelo = [RespTarefa.rh, RespTarefa.gestor, RespTarefa.ti, RespTarefa.propria];

/// Editar modelo (V7): fases, responsável, prazo relativo, obrigatória, reordenar e prévia com datas.
/// Mudar o modelo vale só para quem for cadastrado depois.
class ModeloEditorTela extends StatefulWidget {
  const ModeloEditorTela({super.key});

  @override
  State<ModeloEditorTela> createState() => _ModeloEditorTelaState();
}

class _ModeloEditorTelaState extends State<ModeloEditorTela> {
  late final ModeloChecklist _m = context.sessao.modeloChecklist.copia();
  int _seq = 0;

  void _editarTitulo(TarefaModelo t) {
    final c = TextEditingController(text: t.titulo);
    final chave = GlobalKey<FormState>();
    lfAbrirModal<void>(
      context,
      titulo: 'Editar tarefa do modelo',
      rotuloAcao: 'Salvar',
      formulario: true,
      validar: () => chave.currentState?.validate() ?? false,
      corpo: Form(
        key: chave,
        child: LfCampo(
          rotulo: 'Título',
          obrigatorio: true,
          controlador: c,
          validador: (v) => (v ?? '').trim().length < 3 ? 'Informe o título da tarefa' : null,
        ),
      ),
      aoConfirmar: () => setState(() => t.titulo = c.text.trim()),
    );
  }

  void _renomearFase(FaseModelo f) {
    final c = TextEditingController(text: f.nome);
    final chave = GlobalKey<FormState>();
    lfAbrirModal<void>(
      context,
      titulo: 'Nome da fase',
      rotuloAcao: 'Salvar',
      formulario: true,
      validar: () => chave.currentState?.validate() ?? false,
      corpo: Form(
        key: chave,
        child: LfCampo(
          rotulo: 'Nome',
          obrigatorio: true,
          controlador: c,
          validador: (v) => (v ?? '').trim().isEmpty ? 'Informe o nome da fase' : null,
        ),
      ),
      aoConfirmar: () => setState(() => f.nome = c.text.trim()),
    );
  }

  void _moverTarefa(FaseModelo f, int i, int d) => setState(() {
        final j = i + d;
        if (j < 0 || j >= f.tarefas.length) return;
        f.tarefas.insert(j, f.tarefas.removeAt(i));
      });

  void _moverFase(int i, int d) => setState(() {
        final j = i + d;
        if (j < 0 || j >= _m.fases.length) return;
        _m.fases.insert(j, _m.fases.removeAt(i));
      });

  Widget _linha(FaseModelo f, int i) {
    final t = f.tarefas[i];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: LayoutBuilder(builder: (context, c) {
        final largo = c.maxWidth >= 640;
        final titulo = InkWell(
          onTap: () => _editarTitulo(t),
          child: Text(t.titulo, style: LfTexto.corpo2.copyWith(fontWeight: FontWeight.w600), maxLines: 2, overflow: TextOverflow.ellipsis),
        );
        final resp = LfSelecao<RespTarefa>(
          valor: t.resp,
          opcoes: _respsDoModelo,
          rotuloDe: (x) => x.rotulo,
          largura: 150,
          compacto: true,
          aoMudar: (v) => setState(() => t.resp = v),
        );
        final prazo = LfSelecao<int>(
          valor: t.prazoDias,
          opcoes: prazosRelativos.contains(t.prazoDias) ? prazosRelativos : [...prazosRelativos, t.prazoDias],
          rotuloDe: prazoRelativo,
          largura: 130,
          compacto: true,
          aoMudar: (v) => setState(() => t.prazoDias = v),
        );
        final obrig = Tooltip(
          message: 'Obrigatória',
          child: SizedBox(width: 56, height: 24, child: FittedBox(child: Switch(value: t.obrigatoria, onChanged: (v) => setState(() => t.obrigatoria = v)))),
        );
        final acoes = [
          LfBotaoIcone(icone: Icons.arrow_upward, dica: 'Subir', aoTocar: () => _moverTarefa(f, i, -1)),
          LfBotaoIcone(icone: Icons.arrow_downward, dica: 'Descer', aoTocar: () => _moverTarefa(f, i, 1)),
          LfBotaoIcone(icone: Icons.delete_outline, dica: 'Remover', aoTocar: () => setState(() => f.tarefas.removeAt(i))),
        ];
        if (largo) {
          return Row(children: [
            Expanded(child: titulo),
            const SizedBox(width: 10),
            resp,
            const SizedBox(width: 10),
            prazo,
            const SizedBox(width: 6),
            obrig,
            ...acoes,
          ]);
        }
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          titulo,
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            resp,
            prazo,
            Row(mainAxisSize: MainAxisSize.min, children: [obrig, Text('Obrigatória', style: LfTexto.legenda)]),
            ...acoes,
          ]),
        ]);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    if (s.perfil != Perfil.rh && s.perfil != Perfil.admin) {
      return LfPagina(filhos: [
        LfVazio(
          titulo: 'Só RH e Admin editam o modelo',
          icone: Icons.lock_outline,
          acao: LfBotao.contorno(rotulo: 'Voltar', aoTocar: () => context.go('/tarefas')),
        ),
      ]);
    }
    final h = soDia(Exemplos.hoje);
    final entrada = DateTime(h.year, h.month, h.day + 7);
    final emAndamento = s.pessoasEmIntegracao().length;

    final form = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const LfTituloGrupo.espaco(),
      for (final (n, f) in _m.fases.indexed) ...[
        if (n > 0) const SizedBox(height: 16),
        LfBlocoNumerado(
          numero: n + 1,
          titulo: f.nome,
          filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            LayoutBuilder(
              builder: (context, c) => c.maxWidth < 640
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(children: [
                        Expanded(child: Text('Tarefa', style: LfTexto.legenda)),
                        const SizedBox(width: 10),
                        SizedBox(width: 150, child: Text('Responsável', style: LfTexto.legenda)),
                        const SizedBox(width: 10),
                        SizedBox(width: 130, child: Text('Prazo', style: LfTexto.legenda)),
                        const SizedBox(width: 6),
                        SizedBox(width: 56, child: Text('Obrig.', style: LfTexto.legenda)),
                        const SizedBox(width: 108),
                      ]),
                    ),
            ),
            if (f.tarefas.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text('Nenhuma tarefa nesta fase.', style: LfTexto.rotulo)),
            for (final (i, _) in f.tarefas.indexed) ...[
              if (i > 0) const LfRegra(),
              _linha(f, i),
            ],
            const SizedBox(height: 6),
            Row(children: [
              LfBotao.fantasma(
                rotulo: 'Adicionar tarefa',
                icone: Icons.add,
                pequeno: true,
                aoTocar: () => setState(() => f.tarefas.add(TarefaModelo(id: 'n${_seq++}-${f.tarefas.length}', titulo: 'Nova tarefa', resp: RespTarefa.rh, prazoDias: 0))),
              ),
              const Spacer(),
              LfBotaoIcone(icone: Icons.edit_outlined, dica: 'Renomear fase', aoTocar: () => _renomearFase(f)),
              LfBotaoIcone(icone: Icons.keyboard_arrow_up, dica: 'Subir fase', aoTocar: () => _moverFase(n, -1)),
              LfBotaoIcone(icone: Icons.keyboard_arrow_down, dica: 'Descer fase', aoTocar: () => _moverFase(n, 1)),
            ]),
          ]),
        ),
      ],
      const SizedBox(height: 16),
      Align(
        alignment: Alignment.centerLeft,
        child: LfBotao.contorno(
          rotulo: 'Adicionar fase',
          icone: Icons.add,
          aoTocar: () => setState(() => _m.fases.add(FaseModelo('Nova fase', []))),
        ),
      ),
    ]);

    final previa = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const LfTituloGrupo('Prévia'),
      Container(
        decoration: lfCaixa,
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Para quem entra em ${Fmt.data(entrada)}', style: LfTexto.forte),
          const SizedBox(height: 2),
          Text(Fmt.plural(_m.total, 'tarefa', 'tarefas'), style: LfTexto.rotulo),
          const SizedBox(height: 10),
          for (final f in _m.fases)
            for (final t in f.tarefas.take(2))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(children: [
                  SizedBox(width: 48, child: Text(Fmt.diaMes(DateTime(entrada.year, entrada.month, entrada.day + t.prazoDias)), style: LfTexto.legenda)),
                  Expanded(child: Text(t.titulo, style: LfTexto.rotulo, maxLines: 1, overflow: TextOverflow.ellipsis)),
                ]),
              ),
        ]),
      ),
      const SizedBox(height: 16),
      TarefasNota(
        texto: 'Mudar o modelo vale só para quem for cadastrado depois. '
            '${emAndamento == 1 ? 'A integração em andamento fica' : 'As $emAndamento integrações em andamento ficam'} como estão.',
        icone: Icons.info_outline,
      ),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: lfCaixa,
        child: Row(children: [
          Expanded(child: LfBotao.contorno(rotulo: 'Cancelar', expandir: true, aoTocar: () => context.go('/tarefas'))),
          const SizedBox(width: 8),
          Expanded(
            child: LfBotao(
              rotulo: 'Salvar modelo',
              icone: Icons.check,
              expandir: true,
              aoTocar: () {
                if (_m.fases.any((f) => f.nome.trim().isEmpty) || _m.total == 0) {
                  lfAviso(context, 'O modelo precisa de ao menos uma tarefa', ok: false);
                  return;
                }
                s.salvarModeloChecklist(_m);
                lfAviso(context, 'Modelo salvo. Vale para as próximas integrações');
                context.go('/tarefas');
              },
            ),
          ),
        ]),
      ),
    ]);

    return LfPagina(filhos: [
      TarefasTrilha(folha: 'Modelo de checklist', voltar: () => context.go('/tarefas')),
      const SizedBox(height: 10),
      const LfCabecalhoTela(titulo: 'Modelo de checklist', descricao: 'Fases, tarefas, responsável e prazo contados da data de entrada'),
      const SizedBox(height: LfMedidas.e14),
      LfLayoutLateral(principal: form, lateral: previa, larguraLateral: 400),
    ]);
  }
}
