import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../core/util/formatos.dart';
import '../../../dados/exemplos.dart';
import '../../../dados/modelos.dart';

/// Intranet V2 · Publicações (`/publicacoes`): programadas, publicadas, rascunhos e
/// aniversários automáticos. RH e Admin publicam para qualquer público; Gestor, só para a equipe.
class PublicacoesTela extends StatefulWidget {
  const PublicacoesTela({super.key, this.abaInicial = 'programadas'});

  final String abaInicial;

  @override
  State<PublicacoesTela> createState() => _PublicacoesTelaState();
}

class _PublicacoesTelaState extends State<PublicacoesTela> {
  late String _aba = widget.abaInicial;
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    bool bate(PublicacaoProgramada p) => _busca.isEmpty || Fmt.semAcento(p.titulo).contains(Fmt.semAcento(_busca));
    final todas = [for (final p in s.publicacoesProgramadas) if (bate(p)) p];
    final prog = [for (final p in todas) if (p.status == StatusPublicacao.programada) p]..sort((a, b) => a.quando!.compareTo(b.quando!));
    final publ = [for (final p in todas) if (p.status == StatusPublicacao.publicada) p]..sort((a, b) => b.quando!.compareTo(a.quando!));
    final rasc = [for (final p in todas) if (p.status == StatusPublicacao.rascunho) p];
    final gestao = s.perfil == Perfil.admin || s.perfil == Perfil.rh;
    final anivs = s.proximosAniversarios;

    final principal = switch (_aba) {
      'publicadas' => _Lista(pubs: publ, vazio: 'Nada publicado ainda.'),
      'rascunhos' => _Lista(pubs: rasc, vazio: 'Nenhum rascunho.'),
      'automaticas' => _Automaticas(anivs: anivs),
      _ => _Lista(pubs: prog, vazio: 'Nenhuma publicação programada.'),
    };

    return LfPagina(filhos: [
      LfCabecalhoTela(
        titulo: 'Publicações',
        descricao: 'Programe o que vai para o mural e para o mural de notícias do Início',
        acoes: [LfBotao(rotulo: 'Nova publicação', icone: Icons.add, aoTocar: () => context.go('/publicacoes/nova'))],
      ),
      const SizedBox(height: LfMedidas.e14),
      LfAbas<String>(
        abas: [
          LfAba('programadas', 'Programadas', contagem: prog.length),
          LfAba('publicadas', 'Publicadas', contagem: publ.length),
          LfAba('rascunhos', 'Rascunhos', contagem: rasc.length),
          // Parabéns automáticos são da gestão de RH e Admin.
          if (gestao) LfAba('automaticas', 'Aniversários automáticos', contagem: anivs.length),
        ],
        selecionada: _aba,
        aoTrocar: (v) => setState(() => _aba = v),
        direita: LfBusca(dica: 'Buscar publicação', largura: 220, compacta: true, aoMudar: (v) => setState(() => _busca = v)),
      ),
      const SizedBox(height: LfMedidas.e16),
      LfLayoutLateral(
        principal: principal,
        lateral: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const LfTituloGrupo.espaco(),
          _Agenda14(pubs: prog, anivs: gestao && s.configAniversarios.ligado ? [for (final p in anivs) if (!s.pulouAniversario(p.id)) p] : const []),
          const SizedBox(height: 16),
          const _QuemPublica(),
        ]),
        larguraLateral: 380,
      ),
    ]);
  }
}

/// Grupo de uma publicação na lista (Hoje, Amanhã, Esta semana, Mais adiante, Já publicadas, Rascunhos).
String grupoDaPublicacao(PublicacaoProgramada p) {
  if (p.status == StatusPublicacao.rascunho || p.quando == null) return 'Rascunhos';
  final h = Exemplos.hoje;
  final q = p.quando!;
  final dias = DateTime(q.year, q.month, q.day).difference(DateTime(h.year, h.month, h.day)).inDays;
  if (p.status == StatusPublicacao.publicada) return dias == 0 ? 'Hoje' : 'Já publicadas';
  return dias <= 0
      ? 'Hoje'
      : dias == 1
          ? 'Amanhã'
          : dias < 7
              ? 'Esta semana'
              : 'Mais adiante';
}

class _Lista extends StatelessWidget {
  const _Lista({required this.pubs, required this.vazio});
  final List<PublicacaoProgramada> pubs;
  final String vazio;

  @override
  Widget build(BuildContext context) {
    if (pubs.isEmpty) return LfCartao(filho: LfVazio(icone: Icons.event_note_outlined, titulo: vazio, texto: 'Use "Nova publicação" para começar.'));
    final grupos = <String, List<PublicacaoProgramada>>{};
    for (final p in pubs) {
      (grupos[grupoDaPublicacao(p)] ??= []).add(p);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final (i, e) in grupos.entries.indexed) ...[
        LfTituloGrupo(e.key, n: e.value.length, topo: i == 0 ? 0 : 14),
        LfCartao(
          key: ValueKey('grupo-${e.key}'),
          semPadding: true,
          filho: Column(children: [
            for (final (j, p) in e.value.indexed) ...[
              if (j > 0) const Padding(padding: EdgeInsets.only(left: 72), child: LfRegra()),
              _LinhaPub(p: p),
            ],
          ]),
        ),
      ],
    ]);
  }
}

class _LinhaPub extends StatelessWidget {
  const _LinhaPub({required this.p});
  final PublicacaoProgramada p;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final programada = p.status == StatusPublicacao.programada;
    final alcance = s.pessoas.where(p.publico.inclui).length;
    final q = p.quando;
    final selo = switch (p.status) {
      StatusPublicacao.programada => const LfSelo(icone: Icons.schedule, texto: 'Programada', cor: LfCores.primaria, fundo: LfCores.primaria50),
      StatusPublicacao.publicada => const LfSelo(icone: Icons.check, texto: 'Publicada', cor: LfCores.okTexto, fundo: LfCores.secundaria50),
      StatusPublicacao.rascunho => const LfSelo(icone: Icons.edit_note, texto: 'Rascunho'),
      StatusPublicacao.arquivada => const LfSelo(texto: 'Arquivada'),
    };
    final acoes = Row(mainAxisSize: MainAxisSize.min, children: [
      LfBotaoIcone(icone: Icons.edit_outlined, dica: 'Editar', aoTocar: () => context.go('/publicacoes/${p.id}')),
      if (programada)
        LfBotaoIcone(
          icone: Icons.send_outlined,
          dica: 'Publicar agora',
          aoTocar: () {
            s.publicarAgoraId(p.id);
            lfAviso(context, 'Publicado agora');
          },
        ),
      if (programada)
        LfBotaoIcone(
          icone: Icons.event_busy_outlined,
          dica: 'Cancelar programação',
          aoTocar: () {
            s.cancelarProgramacao(p.id);
            lfAviso(context, 'Programação cancelada: voltou para Rascunhos');
          },
        ),
      if (p.status == StatusPublicacao.publicada && p.noMural)
        LfBotaoIcone(
          icone: Icons.visibility_off_outlined,
          dica: 'Tirar do mural',
          aoTocar: () {
            s.tirarDoMural(p.id);
            lfAviso(context, 'Tirada do mural de notícias');
          },
        ),
    ]);
    return Padding(
      key: ValueKey('pub-${p.id}'),
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      child: LayoutBuilder(builder: (context, c) {
        final capa = Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: p.tipo.cor, borderRadius: BorderRadius.circular(LfMedidas.cantoKpi)),
          child: Icon(p.tipo.icone, color: LfCores.superficie, size: 22),
        );
        final textos = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(p.titulo, style: LfTexto.forte, maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          Wrap(spacing: 6, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
            if (q != null)
              LfPilula(icone: programada ? Icons.schedule_send_outlined : Icons.check_circle_outline, texto: '${Fmt.diaMes(q)} às ${Fmt.hora(q)}'),
            LfPilula(icone: Icons.groups_outlined, texto: '${p.publico.rotulo} · $alcance'),
            if (p.noMural) const LfSelo(icone: Icons.view_carousel_outlined, texto: 'Mural de notícias', cor: LfCores.primaria, fundo: LfCores.primaria50),
            Text('· ${p.tipo.rotulo} · ${s.pessoa(p.autorId)?.nome ?? '—'}', style: LfTexto.rotulo),
          ]),
        ]);
        final vistos = p.status == StatusPublicacao.publicada ? Text('vista por ${p.vistos} de $alcance', style: LfTexto.rotulo) : null;
        if (c.maxWidth < 640) {
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [capa, const SizedBox(width: 14), Expanded(child: textos)]),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 58),
              child: Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                selo,
                ?vistos,
                acoes,
              ]),
            ),
          ]);
        }
        return Row(children: [
          capa,
          const SizedBox(width: 14),
          Expanded(child: textos),
          const SizedBox(width: 12),
          if (vistos != null) ...[vistos, const SizedBox(width: 12)],
          selo,
          const SizedBox(width: 4),
          acoes,
        ]);
      }),
    );
  }
}

// ---------------------------------------------------------------- aniversários automáticos
class _Automaticas extends StatelessWidget {
  const _Automaticas({required this.anivs});
  final List<Pessoa> anivs;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final cfg = s.configAniversarios;
    final h = Exemplos.hoje;
    const frases = [
      'Feliz aniversário! Que seu novo ano seja incrível.',
      'Parabéns pelo seu dia! Obrigado por fazer parte do time.',
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LfCartao(
        titulo: 'Parabéns automáticos',
        descricao: 'O Lifera publica sozinho no dia do aniversário, com a foto do colaborador',
        icone: Icons.cake_outlined,
        acao: Switch(
          key: const ValueKey('aniv-ligado'),
          value: cfg.ligado,
          onChanged: (v) => s.alterarConfigAniversarios(cfg.copiaCom(ligado: v)),
        ),
        filho: Wrap(spacing: 24, runSpacing: 12, children: [
          SizedBox(
            width: 140,
            child: LfSelecao<String>(
              rotulo: 'Horário',
              largura: double.infinity,
              valor: cfg.hora,
              opcoes: const ['07:00', '08:00', '09:00', '12:00'],
              rotuloDe: (x) => x,
              aoMudar: (v) => s.alterarConfigAniversarios(cfg.copiaCom(hora: v)),
            ),
          ),
          SizedBox(
            width: 220,
            child: LfSelecao<String>(
              rotulo: 'Quem vê',
              largura: double.infinity,
              valor: cfg.publico,
              opcoes: const ['Toda a empresa', 'Só o departamento', 'Só a unidade'],
              rotuloDe: (x) => x,
              aoMudar: (v) => s.alterarConfigAniversarios(cfg.copiaCom(publico: v)),
            ),
          ),
          SizedBox(
            width: 300,
            child: LfSelecao<String>(
              rotulo: 'Mensagem (frase pronta)',
              largura: double.infinity,
              valor: frases.contains(cfg.frase) ? cfg.frase : frases.first,
              opcoes: frases,
              rotuloDe: (x) => x,
              aoMudar: (v) => s.alterarConfigAniversarios(cfg.copiaCom(frase: v)),
            ),
          ),
          SizedBox(
            width: 260,
            child: Padding(
              padding: const EdgeInsets.only(top: 20),
              child: Row(children: [
                Switch(value: cfg.noMural, onChanged: (v) => s.alterarConfigAniversarios(cfg.copiaCom(noMural: v))),
                const SizedBox(width: 6),
                Expanded(child: Text('Destacar no mural de notícias', style: LfTexto.corpo)),
              ]),
            ),
          ),
        ]),
      ),
      const LfTituloGrupo('Próximos parabéns', topo: 16),
      if (anivs.isEmpty)
        const LfCartao(filho: LfVazio(icone: Icons.cake_outlined, titulo: 'Ninguém faz aniversário até o fim do mês', texto: 'Os próximos aparecem aqui.'))
      else
        LfCartao(
          semPadding: true,
          filho: Column(children: [
            for (final (i, p) in anivs.indexed) ...[
              if (i > 0) const Padding(padding: EdgeInsets.only(left: 76), child: LfRegra()),
              _LinhaAniversario(pessoa: p, hoje: p.nascimento.day == h.day),
            ],
          ]),
        ),
      const SizedBox(height: 8),
      Text(
        'Colaborador sem foto no perfil: o post usa as iniciais. Quem pediu para não ter aniversário divulgado fica de fora (Ficha › Privacidade).',
        style: LfTexto.legenda,
      ),
    ]);
  }
}

/// Selo do parabéns automático de uma pessoa (aba Automáticas e Aniversariantes).
Widget seloParabensAutomatico(SessaoDemo s, Pessoa p) {
  final h = Exemplos.hoje;
  final cfg = s.configAniversarios;
  if (s.escondeAniversario(p.id)) return const LfSelo(key: ValueKey('selo-escondido'), texto: 'Escondeu o aniversário');
  if (!cfg.ligado || s.pulouAniversario(p.id)) return const LfSelo(key: ValueKey('selo-nao-publicar'), texto: 'Não publicar');
  if (p.nascimento.month == h.month && p.nascimento.day == h.day) {
    return LfSelo(icone: Icons.check, texto: 'Publicado ${cfg.hora}', cor: LfCores.okTexto, fundo: LfCores.secundaria50);
  }
  return LfSelo(
    icone: Icons.schedule,
    texto: 'Programado ${Fmt.diaMes(DateTime(h.year, p.nascimento.month, p.nascimento.day))} ${cfg.hora}',
    cor: LfCores.primaria,
    fundo: LfCores.primaria50,
  );
}

class _LinhaAniversario extends StatelessWidget {
  const _LinhaAniversario({required this.pessoa, required this.hoje});
  final Pessoa pessoa;
  final bool hoje;

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final p = pessoa;
    final h = Exemplos.hoje;
    final pulado = s.pulouAniversario(p.id);
    final apagado = pulado || !s.configAniversarios.ligado;
    final botoes = Row(mainAxisSize: MainAxisSize.min, children: [
      LfBotao.fantasma(rotulo: 'Editar', pequeno: true, aoTocar: () => lfAviso(context, 'Protótipo: a mensagem usa a frase pronta escolhida acima')),
      LfBotao.fantasma(rotulo: pulado ? 'Publicar' : 'Pular', pequeno: true, aoTocar: () => s.pularAniversario(p.id)),
    ]);
    return Padding(
      key: ValueKey('aniv-${p.id}'),
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      child: Opacity(
        opacity: apagado ? 0.5 : 1,
        child: LayoutBuilder(builder: (context, c) {
          final pessoa = Row(children: [
            LfBlocoData(data: DateTime(h.year, p.nascimento.month, p.nascimento.day), ativo: hoje),
            const SizedBox(width: 12),
            LfAvatar(nome: p.nome, tamanho: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Parabéns, ${p.primeiroNome}!', style: LfTexto.forte),
                Text('${p.cargo} · ${p.departamento} · foto do perfil', style: LfTexto.rotulo, overflow: TextOverflow.ellipsis),
              ]),
            ),
          ]);
          if (c.maxWidth < 640) {
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              pessoa,
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [seloParabensAutomatico(s, p), botoes]),
            ]);
          }
          return Row(children: [Expanded(child: pessoa), seloParabensAutomatico(s, p), const SizedBox(width: 8), botoes]);
        }),
      ),
    );
  }
}

// ---------------------------------------------------------------- lateral
class _Agenda14 extends StatelessWidget {
  const _Agenda14({required this.pubs, required this.anivs});
  final List<PublicacaoProgramada> pubs;
  final List<Pessoa> anivs;

  @override
  Widget build(BuildContext context) {
    final h = Exemplos.hoje;
    final dias = [for (var i = 0; i < 14; i++) DateTime(h.year, h.month, h.day + i)];
    int n(DateTime d) =>
        pubs.where((p) => p.quando != null && p.quando!.year == d.year && p.quando!.month == d.month && p.quando!.day == d.day).length +
        anivs.where((p) => p.nascimento.month == d.month && p.nascimento.day == d.day).length;
    return LfCartao(
      titulo: 'Próximos 14 dias',
      descricao: 'Quantas publicações saem em cada dia',
      icone: Icons.calendar_month_outlined,
      filho: Wrap(spacing: 6, runSpacing: 6, children: [
        for (final d in dias)
          Container(
            width: 44,
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: n(d) > 0 ? LfCores.primaria50 : LfCores.superficie2,
              borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
              border: Border.all(color: d.day == h.day ? LfCores.primaria : LfCores.regra),
            ),
            child: Column(children: [
              Text('${d.day}', style: LfTexto.forte.copyWith(fontSize: 13)),
              Text(
                n(d) == 0 ? '–' : '${n(d)}',
                style: LfTexto.legenda.copyWith(color: n(d) > 0 ? LfCores.primaria : LfCores.textoFraco, fontWeight: FontWeight.w700),
              ),
            ]),
          ),
      ]),
    );
  }
}

class _QuemPublica extends StatelessWidget {
  const _QuemPublica();

  @override
  Widget build(BuildContext context) {
    // V10: quem posta no mural do Início vem de Administração › Intranet › Mural de notícias.
    final q = context.sessao.configIntranet.quemPublica;
    final colab = q == 'Todos os colaboradores' ? 'Posts, fotos, enquetes e reconhecimento no Início' : 'Não posta no mural do Início';
    final gestor = q == 'Só RH' ? 'Programa só para a própria equipe; não posta no Início' : 'Programa só para a própria equipe';
    return LfCartao(
      titulo: 'Quem pode publicar',
      descricao: 'Muda em Administração › Intranet',
      icone: Icons.admin_panel_settings_outlined,
      filho: Column(children: [
        const LfLinhaDado(icone: Icons.verified_user_outlined, rotulo: 'RH e Administrador', valor: 'Qualquer público, mural de notícias'),
        const LfRegra(),
        LfLinhaDado(icone: Icons.supervisor_account_outlined, rotulo: 'Gestor', valor: gestor),
        const LfRegra(),
        LfLinhaDado(icone: Icons.person_outline, rotulo: 'Colaborador', valor: colab),
      ]),
    );
  }
}
