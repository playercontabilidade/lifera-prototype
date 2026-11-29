import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../dados/exemplos.dart';
import '../../../dados/modelos.dart';

/// Diretório v2 (F9): abas por departamento, lista por letra e painel lateral ≥ 1100 px.
class DiretorioTela extends StatefulWidget {
  const DiretorioTela({super.key});

  @override
  State<DiretorioTela> createState() => _DiretorioTelaState();
}

class _DiretorioTelaState extends State<DiretorioTela> {
  String? _dep;
  String _busca = '';
  String? _escolhida;

  BoxDecoration get _caixa => BoxDecoration(
        color: LfCores.superficie,
        borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
        border: Border.all(color: LfCores.borda),
      );

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final deps = Exemplos.departamentos(s.empresa);
    final t = _busca.trim().toLowerCase();
    final lista = [
      for (final p in s.pessoas)
        if ((_dep == null || p.departamento == _dep) &&
            (t.isEmpty || '${p.nome} ${p.cargo} ${p.ramal}'.toLowerCase().contains(t)))
          p,
    ]..sort((a, b) => a.nome.compareTo(b.nome));
    final porLetra = <String, List<Pessoa>>{};
    for (final p in lista) {
      (porLetra[p.nome[0]] ??= []).add(p);
    }
    final escolhida = s.pessoa(_escolhida ?? '') ?? (lista.isEmpty ? null : lista.first);
    final largo = MediaQuery.sizeOf(context).width >= 1100;

    final listaW = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (lista.isEmpty)
        const LfCartao(
          filho: LfVazio(
            icone: Icons.person_search_outlined,
            titulo: 'Ninguém encontrado',
            texto: 'Tente outro nome, cargo ou ramal.',
          ),
        )
      else
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: _caixa,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (final e in porLetra.entries) ...[
              Container(
                color: LfCores.superficie2,
                padding: const EdgeInsets.fromLTRB(16, 5, 16, 5),
                child: Text(
                  e.key,
                  style: LfTexto.legenda.copyWith(fontWeight: FontWeight.w700, color: LfCores.primaria),
                ),
              ),
              for (final (j, p) in e.value.indexed) ...[
                if (j > 0) const Padding(padding: EdgeInsets.only(left: 64), child: LfRegra()),
                _LinhaPessoa(
                  p: p,
                  ativa: largo && escolhida?.id == p.id,
                  aoTocar: () {
                    if (largo) {
                      setState(() => _escolhida = p.id);
                    } else {
                      context.go('/diretorio/${p.id}');
                    }
                  },
                ),
              ],
            ],
          ]),
        ),
    ]);

    return LfPagina(filhos: [
      LfCabecalhoTela(
        titulo: 'Diretório',
        descricao: '${s.pessoas.length} pessoas · encontre e fale com qualquer colega',
      ),
      const SizedBox(height: LfMedidas.e14),
      LfAbas<String?>(
        abas: [
          LfAba(null, 'Todos', contagem: s.pessoas.length),
          for (final d in deps) LfAba(d, d, contagem: s.pessoas.where((p) => p.departamento == d).length),
        ],
        selecionada: _dep,
        aoTrocar: (v) => setState(() => _dep = v),
        direita: LfBusca(
          dica: 'Nome, cargo ou ramal',
          largura: 260,
          compacta: true,
          aoMudar: (v) => setState(() => _busca = v),
        ),
      ),
      const SizedBox(height: LfMedidas.e16),
      if (largo && escolhida != null)
        LfLayoutLateral(principal: listaW, lateral: _PainelPessoa(p: escolhida), larguraLateral: 380)
      else
        listaW,
    ]);
  }
}

class _LinhaPessoa extends StatefulWidget {
  const _LinhaPessoa({required this.p, required this.ativa, required this.aoTocar});
  final Pessoa p;
  final bool ativa;
  final VoidCallback aoTocar;

  @override
  State<_LinhaPessoa> createState() => _LinhaPessoaState();
}

class _LinhaPessoaState extends State<_LinhaPessoa> {
  bool _sobre = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    final gestao = context.sessao.perfil != Perfil.colaborador;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _sobre = true),
      onExit: (_) => setState(() => _sobre = false),
      child: GestureDetector(
        onTap: widget.aoTocar,
        child: Container(
          decoration: BoxDecoration(
            color: widget.ativa ? LfCores.primaria50 : (_sobre ? LfCores.superficie2 : LfCores.superficie),
            border: Border(
              left: BorderSide(color: widget.ativa ? LfCores.primaria : Colors.transparent, width: 3),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(13, 10, 16, 10),
          child: Row(children: [
            LfAvatar(id: p.id, nome: p.nome, tamanho: 38),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.nome, style: LfTexto.forte),
                Text('${p.cargo} · ${p.departamento}', style: LfTexto.rotulo, overflow: TextOverflow.ellipsis),
              ]),
            ),
            const SizedBox(width: 8),
            Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.call_outlined, size: 14, color: LfCores.texto2),
              const SizedBox(width: 4),
              Text(
                p.ramal,
                style: LfTexto.rotulo.copyWith(
                  color: LfCores.texto,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ]),
            if (gestao) ...[
              const SizedBox(width: 16),
              SizedBox(
                width: 92,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: LfStatus(rotulo: p.situacao.rotulo, tom: p.situacao.tom),
                ),
              ),
            ],
          ]),
        ),
      ),
    );
  }
}

class _PainelPessoa extends StatelessWidget {
  const _PainelPessoa({required this.p});
  final Pessoa p;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final gestor = p.gestorId == null ? null : s.pessoa(p.gestorId!);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: LfCores.superficie,
        borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
        border: Border.all(color: LfCores.borda),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(height: 64, color: LfCores.primaria),
        Stack(clipBehavior: Clip.none, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 44, 16, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.nome, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: LfCores.texto)),
              Text('${p.cargo} · ${p.departamento}', style: LfTexto.corpo2),
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: [
                LfPilula(icone: Icons.place_outlined, texto: p.unidade),
                LfPilula(icone: Icons.schedule_outlined, texto: p.turno),
              ]),
            ]),
          ),
          Positioned(
            left: 12,
            top: -36,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(color: LfCores.superficie, shape: BoxShape.circle),
              child: LfAvatar(id: p.id, nome: p.nome, tamanho: 68),
            ),
          ),
        ]),
        const LfRegra(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
          child: Column(children: [
            LfLinhaDado(icone: Icons.mail_outline, rotulo: 'E-mail', valor: p.email, copiar: p.email),
            const LfRegra(),
            LfLinhaDado(icone: Icons.call_outlined, rotulo: 'Ramal', valor: p.ramal, copiar: p.ramal),
            if (gestor != null) ...[
              const LfRegra(),
              LfLinhaDado(icone: Icons.supervisor_account_outlined, rotulo: 'Responde a', valor: gestor.nome),
            ],
          ]),
        ),
        const LfRegra(),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Expanded(
              child: LfBotao(
                rotulo: 'Enviar e-mail',
                icone: Icons.mail_outline,
                expandir: true,
                aoTocar: () => lfAviso(context, 'Abrindo e-mail para ${p.email}'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: LfBotao.contorno(
                rotulo: 'Ficha completa',
                icone: Icons.open_in_full,
                expandir: true,
                aoTocar: () => context.go('/diretorio/${p.id}'),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}
