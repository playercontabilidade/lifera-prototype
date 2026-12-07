import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';
import '../../core/util/formatos.dart';
import '../../dados/ponto/cadastros_ponto.dart';
import '../../dados/ponto/enums_ponto.dart';
import 'mapa_raio.dart';
import 'pessoas_moldura.dart';

class LocaisTela extends StatefulWidget {
  const LocaisTela({super.key});

  @override
  State<LocaisTela> createState() => _LocaisTelaState();
}

class _LocaisTelaState extends State<LocaisTela> {
  int _sel = 0;
  String _busca = '';

  void _modal(BuildContext context, {LocalTrabalho? local}) {
    var uf = local?.uf;
    var fuso = local?.fuso ?? FusoHorario.brasilia;
    lfAbrirModal(
      context,
      titulo: local == null ? 'Novo local de trabalho' : 'Editar local de trabalho',
      subtitulo: 'Onde o ponto é registrado',
      formulario: true,
      rotuloAcao: 'Salvar',
      aoConfirmar: () => lfAviso(context, 'Protótipo: nada foi salvo'),
      corpo: StatefulBuilder(builder: (context, set) {
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          LfCampo(rotulo: 'Apelido', obrigatorio: true, dica: 'Até 100 caracteres', controlador: TextEditingController(text: local?.apelido ?? '')),
          const SizedBox(height: 14),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: LfSelecao<FusoHorario>(
                largura: double.infinity,
                rotulo: 'Fuso horário oficial',
                valor: fuso,
                opcoes: FusoHorario.values,
                rotuloDe: (f) => f.rotulo,
                aoMudar: (v) => set(() => fuso = v),
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 170,
              child: LfCampo(rotulo: 'Raio de tolerância (m)', controlador: TextEditingController(text: '${local?.raioMetros ?? 50}')),
            ),
          ]),
          const SizedBox(height: 14),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 150, child: LfCampo(rotulo: 'CEP', dica: '00000-000', controlador: TextEditingController(text: local?.cep ?? ''))),
            const SizedBox(width: 12),
            SizedBox(
              width: 110,
              child: LfSelecao<String>(
                largura: double.infinity,
                rotulo: 'Estado',
                valor: uf ?? 'GO',
                opcoes: const ['GO', 'TO', 'DF', 'MT', 'SP'],
                rotuloDe: (u) => u,
                aoMudar: (v) => set(() => uf = v),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: LfCampo(rotulo: 'Cidade', controlador: TextEditingController(text: local?.cidade ?? ''))),
          ]),
          const SizedBox(height: 14),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: LfCampo(rotulo: 'Bairro', controlador: TextEditingController(text: local?.bairro ?? ''))),
            const SizedBox(width: 12),
            Expanded(flex: 2, child: LfCampo(rotulo: 'Logradouro', controlador: TextEditingController(text: local?.logradouro ?? ''))),
          ]),
        ]);
      }),
    );
  }

  String _tituloHeroi(List<LocalTrabalho> todos) {
    final n = todos.length;
    final raios = todos.map((x) => x.raioMetros).toList()..sort();
    if (raios.first == raios.last) {
      return '${Fmt.plural(n, 'local', 'locais')} com raio de ${raios.first} metros';
    }
    return '${Fmt.plural(n, 'local', 'locais')} com raio de ${raios.first} a ${raios.last} metros';
  }

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final todos = s.locais;
    final locais = [
      for (final x in todos)
        if (Fmt.casa(_busca, [x.apelido, x.cidade, x.bairro, x.logradouro, x.cep])) x
    ];
    final pessoasDe = {for (final x in todos) x.id: s.pessoas.where((p) => p.localId == x.id).length};
    final l = locais.isEmpty ? null : locais[_sel.clamp(0, locais.length - 1)];
    final buscaVazia = _busca.trim().isNotEmpty && locais.isEmpty;

    final Widget principal;
    if (todos.isEmpty) {
      principal = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const LfTituloGrupo('Locais', n: 0),
        LfVazio(
          icone: Icons.place_outlined,
          titulo: 'Nenhum local de trabalho ainda',
          acao: LfBotao(rotulo: 'Novo local', icone: Icons.add, aoTocar: () => _modal(context)),
        ),
      ]);
    } else if (buscaVazia) {
      principal = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        LfTituloGrupo('Locais', n: 0),
        LfVazio(
          icone: Icons.search_off,
          titulo: 'Nenhum local encontrado',
          texto: 'Nada combina com "$_busca".',
        ),
      ]);
    } else {
      principal = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        LfTituloGrupo('Locais', n: locais.length),
        LayoutBuilder(builder: (context, c) {
          final colunas = (c.maxWidth / 300).floor().clamp(1, 6);
          final largura = (c.maxWidth - 12 * (colunas - 1)) / colunas;
          return Wrap(spacing: 12, runSpacing: 12, children: [
            for (final (i, x) in locais.indexed)
              SizedBox(
                width: largura,
                child: _CartaoLocal(
                  key: Key('cartao-local-${x.id}'),
                  local: x,
                  pessoas: pessoasDe[x.id]!,
                  selecionado: i == _sel,
                  aoTocar: () => setState(() => _sel = i),
                ),
              ),
          ]);
        }),
      ]);
    }

    final lateral = l == null
        ? const SizedBox.shrink()
        : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const LfTituloGrupo.espaco(),
            LfCartao(
              key: const Key('painel-local'),
              titulo: l.apelido,
              descricao: '${l.cidade}-${l.uf} · ${l.bairro}',
              icone: Icons.place_outlined,
              filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                MapaRaio(raio: l.raioMetros),
                const SizedBox(height: 14),
                LfLinhaDado(icone: Icons.place_outlined, rotulo: 'Endereço', valor: '${l.logradouro}, ${l.bairro}'),
                LfLinhaDado(icone: Icons.local_post_office_outlined, rotulo: 'CEP', valor: l.cep),
                LfLinhaDado(icone: Icons.public, rotulo: 'Fuso horário', valor: l.fuso.rotulo),
                LfLinhaDado(icone: Icons.radar, rotulo: 'Raio de tolerância', valor: '${l.raioMetros} metros'),
                LfLinhaDado(
                  icone: Icons.groups_outlined,
                  rotulo: 'Colaboradores neste local',
                  valor: Fmt.plural(pessoasDe[l.id]!, 'pessoa', 'pessoas'),
                ),
                const SizedBox(height: 6),
                const LfRegra(),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  LfBotao.contorno(rotulo: 'Editar', icone: Icons.edit_outlined, pequeno: true, aoTocar: () => _modal(context, local: l)),
                  LfBotao.fantasma(
                    rotulo: 'Ver colaboradores',
                    icone: Icons.groups_outlined,
                    pequeno: true,
                    aoTocar: () => context.go('/pessoas/colaboradores'),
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
                    'Quem bate o ponto fora do raio gera um alerta para o RH, a não ser que o colaborador esteja marcado como externo no cadastro.',
                    style: LfTexto.corpo2.copyWith(color: LfCores.avisoTexto),
                  ),
                ),
              ]),
            ),
          ]);

    return PessoasMoldura(
      aba: 'locais',
      busca: 'Buscar local',
      aoBuscar: (v) => setState(() {
        _busca = v;
        _sel = 0;
      }),
      hero: LfHeroi(
        cor: LfCores.secundariaEscura,
        icone: Icons.place_outlined,
        etiqueta: 'Pessoas · Locais de trabalho',
        titulo: todos.isEmpty ? 'Nenhum local de trabalho' : _tituloHeroi(todos),
        texto: 'O raio é a distância em que o ponto vale. Fora dele, o RH recebe um alerta.',
        acao: LfBotao.claro(rotulo: 'Novo local', icone: Icons.add, aoTocar: () => _modal(context)),
      ),
      principal: principal,
      lateral: lateral,
    );
  }
}

class _CartaoLocal extends StatelessWidget {
  const _CartaoLocal({
    super.key,
    required this.local,
    required this.pessoas,
    required this.selecionado,
    required this.aoTocar,
  });

  final LocalTrabalho local;
  final int pessoas;
  final bool selecionado;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: aoTocar,
        borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
        child: Container(
          height: 150,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: LfCores.superficie,
            borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
            border: Border.all(color: selecionado ? LfCores.primaria : LfCores.borda, width: selecionado ? 2 : 1),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(color: LfCores.secundaria50, borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa)),
                child: const Icon(Icons.place_outlined, size: 18, color: LfCores.secundariaTexto),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(local.apelido, style: LfTexto.forte, maxLines: 1, overflow: TextOverflow.ellipsis)),
            ]),
            const SizedBox(height: 8),
            Expanded(
              child: Text(
                '${local.logradouro} · ${local.bairro}\n${local.cidade}-${local.uf}',
                style: LfTexto.corpo2,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(spacing: 6, runSpacing: 4, children: [
              LfPilula(icone: Icons.radar, texto: 'Raio ${local.raioMetros} m'),
              LfPilula(icone: Icons.groups_outlined, texto: Fmt.plural(pessoas, 'pessoa', 'pessoas')),
            ]),
          ]),
        ),
      );
}
