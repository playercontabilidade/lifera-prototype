import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../core/util/formatos.dart';
import '../../../dados/exemplos.dart';
import '../../../dados/modelos.dart';
import 'agenda_pecas.dart';

/// Evento aberto: convidados, presença e ações (V5).
class EventoPainelTela extends StatefulWidget {
  const EventoPainelTela({super.key, required this.id});
  final String id;

  @override
  State<EventoPainelTela> createState() => _EventoPainelTelaState();
}

class _EventoPainelTelaState extends State<EventoPainelTela> {
  StatusConvite? _filtro;

  String _rot(StatusConvite r) => switch (r) {
        StatusConvite.vai => 'Vai',
        StatusConvite.talvez => 'Talvez',
        StatusConvite.naoVai => 'Não vai',
        StatusConvite.convidado => 'Sem resposta',
      };

  LfTom _tom(StatusConvite r) => switch (r) {
        StatusConvite.vai => LfTom.ok,
        StatusConvite.talvez => LfTom.aviso,
        StatusConvite.naoVai => LfTom.erro,
        StatusConvite.convidado => LfTom.neutro,
      };

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    final gestao = s.perfil == Perfil.rh || s.perfil == Perfil.admin;
    final e = s.evento(widget.id);
    if (e == null) {
      return LfPagina(filhos: [
        LfVazio(
          titulo: 'Evento não encontrado',
          icone: Icons.event_busy_outlined,
          acao: LfBotao.contorno(rotulo: 'Voltar', aoTocar: () => context.go('/agenda')),
        ),
      ]);
    }

    final convites = s.convitesDo(e.id);
    final minha = s.minhaResposta(e.id);
    int conta(StatusConvite r) => convites.where((c) {
          final st = c.pessoaId == s.eu.id && minha != null ? minha : c.status;
          return st == r;
        }).length;
    final lista = [
      for (final c in convites)
        if (_filtro == null || (c.pessoaId == s.eu.id && minha != null ? minha : c.status) == _filtro) c,
    ];
    final organizador = e.organizadorId == null ? null : s.pessoa(e.organizadorId!);
    final quando = e.diaInteiro
        ? 'Dia inteiro'
        : '${Fmt.quando(e.data)} · ${agendaHh(e.inicio)} às ${agendaHh(e.fim)}';

    final principal = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (!gestao && e.pedeConfirmacao) ...[
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: LfCores.primaria50, borderRadius: BorderRadius.circular(LfMedidas.cantoKpi)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Você vai?', style: LfTexto.forte),
            const SizedBox(height: 2),
            Text('O organizador vê a sua resposta.', style: LfTexto.rotulo),
            const SizedBox(height: 10),
            Wrap(spacing: 8, children: [
              for (final r in [StatusConvite.vai, StatusConvite.talvez, StatusConvite.naoVai])
                LfFiltroChip(
                  rotulo: switch (r) {
                    StatusConvite.vai => 'Vou',
                    StatusConvite.talvez => 'Talvez',
                    _ => 'Não vou',
                  },
                  ativo: minha == r,
                  aoTocar: () {
                    s.responderConvite(e.id, r);
                    setState(() {});
                  },
                ),
            ]),
          ]),
        ),
        const SizedBox(height: 16),
      ],
      LfCartao(
        titulo: 'Convidados',
        descricao: 'Quem já respondeu',
        icone: Icons.groups_outlined,
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Wrap(spacing: 8, runSpacing: 8, children: [
            LfFiltroChip(rotulo: 'Todos', ativo: _filtro == null, contagem: convites.length, aoTocar: () => setState(() => _filtro = null)),
            for (final r in StatusConvite.values)
              LfFiltroChip(rotulo: _rot(r), ativo: _filtro == r, contagem: conta(r), aoTocar: () => setState(() => _filtro = r)),
          ]),
          const SizedBox(height: 10),
          if (lista.isEmpty) Text('Ninguém neste filtro.', style: LfTexto.rotulo),
          for (final (i, c) in lista.indexed) ...[
            if (i > 0) const LfRegra(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(children: [
                LfAvatar(nome: s.pessoa(c.pessoaId)?.nome ?? '?', tamanho: 32),
                const SizedBox(width: 10),
                Expanded(child: Text(s.pessoa(c.pessoaId)?.nome ?? c.pessoaId, style: LfTexto.corpo2)),
                if (gestao)
                  InkWell(
                    onTap: () {
                      s.marcarPresenca(e.id, c.pessoaId, !s.presenteEm(e.id, c.pessoaId));
                      setState(() {});
                    },
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(
                        s.presenteEm(e.id, c.pessoaId) ? Icons.check_box : Icons.check_box_outline_blank,
                        size: 20,
                        color: LfCores.primaria,
                      ),
                      const SizedBox(width: 4),
                      Text('Presente', style: LfTexto.legenda),
                      const SizedBox(width: 14),
                    ]),
                  ),
                LfStatus(
                  rotulo: _rot(c.pessoaId == s.eu.id && minha != null ? minha : c.status),
                  tom: _tom(c.pessoaId == s.eu.id && minha != null ? minha : c.status),
                ),
              ]),
            ),
          ],
        ]),
      ),
    ]);

    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LfCartao(
        titulo: 'Detalhes',
        icone: Icons.event_outlined,
        filho: Column(children: [
          LfLinhaDado(icone: Icons.schedule, rotulo: 'Quando', valor: quando),
          const LfRegra(),
          LfLinhaDado(icone: Icons.meeting_room_outlined, rotulo: 'Onde', valor: e.local),
          const LfRegra(),
          LfLinhaDado(icone: Icons.person_outline, rotulo: 'Organizador', valor: organizador?.nome ?? '—'),
          const LfRegra(),
          LfLinhaDado(icone: Icons.notifications_outlined, rotulo: 'Lembrete', valor: e.lembrete),
        ]),
      ),
      const SizedBox(height: 16),
      if (gestao)
        LfCartao(
          titulo: 'Ações do evento',
          descricao: 'Só para a gestão',
          icone: Icons.tune,
          destaque: LfCores.aviso,
          filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            LfBotao.contorno(
              rotulo: 'Editar evento',
              icone: Icons.edit_outlined,
              expandir: true,
              aoTocar: () => _editar(context, e),
            ),
            const SizedBox(height: 8),
            LfBotao.contorno(
              rotulo: 'Lembrar quem não respondeu',
              icone: Icons.notifications_active_outlined,
              expandir: true,
              aoTocar: () {
                final n = s.lembrarConvidados(e.id);
                lfAviso(context, n == 0 ? 'Todos já responderam' : Fmt.plural(n, 'pessoa lembrada', 'pessoas lembradas'), ok: n > 0);
              },
            ),
            const SizedBox(height: 8),
            LfBotao.contorno(
              rotulo: 'Criar álbum na Galeria',
              icone: Icons.add_photo_alternate_outlined,
              expandir: true,
              aoTocar: () {
                s.criarAlbum(titulo: e.titulo, categoria: 'Eventos', eventoId: e.id, rascunho: true);
                lfAviso(context, 'Álbum criado');
              },
            ),
            const SizedBox(height: 8),
            LfBotao(
              rotulo: 'Cancelar evento',
              icone: Icons.event_busy_outlined,
              variante: LfBotaoVariante.perigo,
              expandir: true,
              aoTocar: () => _cancelar(context, e, convites.length),
            ),
          ]),
        )
      else
        Text('Se o evento mudar ou for cancelado, você recebe um aviso.', style: LfTexto.legenda),
    ]);

    final h = Exemplos.hoje;
    final hoje = e.data.year == h.year && e.data.month == h.month && e.data.day == h.day;

    return LfPagina(filhos: [
      AgendaTrilha(folha: e.titulo, voltar: () => context.go('/agenda')),
      const SizedBox(height: 10),
      LfHeroi(
        cor: e.cor,
        icone: Icons.event_outlined,
        etiqueta: hoje ? 'Hoje · ${e.hora}' : '${Fmt.diaMes(e.data)} · ${e.hora}',
        titulo: e.titulo,
        texto: '${e.local} · ${convites.length} convidados · ${conta(StatusConvite.vai)} confirmaram',
        inicio: LfBlocoData(data: e.data, ativo: true),
      ),
      const SizedBox(height: LfMedidas.e16),
      LfLayoutLateral(principal: principal, lateral: lateral, larguraLateral: 380),
    ]);
  }

  void _editar(BuildContext context, Evento e) {
    final s = context.sessao;
    final titulo = TextEditingController(text: e.titulo);
    final local = TextEditingController(text: e.local);
    final desc = TextEditingController(text: e.descricao);
    final chave = GlobalKey<FormState>();
    var lembrete = e.lembrete;
    const opcoes = ['Sem lembrete', '1 hora antes', '1 dia antes', '1 hora e 1 dia antes'];
    lfAbrirModal<void>(
      context,
      titulo: 'Editar evento',
      subtitulo: 'Quem foi convidado recebe um aviso da mudança.',
      rotuloAcao: 'Salvar',
      formulario: true,
      validar: () => chave.currentState?.validate() ?? false,
      corpo: StatefulBuilder(
        builder: (context, setState) => Form(
          key: chave,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            LfCampo(
              rotulo: 'Título',
              obrigatorio: true,
              controlador: titulo,
              validador: (v) => (v ?? '').trim().length < 3 ? 'Use ao menos 3 letras' : null,
            ),
            const SizedBox(height: 12),
            if (e.salaIdx == null) ...[
              LfCampo(rotulo: 'Onde', controlador: local),
              const SizedBox(height: 12),
            ] else ...[
              Text('Sala: ${e.local}. Para trocar de sala, cancele e crie de novo.', style: LfTexto.legenda),
              const SizedBox(height: 12),
            ],
            LfCampo(rotulo: 'Descrição', linhas: 3, controlador: desc),
            const SizedBox(height: 12),
            LfSelecao<String>(rotulo: 'Lembrete', valor: lembrete, opcoes: opcoes, rotuloDe: (x) => x, largura: 240, aoMudar: (v) => setState(() => lembrete = v)),
          ]),
        ),
      ),
      aoConfirmar: () {
        final ok = s.editarEvento(e.id, titulo: titulo.text, local: e.salaIdx == null ? local.text : null, descricao: desc.text, lembrete: lembrete);
        lfAviso(context, ok ? 'Evento atualizado e convidados avisados' : 'Não foi possível salvar o evento', ok: ok);
      },
    );
  }

  void _cancelar(BuildContext context, Evento e, int nConvites) {
    lfAbrirModal<void>(
      context,
      titulo: 'Cancelar evento',
      subtitulo: 'Os convidados e quem reservou a sala são avisados.',
      rotuloAcao: 'Cancelar evento',
      perigo: true,
      corpo: Text(
        'Cancelar "${e.titulo}"? Os $nConvites convidados recebem um aviso${e.salaIdx != null ? ' e a ${e.local} volta a ficar livre' : ''}.',
        style: LfTexto.corpo2,
      ),
      aoConfirmar: () {
        context.sessao.cancelarEvento(e.id);
        lfAviso(context, 'Evento cancelado e convidados avisados');
        context.go('/agenda');
      },
    );
  }
}
