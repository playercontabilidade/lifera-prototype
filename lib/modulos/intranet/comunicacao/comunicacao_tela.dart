import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../core/util/formatos.dart';
import '../../../dados/capa.dart';
import '../../../dados/exemplos.dart';
import '../../../dados/modelos.dart';

/// Mural de comunicados v2 (F3b): abas em linha + grupos por data.
class ComunicacaoTela extends StatefulWidget {
  const ComunicacaoTela({super.key});

  @override
  State<ComunicacaoTela> createState() => _ComunicacaoTelaState();
}

class _ComunicacaoTelaState extends State<ComunicacaoTela> {
  CategoriaComunicado? _aba;
  bool _soNaoLidos = false;

  void _limpar() => setState(() {
        _aba = null;
        _soNaoLidos = false;
      });

  bool _naoLido(SessaoDemo s, Comunicado c) => c.exigeConfirmacao && !s.confirmou(c);

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final todos = s.comunicados;
    final lista = [
      for (final c in todos)
        if ((_aba == null || c.categoria == _aba) && (!_soNaoLidos || _naoLido(s, c))) c,
    ];
    final publica = s.perfil == Perfil.admin || s.perfil == Perfil.rh;

    final hoje = DateTime(Exemplos.hoje.year, Exemplos.hoje.month, Exemplos.hoje.day);
    String grupo(Comunicado c) {
      if (c.fixado) return 'Fixados';
      final d = DateTime(c.publicadoEm.year, c.publicadoEm.month, c.publicadoEm.day);
      final dias = hoje.difference(d).inDays;
      if (dias <= 0) return 'Hoje';
      if (dias < 7) return 'Esta semana';
      return 'Anteriores';
    }

    final grupos = <String, List<Comunicado>>{};
    for (final c in lista) {
      (grupos[grupo(c)] ??= []).add(c);
    }

    return LfPagina(filhos: [
      LfCabecalhoTela(
        titulo: 'Comunicação interna',
        descricao: 'Avisos e notícias da empresa',
        acoes: [
          if (publica)
            LfBotao.contorno(
              rotulo: 'Gerenciar',
              icone: Icons.tune,
              aoTocar: () => context.go('/comunicacao/gerir'),
            ),
          if (publica)
            LfBotao(
              rotulo: 'Novo comunicado',
              icone: Icons.add,
              aoTocar: () => context.go('/comunicacao/novo'),
            ),
        ],
      ),
      const SizedBox(height: LfMedidas.e16),
      LfAbas<CategoriaComunicado?>(
        abas: [
          LfAba(null, 'Todos', contagem: todos.length),
          for (final cat in CategoriaComunicado.values)
            LfAba(cat, cat.rotulo, contagem: todos.where((c) => c.categoria == cat).length),
        ],
        selecionada: _aba,
        aoTrocar: (a) => setState(() => _aba = a),
        direita: _AlternadorNaoLidos(
          contagem: todos.where((c) => _naoLido(s, c)).length,
          ligado: _soNaoLidos,
          aoMudar: (v) => setState(() => _soNaoLidos = v),
        ),
      ),
      const SizedBox(height: LfMedidas.e8),
      if (lista.isEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 24),
          child: LfVazio(
            icone: Icons.mark_email_read_outlined,
            titulo: _soNaoLidos ? 'Você leu tudo' : 'Nenhum comunicado aqui',
            texto: _soNaoLidos
                ? 'Nenhum comunicado esperando sua confirmação.'
                : 'Ainda não há comunicados nesta categoria.',
            acao: LfBotao.contorno(rotulo: 'Ver todos', aoTocar: _limpar),
          ),
        )
      else
        for (final g in grupos.entries) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 18, 2, 8),
            child: Row(children: [
              Text(
                g.key.toUpperCase(),
                style: LfTexto.legenda.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.7),
              ),
              const SizedBox(width: 8),
              Text('${g.value.length}', style: LfTexto.legenda),
            ]),
          ),
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: LfCores.superficie,
              borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
              border: Border.all(color: LfCores.borda),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (var i = 0; i < g.value.length; i++) ...[
                if (i > 0) const Padding(padding: EdgeInsets.only(left: 76), child: LfRegra()),
                _LinhaComunicado(c: g.value[i]),
              ],
            ]),
          ),
        ],
    ]);
  }
}

/// Filtro liga/desliga à direita das abas (mockup `_Alternador`).
class _AlternadorNaoLidos extends StatelessWidget {
  const _AlternadorNaoLidos({
    required this.contagem,
    required this.ligado,
    required this.aoMudar,
  });

  final int contagem;
  final bool ligado;
  final ValueChanged<bool> aoMudar;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () => aoMudar(!ligado),
        borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(height: 24, child: FittedBox(child: Switch(value: ligado, onChanged: aoMudar))),
            const SizedBox(width: 6),
            Text('Só não lidos', style: LfTexto.corpo.copyWith(fontSize: 13.5, fontWeight: FontWeight.w500)),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: contagem > 0 ? LfCores.secundaria50 : LfCores.regra,
                borderRadius: BorderRadius.circular(LfMedidas.cantoEtiqueta),
              ),
              child: Text(
                '$contagem',
                style: LfTexto.legenda.copyWith(
                  fontWeight: FontWeight.w700,
                  color: contagem > 0 ? LfCores.secundariaTexto : LfCores.texto2,
                ),
              ),
            ),
          ]),
        ),
      );
}

class _LinhaComunicado extends StatefulWidget {
  const _LinhaComunicado({required this.c});
  final Comunicado c;

  @override
  State<_LinhaComunicado> createState() => _LinhaComunicadoState();
}

class _LinhaComunicadoState extends State<_LinhaComunicado> {
  bool _sobre = false;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final c = widget.c;
    final (cor, icone) = lfCapaDe(c.categoria);
    final autor = s.pessoa(c.autorId);
    final falta = c.exigeConfirmacao && !s.confirmou(c);
    final estreito = MediaQuery.sizeOf(context).width < LfMedidas.pontoCelular;
    final dur = MediaQuery.of(context).disableAnimations ? Duration.zero : const Duration(milliseconds: 120);

    final estado = c.exigeConfirmacao
        ? (falta
            ? const LfEtiqueta(rotulo: 'Confirme a leitura', destaque: true)
            : const LfStatus(rotulo: 'Lida', tom: LfTom.ok))
        : null;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _sobre = true),
      onExit: (_) => setState(() => _sobre = false),
      child: GestureDetector(
        onTap: () => context.go('/comunicacao/${c.id}'),
        child: AnimatedContainer(
          duration: dur,
          color: _sobre ? LfCores.superficie2 : LfCores.superficie,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: cor, borderRadius: BorderRadius.circular(LfMedidas.cantoKpi)),
              child: Icon(icone, size: 22, color: Colors.white),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                  if (falta) ...[
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(color: LfCores.primaria, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (c.fixado) ...[
                    const Icon(Icons.push_pin_outlined, size: 14, color: LfCores.texto2),
                    const SizedBox(width: 4),
                  ],
                  Expanded(
                    child: Text(
                      c.titulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: LfTexto.forte.copyWith(
                        fontSize: 15,
                        fontWeight: falta ? FontWeight.w700 : FontWeight.w600,
                      ),
                    ),
                  ),
                  if (!estreito && estado != null) ...[const SizedBox(width: 12), estado],
                ]),
                const SizedBox(height: 3),
                Text(
                  c.resumo,
                  maxLines: estreito ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: LfTexto.corpo2,
                ),
                const SizedBox(height: 8),
                Wrap(spacing: 6, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  Text(
                    '${autor?.nome ?? 'RH'}  ·  ${c.categoria.rotulo}  ·  ${Fmt.quando(c.publicadoEm)}  ·  ${c.publico.rotulo}',
                    style: LfTexto.rotulo,
                  ),
                  if (estreito && estado != null) estado,
                ]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
