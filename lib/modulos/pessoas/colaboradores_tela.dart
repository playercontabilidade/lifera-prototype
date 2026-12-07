import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';
import '../../core/util/formatos.dart';
import '../../dados/modelos.dart';
import '../../dados/ponto/cadastros_ponto.dart';
import '../../dados/ponto/enums_ponto.dart';
import 'pessoas_moldura.dart';

enum _Pend { semEscala, semCanal, semLocal }

/// Selo da situação de cadastro (lista e Perfil).
class SeloSituacao extends StatelessWidget {
  const SeloSituacao({super.key, required this.cadastro});

  final SituacaoCadastro cadastro;

  @override
  Widget build(BuildContext context) => LfSelo(
        texto: cadastro.rotulo,
        cor: cadastro == SituacaoCadastro.ativo ? LfCores.okTexto : LfCores.texto2,
        fundo: cadastro == SituacaoCadastro.ativo ? LfCores.secundaria50 : LfCores.superficie2,
      );
}

class ColaboradoresTela extends StatefulWidget {
  const ColaboradoresTela({super.key});

  @override
  State<ColaboradoresTela> createState() => _ColaboradoresTelaState();
}

class _ColaboradoresTelaState extends State<ColaboradoresTela> {
  SituacaoCadastro? _filtro = SituacaoCadastro.ativo;
  _Pend? _pend;
  String _busca = '';

  static bool _tem(Pessoa p, _Pend q) => p.cadastro == SituacaoCadastro.ativo && p.controlePonto && switch (q) {
        _Pend.semEscala => p.escalaId == null,
        _Pend.semCanal => p.canais.isEmpty,
        _Pend.semLocal => p.localId == null,
      };

  void _filtrar(BuildContext context, List<CampoPersonalizado> campos) {
    final ativos = [for (final c in campos) if (c.ativo) c];
    var campo = ativos.isEmpty ? null : ativos.first;
    lfAbrirModal(
      context,
      titulo: 'Filtrar colaboradores',
      subtitulo: 'Por campo personalizado',
      formulario: true,
      rotuloAcao: 'Aplicar',
      aoConfirmar: () => lfAviso(context, 'Protótipo: o filtro por campo ainda não muda a lista'),
      corpo: StatefulBuilder(builder: (context, set) {
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (campo == null)
            Text('Nenhum campo personalizado ativo.', style: LfTexto.corpo2)
          else ...[
            LfSelecao<CampoPersonalizado>(
              largura: double.infinity,
              rotulo: 'Campo',
              valor: campo!,
              opcoes: ativos,
              rotuloDe: (c) => c.nome,
              aoMudar: (v) => set(() => campo = v),
            ),
            const SizedBox(height: 14),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(
                width: 160,
                child: LfSelecao<String>(
                  largura: double.infinity,
                  rotulo: 'Operador',
                  valor: 'Igual a',
                  opcoes: const ['Igual a'],
                  rotuloDe: (x) => x,
                  aoMudar: (_) {},
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: campo!.tipo == TipoCampo.simNao || campo!.tipo == TipoCampo.selecao
                    ? LfSelecao<String>(
                        largura: double.infinity,
                        rotulo: 'Valor',
                        valor: campo!.tipo == TipoCampo.simNao ? 'Sim' : campo!.opcoes.first,
                        opcoes: campo!.tipo == TipoCampo.simNao ? const ['Sim', 'Não'] : campo!.opcoes,
                        rotuloDe: (x) => x,
                        aoMudar: (_) {},
                      )
                    : const LfCampo(rotulo: 'Valor'),
              ),
            ]),
            const SizedBox(height: 8),
            LfBotao.fantasma(
              rotulo: 'Adicionar condição',
              icone: Icons.add,
              pequeno: true,
              aoTocar: () => lfAviso(context, 'Protótipo: nova condição'),
            ),
          ],
        ]);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final todos = s.pessoas;
    int qtd(SituacaoCadastro x) => todos.where((p) => p.cadastro == x).length;
    int pend(_Pend q) => todos.where((p) => _tem(p, q)).length;
    final lista = [
      for (final p in todos)
        if ((_filtro == null || p.cadastro == _filtro) &&
            (_pend == null || _tem(p, _pend!)) &&
            Fmt.casa(_busca, [p.nome, p.cargo, p.departamento, p.email, p.matricula, p.matriculaExterna, p.cpf]))
          p,
    ];
    final semEscala = pend(_Pend.semEscala);
    final deps = s.departamentos.where((d) => d.ativo).toList();

    Widget cabecalho() => Container(
          color: LfCores.superficie2,
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: LayoutBuilder(builder: (context, c) {
            final larga = c.maxWidth >= 900;
            final media = c.maxWidth >= 640;
            Text t(String x) => Text(x, style: LfTexto.legenda.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.6));
            return Row(children: [
              const SizedBox(width: 50),
              Expanded(flex: 4, child: t('COLABORADOR')),
              if (media) Expanded(flex: 3, child: t('DEPARTAMENTO')),
              if (larga) Expanded(flex: 3, child: t('LOCAL')),
              if (larga) Expanded(flex: 3, child: t('ESCALA')),
              Expanded(flex: 3, child: t('PONTO')),
              const SizedBox(width: 26),
            ]);
          }),
        );

    // Altura fixa 32 (spec §6.3); rolagem horizontal se os chips não cabem — mantém o alinhamento do painel.
    final faixaFiltros = SizedBox(
      height: 32,
      child: Row(children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              LfFiltroChip(
                rotulo: 'Ativos',
                ativo: _filtro == SituacaoCadastro.ativo,
                contagem: qtd(SituacaoCadastro.ativo),
                aoTocar: () => setState(() => _filtro = SituacaoCadastro.ativo),
              ),
              const SizedBox(width: 8),
              LfFiltroChip(
                rotulo: 'Inativos',
                ativo: _filtro == SituacaoCadastro.inativo,
                contagem: qtd(SituacaoCadastro.inativo),
                aoTocar: () => setState(() => _filtro = SituacaoCadastro.inativo),
              ),
              const SizedBox(width: 8),
              LfFiltroChip(
                rotulo: 'Transferidos',
                ativo: _filtro == SituacaoCadastro.transferido,
                contagem: qtd(SituacaoCadastro.transferido),
                aoTocar: () => setState(() => _filtro = SituacaoCadastro.transferido),
              ),
              const SizedBox(width: 8),
              LfFiltroChip(
                rotulo: 'Todos',
                ativo: _filtro == null,
                contagem: todos.length,
                aoTocar: () => setState(() => _filtro = null),
              ),
            ]),
          ),
        ),
        const SizedBox(width: 8),
        LfBotao.contorno(
          rotulo: 'Filtrar por campo',
          icone: Icons.filter_list,
          pequeno: true,
          aoTocar: () => _filtrar(context, s.camposPersonalizados),
        ),
      ]),
    );

    final principal = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      faixaFiltros,
      const SizedBox(height: 14),
      LfTituloGrupo('Colaboradores', n: lista.length),
      if (lista.isEmpty)
        LfCartao(
          filho: LfVazio(
            icone: Icons.person_search_outlined,
            titulo: 'Nenhum colaborador encontrado',
            texto: _busca.trim().isEmpty
                ? 'Troque o filtro de situação ou a pendência.'
                : 'Nada combina com "$_busca".',
          ),
        )
      else
        Container(
          key: const Key('caixa-colaboradores'),
          clipBehavior: Clip.antiAlias,
          decoration: lfCaixa,
          child: Column(children: [
            cabecalho(),
            for (final p in lista) ...[
              const LfRegra(),
              _LinhaColab(
                pessoa: p,
                escala: s.escalas.where((e) => e.id == p.escalaId).firstOrNull?.nome,
                local: s.locais.where((e) => e.id == p.localId).firstOrNull?.apelido,
              ),
            ],
          ]),
        ),
    ]);

    Widget linhaPend(IconData icone, String texto, _Pend q) {
      final n = pend(q);
      final marcado = _pend == q;
      return InkWell(
        onTap: n == 0 ? null : () => setState(() => _pend = marcado ? null : q),
        borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: marcado ? LfCores.primaria50 : null,
            borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta),
          ),
          child: Row(children: [
            Icon(icone, size: 18, color: n == 0 ? LfCores.okTexto : LfCores.avisoTexto),
            const SizedBox(width: 10),
            Expanded(child: Text(texto, style: LfTexto.corpo)),
            n == 0
                ? const Icon(Icons.check, size: 16, color: LfCores.okTexto)
                : LfSelo(texto: '$n', cor: LfCores.avisoTexto, fundo: LfCores.nota),
          ]),
        ),
      );
    }

    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 32 + 14),
      const LfTituloGrupo.espaco(),
      LfCartao(
        key: const Key('painel-pendencias'),
        titulo: 'Pendências do cadastro',
        descricao: 'Toque para filtrar a lista',
        icone: Icons.rule_folder_outlined,
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          linhaPend(Icons.view_week_outlined, 'Sem escala', _Pend.semEscala),
          linhaPend(Icons.devices_outlined, 'Sem canal: ponto bloqueado', _Pend.semCanal),
          linhaPend(Icons.place_outlined, 'Sem local de trabalho', _Pend.semLocal),
          if (_pend != null) ...[
            const SizedBox(height: 6),
            LfBotao.fantasma(
              rotulo: 'Limpar pendência',
              icone: Icons.close,
              pequeno: true,
              aoTocar: () => setState(() => _pend = null),
            ),
          ],
        ]),
      ),
      const SizedBox(height: 16),
      LfCartao(
        titulo: 'Por departamento',
        descricao: 'Colaboradores ativos',
        icone: Icons.account_tree_outlined,
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final d in deps)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(children: [
                Expanded(child: Text(d.nome, style: LfTexto.corpo, maxLines: 1, overflow: TextOverflow.ellipsis)),
                Text(
                  '${todos.where((p) => p.departamentoId == d.id && p.cadastro == SituacaoCadastro.ativo).length}',
                  style: LfTexto.forte,
                ),
              ]),
            ),
        ]),
      ),
    ]);

    return PessoasMoldura(
      aba: 'colab',
      busca: 'Buscar colaborador',
      aoBuscar: (v) => setState(() => _busca = v),
      hero: LfHeroi(
        cor: LfCores.primaria,
        icone: Icons.groups_outlined,
        etiqueta: 'Pessoas · Colaboradores',
        titulo: Fmt.plural(qtd(SituacaoCadastro.ativo), 'colaborador ativo', 'colaboradores ativos'),
        texto: semEscala == 0
            ? 'Todos os que batem ponto têm escala. ${Fmt.plural(qtd(SituacaoCadastro.inativo), 'inativo', 'inativos')} e ${Fmt.plural(qtd(SituacaoCadastro.transferido), 'transferido', 'transferidos')}.'
            : '${Fmt.plural(semEscala, 'colaborador sem escala', 'colaboradores sem escala')}. Eles ainda não conseguem bater o ponto.',
        acao: LfBotao.claro(
          rotulo: 'Novo colaborador',
          icone: Icons.person_add_alt_1_outlined,
          aoTocar: () => context.go('/pessoas/colaboradores/novo'),
        ),
      ),
      principal: principal,
      lateral: lateral,
    );
  }
}

class _LinhaColab extends StatelessWidget {
  const _LinhaColab({required this.pessoa, required this.escala, required this.local});

  final Pessoa pessoa;
  final String? escala;
  final String? local;

  @override
  Widget build(BuildContext context) {
    final p = pessoa;
    Widget ponto() {
      if (!p.ativo) return SeloSituacao(cadastro: p.cadastro);
      if (!p.controlePonto) return Text('Sem controle', style: LfTexto.rotulo);
      if (p.escalaId == null) {
        return const LfSelo(
          icone: Icons.warning_amber_rounded,
          texto: 'Sem escala',
          cor: LfCores.avisoTexto,
          fundo: LfCores.nota,
        );
      }
      if (p.canais.isEmpty) {
        return const LfSelo(
          icone: Icons.block,
          texto: 'Sem canal',
          cor: LfCores.erroTexto,
          fundo: LfCores.humorRuimFundo,
        );
      }
      return const LfSelo(icone: Icons.check, texto: 'Em dia', cor: LfCores.okTexto, fundo: LfCores.secundaria50);
    }

    return InkWell(
      onTap: () => context.go('/pessoas/colaboradores/${p.id}'),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        child: LayoutBuilder(builder: (context, c) {
          final larga = c.maxWidth >= 900;
          final media = c.maxWidth >= 640;
          Widget txt(String? t) => Text(t ?? '—', style: LfTexto.corpo2, maxLines: 1, overflow: TextOverflow.ellipsis);
          return Row(children: [
            LfAvatar(nome: p.nome, id: p.id, tamanho: 36),
            const SizedBox(width: 14),
            Expanded(
              flex: 4,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  p.nome,
                  style: LfTexto.forte.copyWith(color: p.ativo ? LfCores.texto : LfCores.texto2),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text('${p.cargo} · matrícula ${p.matricula}', style: LfTexto.rotulo, maxLines: 1, overflow: TextOverflow.ellipsis),
              ]),
            ),
            if (media) Expanded(flex: 3, child: txt(p.departamento)),
            if (larga) Expanded(flex: 3, child: txt(local)),
            if (larga) Expanded(flex: 3, child: txt(escala)),
            Expanded(flex: 3, child: Align(alignment: Alignment.centerLeft, child: ponto())),
            const Icon(Icons.chevron_right, size: 18, color: LfCores.textoFraco),
          ]);
        }),
      ),
    );
  }
}
