import 'package:flutter/material.dart';

import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';
import '../../core/util/formatos.dart';
import '../../dados/modelos.dart';
import '../../dados/ponto/cadastros_ponto.dart';
import 'pessoas_moldura.dart';

class DepartamentosTela extends StatefulWidget {
  const DepartamentosTela({super.key});

  @override
  State<DepartamentosTela> createState() => _DepartamentosTelaState();
}

class _DepartamentosTelaState extends State<DepartamentosTela> {
  int _sel = 0;
  String _busca = '';

  void _departamento(BuildContext context, {String titulo = 'Novo departamento'}) {
    lfAbrirModal(
      context,
      titulo: titulo,
      subtitulo: 'Cadastro de departamento',
      formulario: true,
      rotuloAcao: 'Salvar',
      aoConfirmar: () => lfAviso(context, 'Protótipo: nada foi salvo'),
      corpo: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const LfCampo(rotulo: 'Nome do departamento', obrigatorio: true),
        const SizedBox(height: 14),
        const LfCampo(rotulo: 'Descrição', linhas: 3, dica: 'Até 100 caracteres'),
        const SizedBox(height: 4),
        Align(alignment: Alignment.centerRight, child: Text('0/100', style: LfTexto.legenda)),
      ]),
    );
  }

  void _cargo(BuildContext context, String departamento) {
    lfAbrirModal(
      context,
      titulo: 'Novo cargo',
      subtitulo: departamento,
      formulario: true,
      rotuloAcao: 'Salvar',
      aoConfirmar: () => lfAviso(context, 'Protótipo: nada foi salvo'),
      corpo: const Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        LfCampo(rotulo: 'Nome do cargo', obrigatorio: true),
        SizedBox(height: 14),
        LfCampo(rotulo: 'Descrição', linhas: 3, dica: 'Até 100 caracteres'),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final todos = s.departamentos;
    final pessoas = s.pessoas;
    final cargos = s.cargos;
    final deps = [
      for (final d in todos)
        if (Fmt.casa(_busca, [
          d.nome,
          d.descricao,
          d.coordenadorId == null ? null : s.pessoa(d.coordenadorId!)?.nome,
          ...cargos.where((c) => c.departamentoId == d.id).map((c) => c.nome),
        ]))
          d
    ];
    final ativos = todos.where((d) => d.ativo).toList();
    final cargosAtivos = ativos.fold<int>(0, (a, d) => a + cargos.where((c) => c.departamentoId == d.id).length);
    final semCoord = ativos.where((d) => d.coordenadorId == null).length;
    final vazioLista = todos.isEmpty;
    final buscaVazia = _busca.trim().isNotEmpty && deps.isEmpty;
    final d = deps.isEmpty ? null : deps[_sel.clamp(0, deps.length - 1)];

    return PessoasMoldura(
      aba: 'deps',
      busca: 'Buscar departamento',
      aoBuscar: (v) => setState(() {
        _busca = v;
        _sel = 0;
      }),
      hero: LfHeroi(
        cor: LfCores.primaria,
        icone: Icons.account_tree_outlined,
        etiqueta: 'Pessoas · Departamentos',
        titulo: '${Fmt.plural(ativos.length, 'departamento ativo', 'departamentos ativos')} e ${Fmt.plural(cargosAtivos, 'cargo', 'cargos')}',
        texto: semCoord == 0
            ? 'Todos os departamentos ativos têm coordenador.'
            : '${Fmt.plural(semCoord, 'departamento está', 'departamentos estão')} sem coordenador.',
        acao: LfBotao.claro(rotulo: 'Novo departamento', icone: Icons.add, aoTocar: () => _departamento(context)),
      ),
      principal: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        LfTituloGrupo('Departamentos', n: deps.length),
        if (vazioLista)
          LfVazio(
            icone: Icons.account_tree_outlined,
            titulo: 'Nenhum departamento ainda',
            acao: LfBotao(rotulo: 'Novo departamento', icone: Icons.add, aoTocar: () => _departamento(context)),
          )
        else if (buscaVazia)
          LfVazio(
            icone: Icons.search_off,
            titulo: 'Nenhum departamento encontrado',
            texto: 'Nada combina com "$_busca".',
          )
        else
          LfGrade(
            larguraMinima: 300,
            maxColunas: 6,
            filhos: [
              for (final (i, x) in deps.indexed)
                _CartaoDepartamento(
                  key: Key('cartao-${x.id}'),
                  departamento: x,
                  coordenador: x.coordenadorId == null ? null : s.pessoa(x.coordenadorId!),
                  pessoas: pessoas.where((p) => p.departamentoId == x.id).length,
                  cargos: cargos.where((c) => c.departamentoId == x.id).length,
                  selecionado: i == _sel,
                  aoTocar: () => setState(() => _sel = i),
                ),
            ],
          ),
      ]),
      lateral: d == null
          ? const LfTituloGrupo.espaco()
          : _PainelDepartamento(
              departamento: d,
              coordenador: d.coordenadorId == null ? null : s.pessoa(d.coordenadorId!),
              pessoas: pessoas.where((p) => p.departamentoId == d.id).toList(),
              cargos: cargos.where((c) => c.departamentoId == d.id).toList(),
              aoEditar: () => _departamento(context, titulo: 'Editar departamento'),
              aoCargo: () => _cargo(context, d.nome),
            ),
    );
  }
}

class _PainelDepartamento extends StatelessWidget {
  const _PainelDepartamento({
    required this.departamento,
    required this.coordenador,
    required this.pessoas,
    required this.cargos,
    required this.aoEditar,
    required this.aoCargo,
  });

  final Departamento departamento;
  final Pessoa? coordenador;
  final List<Pessoa> pessoas;
  final List<Cargo> cargos;
  final VoidCallback aoEditar;
  final VoidCallback aoCargo;

  @override
  Widget build(BuildContext context) {
    final d = departamento;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const LfTituloGrupo.espaco(),
      LfCartao(
        key: const Key('painel-departamento'),
        titulo: d.nome,
        descricao: d.descricao.isEmpty ? 'Sem descrição' : d.descricao,
        icone: Icons.account_tree_outlined,
        acao: d.ativo ? null : const LfSelo(texto: 'Inativo'),
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          LfLinhaDado(
            icone: Icons.supervisor_account_outlined,
            rotulo: 'Coordenador',
            valor: coordenador?.nome ?? 'Sem coordenador',
            direita: coordenador == null
                ? null
                : const LfSelo(
                    icone: Icons.verified_user_outlined,
                    texto: 'Permissão de gestor',
                    cor: LfCores.okTexto,
                    fundo: LfCores.secundaria50,
                  ),
          ),
          LfLinhaDado(
            icone: Icons.groups_outlined,
            rotulo: 'Colaboradores',
            valor: Fmt.plural(pessoas.length, 'pessoa', 'pessoas'),
          ),
          const SizedBox(height: 4),
          const LfRegra(),
          const LfTituloGrupo('Cargos', topo: 12),
          if (cargos.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text('Nenhum cargo ainda. Cadastre o primeiro.', style: LfTexto.corpo2),
            )
          else
            for (final c in cargos)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(children: [
                  const Icon(Icons.badge_outlined, size: 16, color: LfCores.texto2),
                  const SizedBox(width: 8),
                  Expanded(child: Text(c.nome, style: LfTexto.corpo, maxLines: 1, overflow: TextOverflow.ellipsis)),
                  Text(
                    Fmt.plural(pessoas.where((p) => p.cargoId == c.id).length, 'pessoa', 'pessoas'),
                    style: LfTexto.rotulo,
                  ),
                ]),
              ),
          const SizedBox(height: 8),
          LfBotao.contorno(rotulo: 'Novo cargo', icone: Icons.add, pequeno: true, aoTocar: aoCargo),
          const SizedBox(height: 14),
          const LfRegra(),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            LfBotao.contorno(rotulo: 'Editar', icone: Icons.edit_outlined, pequeno: true, aoTocar: aoEditar),
            LfBotao.contorno(
              rotulo: coordenador == null ? 'Escolher coordenador' : 'Alterar coordenador',
              icone: Icons.swap_horiz,
              pequeno: true,
              aoTocar: () => lfAviso(context, 'Protótipo: nada foi alterado'),
            ),
            if (coordenador != null)
              LfBotao.fantasma(
                rotulo: 'Remover coordenador',
                pequeno: true,
                aoTocar: () => lfAviso(context, 'Protótipo: nada foi alterado'),
              ),
            LfBotao.fantasma(
              rotulo: d.ativo ? 'Desativar' : 'Reativar',
              pequeno: true,
              aoTocar: () => lfAviso(context, 'Protótipo: nada foi alterado'),
            ),
          ]),
        ]),
      ),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: LfCores.nota,
          borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
          border: Border.all(color: LfCores.notaBorda),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.info_outline, size: 18, color: LfCores.avisoTexto),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'A permissão de coordenador é concedida ou revogada automaticamente conforme os vínculos do departamento. A pessoa afetada precisa entrar de novo no sistema.',
              style: LfTexto.corpo2.copyWith(color: LfCores.avisoTexto),
            ),
          ),
        ]),
      ),
    ]);
  }
}

class _CartaoDepartamento extends StatelessWidget {
  const _CartaoDepartamento({
    super.key,
    required this.departamento,
    required this.coordenador,
    required this.pessoas,
    required this.cargos,
    required this.selecionado,
    required this.aoTocar,
  });

  final Departamento departamento;
  final Pessoa? coordenador;
  final int pessoas;
  final int cargos;
  final bool selecionado;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final d = departamento;
    return InkWell(
      onTap: aoTocar,
      borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
      child: Container(
        height: 168,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: d.ativo ? LfCores.superficie : LfCores.superficie2,
          borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
          border: Border.all(color: selecionado ? LfCores.primaria : LfCores.borda, width: selecionado ? 2 : 1),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: d.ativo ? LfCores.primaria50 : LfCores.regra,
                borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
              ),
              child: Icon(Icons.account_tree_outlined, size: 18, color: d.ativo ? LfCores.primaria : LfCores.texto2),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(d.nome, style: LfTexto.forte, maxLines: 1, overflow: TextOverflow.ellipsis)),
            if (!d.ativo) const LfSelo(texto: 'Inativo'),
          ]),
          const SizedBox(height: 8),
          Expanded(child: Text(d.descricao, style: LfTexto.corpo2, maxLines: 2, overflow: TextOverflow.ellipsis)),
          if (coordenador != null)
            Row(children: [
              LfAvatar(nome: coordenador!.nome, id: coordenador!.id, tamanho: 26),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Coordena: ${coordenador!.nome}',
                  style: LfTexto.rotulo.copyWith(color: LfCores.texto),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ])
          else
            const LfSelo(icone: Icons.person_off_outlined, texto: 'Sem coordenador', cor: LfCores.avisoTexto, fundo: LfCores.nota),
          const SizedBox(height: 10),
          Wrap(spacing: 6, runSpacing: 4, children: [
            LfPilula(icone: Icons.groups_outlined, texto: Fmt.plural(pessoas, 'pessoa', 'pessoas')),
            LfPilula(icone: Icons.badge_outlined, texto: Fmt.plural(cargos, 'cargo', 'cargos')),
          ]),
        ]),
      ),
    );
  }
}
