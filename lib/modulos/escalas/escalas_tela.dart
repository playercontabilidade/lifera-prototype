import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/acesso/modulo.dart';
import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';
import '../../core/util/formatos.dart';
import '../../dados/modelos.dart';
import '../../dados/ponto/enums_ponto.dart';
import '../../dados/ponto/escalas_ponto.dart';
import 'semana_da_escala.dart';

IconData _iconeTipo(TipoEscala t) => switch (t) {
      TipoEscala.doze36 || TipoEscala.vinte4x48 => Icons.nightlight_outlined,
      TipoEscala.intermitente => Icons.shuffle_outlined,
      _ => Icons.calendar_view_week_outlined,
    };

/// Lista de escalas + painel (Admin/RH/Gestor) ou "Sua escala" (Colaborador).
class EscalasTela extends StatefulWidget {
  const EscalasTela({super.key});

  @override
  State<EscalasTela> createState() => _EscalasTelaState();
}

class _EscalasTelaState extends State<EscalasTela> {
  int _sel = 0;
  String _filtro = 'todas';

  List<Pessoa> _colaboradores(SessaoDemo s, Escala e) =>
      [for (final p in s.pessoas) if (p.escalaId == e.id) p];

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final todas = s.escalas;
    final edita = s.perfil == Perfil.admin || s.perfil == Perfil.rh;

    if (s.perfil == Perfil.colaborador) {
      final id = s.eu.escalaId;
      final minha = id == null ? null : todas.where((e) => e.id == id).firstOrNull;
      if (minha == null) {
        return const LfPagina(filhos: [
          LfCabecalhoTela(titulo: 'Escalas e jornada', descricao: 'O seu horário de trabalho'),
          SizedBox(height: LfMedidas.e14),
          LfVazio(titulo: 'Você ainda não tem uma escala'),
        ]);
      }
      final texto = minha.tipo.cicloUnico
          ? 'Tolerância de ${minha.toleranciaMin} minutos · escala de plantão'
          : 'Tolerância de ${minha.toleranciaMin} minutos · ${Fmt.horasMin(minha.previstoSemana)} por semana';
      return LfPagina(filhos: [
        const LfCabecalhoTela(titulo: 'Escalas e jornada', descricao: 'O seu horário de trabalho'),
        const SizedBox(height: LfMedidas.e14),
        LfHeroi(
          cor: LfCores.primaria,
          icone: Icons.view_week_outlined,
          etiqueta: 'Sua escala',
          titulo: minha.nome,
          texto: texto,
        ),
        const SizedBox(height: LfMedidas.e16),
        LfLayoutLateral(
          principal: LfCartao(
            titulo: 'Sua semana',
            descricao: 'Horários previstos',
            icone: Icons.calendar_view_week_outlined,
            filho: SemanaDaEscala(escala: minha),
          ),
          lateral: const LegendaDaEscala(),
          larguraLateral: 340,
        ),
      ]);
    }

    final ativas = [for (final e in todas) if (e.ativa) e];
    final lista = [
      for (final e in todas)
        if (_filtro == 'todas' || (_filtro == 'ativas') == e.ativa) e,
    ];
    if (todas.isEmpty) {
      return const LfPagina(filhos: [
        LfCabecalhoTela(
          titulo: 'Escalas e jornada',
          descricao: 'Horários de trabalho e quem trabalha em cada um',
        ),
      ]);
    }
    final e = todas[_sel.clamp(0, todas.length - 1)];
    final comEscala = ativas.fold<int>(0, (a, x) => a + _colaboradores(s, x).length);

    final principal = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Wrap(spacing: 8, runSpacing: 8, children: [
        LfFiltroChip(
          rotulo: 'Todas',
          ativo: _filtro == 'todas',
          contagem: todas.length,
          aoTocar: () => setState(() => _filtro = 'todas'),
        ),
        LfFiltroChip(
          rotulo: 'Ativas',
          ativo: _filtro == 'ativas',
          contagem: ativas.length,
          aoTocar: () => setState(() => _filtro = 'ativas'),
        ),
        LfFiltroChip(
          rotulo: 'Inativas',
          ativo: _filtro == 'inativas',
          contagem: todas.length - ativas.length,
          aoTocar: () => setState(() => _filtro = 'inativas'),
        ),
      ]),
      const SizedBox(height: 14),
      LfTituloGrupo('Escalas', n: lista.length),
      Container(
        key: const Key('caixa-escalas'),
        clipBehavior: Clip.antiAlias,
        decoration: lfCaixa,
        child: Column(children: [
          for (final (i, x) in lista.indexed) ...[
            if (i > 0) const LfRegra(),
            _LinhaEscala(
              e: x,
              pessoas: _colaboradores(s, x).length,
              selecionada: identical(x, e) || x.id == e.id,
              aoTocar: () => setState(() => _sel = todas.indexWhere((t) => t.id == x.id)),
            ),
          ],
        ]),
      ),
    ]);

    final pessoas = _colaboradores(s, e);
    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 32 + 14),
      const LfTituloGrupo.espaco(),
      LfCartao(
        key: const Key('cartao-painel-escala'),
        titulo: e.nome,
        descricao: '${e.tipo.rotulo} · tolerância ${e.toleranciaMin} min',
        icone: _iconeTipo(e.tipo),
        acao: e.ativa
            ? const LfSelo(texto: 'Ativa', cor: LfCores.okTexto, fundo: LfCores.secundaria50)
            : const LfSelo(texto: 'Inativa'),
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (!e.tipo.cicloUnico)
            Row(children: [
              Expanded(
                child: _Numero(
                  rotulo: 'Carga normal',
                  valor: Fmt.horasMin(e.cargaSemanalMin),
                  legenda: 'por semana',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Numero(
                  rotulo: 'Prevista',
                  valor: Fmt.horasMin(e.previstoSemana),
                  legenda: 'pelos horários',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Numero(
                  rotulo: 'Excedente',
                  valor: Fmt.horasMin(e.excedenteMin),
                  cor: e.excedenteMin > 0 ? LfCores.avisoTexto : LfCores.texto,
                  legenda: e.excedenteMin > 0 ? 'acima da normal' : 'dentro da carga',
                ),
              ),
            ])
          else
            const _Numero(rotulo: 'Carga semanal', valor: 'Por ciclo', legenda: 'Plantão não soma a semana'),
          const SizedBox(height: LfMedidas.e14),
          const LfTituloGrupo('Jornadas da semana'),
          SemanaDaEscala(escala: e),
          const SizedBox(height: 6),
          const LfRegra(),
          LfTituloGrupo('Colaboradores', n: pessoas.length, topo: 12),
          if (pessoas.isEmpty)
            Text('Ninguém usa esta escala.', style: LfTexto.corpo2)
          else
            Row(children: [
              _Pilha(pessoas: pessoas, max: 5),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  pessoas.take(2).map((p) => p.primeiroNome).join(', ') +
                      (pessoas.length > 2 ? ' e mais ${pessoas.length - 2}' : ''),
                  style: LfTexto.rotulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ]),
          if (edita) ...[
            const SizedBox(height: 14),
            Wrap(spacing: 8, runSpacing: 8, children: [
              LfBotao.contorno(
                rotulo: 'Editar horários',
                icone: Icons.edit_outlined,
                pequeno: true,
                aoTocar: () => context.go('/escalas/nova?id=${e.id}'),
              ),
              LfBotao.contorno(
                rotulo: 'Transferir colaboradores',
                icone: Icons.swap_horiz,
                pequeno: true,
                aoTocar: () => lfAviso(context, 'Protótipo: a transferência de colaboradores vem em outra fase'),
              ),
              LfBotao.fantasma(
                rotulo: 'Duplicar',
                icone: Icons.copy_outlined,
                pequeno: true,
                aoTocar: () => lfAviso(context, 'Protótipo: nada foi salvo'),
              ),
              LfBotao.fantasma(
                rotulo: e.ativa ? 'Inativar' : 'Reativar',
                pequeno: true,
                aoTocar: () => lfAviso(context, 'Protótipo: nada foi salvo'),
              ),
            ]),
          ],
        ]),
      ),
      const SizedBox(height: 16),
      const LegendaDaEscala(),
    ]);

    return LfPagina(filhos: [
      const LfCabecalhoTela(
        titulo: 'Escalas e jornada',
        descricao: 'Horários de trabalho e quem trabalha em cada um',
      ),
      const SizedBox(height: LfMedidas.e14),
      LfHeroi(
        cor: LfCores.primaria,
        icone: Icons.view_week_outlined,
        etiqueta: 'Ponto · Escalas',
        titulo: '${Fmt.plural(ativas.length, 'escala ativa', 'escalas ativas')} para $comEscala colaboradores',
        texto: 'Uma escala de plantão (12x36) exige a data de início no cadastro de cada colaborador.',
        acao: edita
            ? LfBotao.claro(rotulo: 'Nova escala', icone: Icons.add, aoTocar: () => context.go('/escalas/nova'))
            : null,
      ),
      const SizedBox(height: LfMedidas.e16),
      LfLayoutLateral(principal: principal, lateral: lateral, larguraLateral: 420),
    ]);
  }
}

class _Numero extends StatelessWidget {
  const _Numero({required this.rotulo, required this.valor, this.cor = LfCores.texto, this.legenda});
  final String rotulo;
  final String valor;
  final Color cor;
  final String? legenda;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: LfCores.superficie2,
          borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
          border: Border.all(color: LfCores.regra),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(rotulo, style: LfTexto.legenda),
          const SizedBox(height: 2),
          Text(valor, style: LfTexto.tituloCartao.copyWith(fontSize: 18, color: cor)),
          if (legenda != null) Text(legenda!, style: LfTexto.legenda),
        ]),
      );
}

class _Pilha extends StatelessWidget {
  const _Pilha({required this.pessoas, this.max = 4});
  final List<Pessoa> pessoas;
  final int max;

  @override
  Widget build(BuildContext context) {
    final v = pessoas.take(max).toList();
    return SizedBox(
      height: 28,
      width: v.isEmpty ? 0 : 28.0 + (v.length - 1) * 20 + (pessoas.length > max ? 34 : 0),
      child: Stack(children: [
        for (final (i, p) in v.indexed)
          Positioned(left: i * 20.0, child: LfAvatar(nome: p.nome, id: p.id, tamanho: 28, anel: true)),
        if (pessoas.length > max)
          Positioned(left: v.length * 20.0 + 8, top: 6, child: Text('+${pessoas.length - max}', style: LfTexto.rotulo)),
      ]),
    );
  }
}

class _LinhaEscala extends StatelessWidget {
  const _LinhaEscala({
    required this.e,
    required this.pessoas,
    required this.selecionada,
    required this.aoTocar,
  });

  final Escala e;
  final int pessoas;
  final bool selecionada;
  final VoidCallback aoTocar;

  Widget get _caixaIcone => Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: e.ativa ? LfCores.primaria50 : LfCores.regra,
          borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
        ),
        child: Icon(_iconeTipo(e.tipo), size: 20, color: e.ativa ? LfCores.primaria : LfCores.texto2),
      );

  Widget get _titulo => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          e.nome,
          style: LfTexto.forte.copyWith(color: e.ativa ? LfCores.texto : LfCores.texto2),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 5),
        Wrap(spacing: 6, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
          LfSelo(texto: e.tipo.rotulo),
          LfPilula(icone: Icons.timer_outlined, texto: 'Tolerância ${e.toleranciaMin} min'),
          if (!e.ativa) const LfSelo(texto: 'Inativa'),
        ]),
      ]);

  /// Faixa intrínseca (mainAxisSize.min). Ciclo: mesmo visual do LfSelo, sem
  /// LayoutBuilder — senão o selo expande e estoura a Row em 375 px.
  Widget get _faixaDias {
    if (e.tipo.cicloUnico) {
      final estilo = LfTexto.rotulo.copyWith(color: LfCores.texto2, fontWeight: FontWeight.w600);
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: LfCores.superficie2,
          borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.autorenew, size: 14, color: LfCores.texto2),
          const SizedBox(width: 4),
          Text('1 dia sim, 1 não', style: estilo),
        ]),
      );
    }
    return Row(mainAxisSize: MainAxisSize.min, children: [
      for (var d = 1; d <= 7; d++)
        Padding(
          padding: const EdgeInsets.only(left: 3),
          child: SizedBox(
            key: ValueKey('escala-dia-$d'),
            width: 22,
            height: 22,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: e.previstoDia(d) > 0 ? LfCores.primaria : LfCores.regra,
                borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta),
              ),
              child: Center(
                child: Text(
                  diasCurtosEscala[d - 1][0],
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: e.previstoDia(d) > 0 ? Colors.white : LfCores.texto2,
                  ),
                ),
              ),
            ),
          ),
        ),
    ]);
  }

  Widget get _pessoas => Text(
        Fmt.plural(pessoas, 'pessoa', 'pessoas'),
        textAlign: TextAlign.right,
        style: LfTexto.rotulo.copyWith(color: LfCores.texto),
      );

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: aoTocar,
        child: Container(
          color: selecionada ? LfCores.primaria50 : null,
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: LayoutBuilder(builder: (context, c) {
            if (c.maxWidth < 560) {
              return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _caixaIcone,
                  const SizedBox(width: 12),
                  Expanded(child: _titulo),
                ]),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.only(left: 49),
                  // Expanded no texto (não Spacer): se dias+rótulo > largura, o texto
                  // elipsa — os 22×22 não encolhem. Spacer estourava a Row em 375.
                  child: Row(children: [
                    _faixaDias,
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        Fmt.plural(pessoas, 'pessoa', 'pessoas'),
                        textAlign: TextAlign.right,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: LfTexto.rotulo.copyWith(color: LfCores.texto),
                      ),
                    ),
                  ]),
                ),
              ]);
            }
            return Row(children: [
              _caixaIcone,
              const SizedBox(width: 12),
              Expanded(child: _titulo),
              const SizedBox(width: 10),
              _faixaDias,
              const SizedBox(width: 14),
              SizedBox(width: 76, child: _pessoas),
            ]);
          }),
        ),
      );
}
