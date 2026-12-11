import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/acesso/modulo.dart';
import '../../../core/design_system/lf.dart';
import '../../../core/sessao/sessao.dart';
import '../../../dados/exemplos.dart';
import '../../../dados/modelos.dart';
import 'agenda_pecas.dart';

/// Novo evento em 3 blocos com prévia e checagem de conflito (V5).
class EventoEditorTela extends StatefulWidget {
  const EventoEditorTela({super.key});

  @override
  State<EventoEditorTela> createState() => _EventoEditorTelaState();
}

class _EventoEditorTelaState extends State<EventoEditorTela> {
  final _titulo = TextEditingController();
  final _desc = TextEditingController();
  late final _data = TextEditingController(text: LfCampoData.formatar(Exemplos.hoje));
  Color _cor = LfCores.primaria;
  bool _diaInteiro = false;
  double _ini = 14;
  double _fim = 15;
  bool _usaSala = true;
  int _sala = 0;
  String _localLivre = 'Canteiro Jardim América';
  TipoPublico _publico = TipoPublico.departamento;
  String? _valor;
  bool _confirmar = true;
  String _lembrete = '1 hora antes';
  bool _album = false;

  static const _cores = [LfCores.primaria, LfCores.secundariaTexto, LfCores.avisoTexto, LfCores.erroTexto, LfCores.moldura2, LfCores.neutro];
  static const _locais = ['Canteiro Jardim América', 'Obra Bloco B', 'Copa', 'Salão de eventos'];

  @override
  void dispose() {
    _titulo.dispose();
    _desc.dispose();
    _data.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    if (s.perfil != Perfil.rh && s.perfil != Perfil.admin) {
      return LfPagina(filhos: [
        LfVazio(
          titulo: 'Só RH e Admin criam eventos',
          icone: Icons.lock_outline,
          acao: LfBotao.contorno(rotulo: 'Voltar', aoTocar: () => context.go('/agenda')),
        ),
      ]);
    }

    final salas = s.salas();
    final opcoes = switch (_publico) {
      TipoPublico.todos => <String>[],
      TipoPublico.unidade => s.empresa.unidades,
      TipoPublico.departamento => s.departamentos.map((d) => d.nome).toList(),
      TipoPublico.turno => Exemplos.turnos,
    };
    final valor = opcoes.isEmpty ? null : (_valor != null && opcoes.contains(_valor) ? _valor! : opcoes.first);
    _valor = valor;
    final alcance = s.pessoas.where(Publico(_publico, valor).inclui).length;
    final dataEv = LfCampoData.ler(_data.text) ?? Exemplos.hoje;
    final conf = _usaSala && !_diaInteiro
        ? s.conflitoDeSala(salaIdx: _sala, dia: dataEv, inicio: _ini, fim: _fim)
        : null;
    final horaFimOk = _fim > _ini;
    final local = _usaSala ? salas[_sala].nome : _localLivre;
    final podeCriar = conf == null && (_diaInteiro || horaFimOk) && _titulo.text.trim().isNotEmpty;

    final form = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const LfTituloGrupo.espaco(),
      LfBlocoNumerado(
        numero: 1,
        titulo: 'O evento',
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          LfCampo(rotulo: 'Título', obrigatorio: true, controlador: _titulo, aoMudar: (_) => setState(() {})),
          const SizedBox(height: 12),
          LfCampo(rotulo: 'Descrição (opcional)', linhas: 3, controlador: _desc, aoMudar: (_) => setState(() {})),
          const SizedBox(height: 12),
          Text('Cor no calendário', style: LfTexto.rotulo.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Wrap(spacing: 8, children: [
            for (final c in _cores)
              InkWell(
                onTap: () => setState(() => _cor = c),
                customBorder: const CircleBorder(),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                    border: Border.all(color: _cor == c ? LfCores.texto : Colors.transparent, width: 2),
                  ),
                  child: _cor == c ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
                ),
              ),
          ]),
        ]),
      ),
      const SizedBox(height: 16),
      LfBlocoNumerado(
        numero: 2,
        titulo: 'Quando e onde',
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Wrap(spacing: 12, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.end, children: [
            SizedBox(width: 160, child: LfCampoData(rotulo: 'Data', controlador: _data, obrigatorio: true, aoMudar: (_) => setState(() {}))),
            if (!_diaInteiro) ...[
              LfSelecao<double>(rotulo: 'Início', valor: _ini, largura: 120, opcoes: agendaHoras, rotuloDe: agendaHh, aoMudar: (v) => setState(() => _ini = v)),
              LfSelecao<double>(rotulo: 'Fim', valor: _fim, largura: 120, opcoes: agendaHoras, rotuloDe: agendaHh, aoMudar: (v) => setState(() => _fim = v)),
            ],
            Row(mainAxisSize: MainAxisSize.min, children: [
              Switch(value: _diaInteiro, onChanged: (v) => setState(() => _diaInteiro = v)),
              Text('Dia inteiro', style: LfTexto.corpo2),
            ]),
          ]),
          if (!horaFimOk && !_diaInteiro) ...[
            const SizedBox(height: 6),
            Text('O fim precisa ser depois do início.', style: LfTexto.rotulo.copyWith(color: LfCores.erroTexto)),
          ],
          const SizedBox(height: 14),
          LfAbas<bool>(
            abas: const [LfAba(true, 'Sala de reunião'), LfAba(false, 'Outro local')],
            selecionada: _usaSala,
            aoTrocar: (v) => setState(() => _usaSala = v),
          ),
          const SizedBox(height: 12),
          if (_usaSala)
            LfSelecao<int>(
              rotulo: 'Sala',
              valor: _sala,
              largura: 320,
              opcoes: [for (var i = 0; i < salas.length; i++) if (salas[i].ativa) i],
              rotuloDe: (i) => '${salas[i].nome} · ${salas[i].capacidade} lugares',
              aoMudar: (v) => setState(() => _sala = v),
            )
          else
            LfSelecao<String>(
              rotulo: 'Local',
              valor: _localLivre,
              largura: 320,
              opcoes: _locais,
              rotuloDe: (x) => x,
              aoMudar: (v) => setState(() => _localLivre = v),
            ),
          const SizedBox(height: 12),
          if (_usaSala)
            conf != null
                ? AgendaAviso(
                    tom: LfCores.erroTexto,
                    fundo: LfCores.humorRuimFundo,
                    icone: Icons.event_busy_outlined,
                    titulo: s.mensagemConflito(conf),
                    texto: '${s.pessoa(conf.autorId)?.nome ?? ''} reservou para "${conf.assunto}". Escolha outro horário ou outra sala.',
                    acao: LfBotao.contorno(
                      rotulo: 'Usar ${agendaHh(conf.fim)}',
                      pequeno: true,
                      aoTocar: () => setState(() {
                        final dur = _fim - _ini;
                        _ini = conf.fim;
                        _fim = conf.fim + dur;
                      }),
                    ),
                  )
                : const AgendaAviso(
                    tom: LfCores.okTexto,
                    fundo: LfCores.humorBomFundo,
                    icone: Icons.check_circle_outline,
                    titulo: 'Sala livre neste horário',
                    texto: 'A reserva é criada junto com o evento.',
                  ),
        ]),
      ),
      const SizedBox(height: 16),
      LfBlocoNumerado(
        numero: 3,
        titulo: 'Convidados e aviso',
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Wrap(spacing: 12, runSpacing: 12, children: [
            LfSelecao<TipoPublico>(
              rotulo: 'Convidar',
              valor: _publico,
              largura: 220,
              opcoes: TipoPublico.values,
              rotuloDe: (t) => t.rotulo,
              aoMudar: (t) => setState(() {
                _publico = t;
                final prox = switch (t) {
                  TipoPublico.todos => <String>[],
                  TipoPublico.unidade => s.empresa.unidades,
                  TipoPublico.departamento => s.departamentos.map((d) => d.nome).toList(),
                  TipoPublico.turno => Exemplos.turnos,
                };
                _valor = prox.isEmpty ? null : prox.first;
              }),
            ),
            if (valor != null)
              LfSelecao<String>(
                rotulo: _publico.rotulo,
                valor: valor,
                largura: 240,
                opcoes: opcoes,
                rotuloDe: (x) => x,
                aoMudar: (v) => setState(() => _valor = v),
              ),
          ]),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: LfCores.superficie2, borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa)),
            child: Row(children: [
              const Icon(Icons.groups_outlined, size: 18, color: LfCores.texto2),
              const SizedBox(width: 8),
              Text('$alcance pessoas recebem o convite', style: LfTexto.forte),
            ]),
          ),
          const SizedBox(height: 12),
          LfSelecao<String>(
            rotulo: 'Lembrete',
            valor: _lembrete,
            largura: 220,
            opcoes: const ['Sem lembrete', '1 hora antes', '1 dia antes', '1 hora e 1 dia antes'],
            rotuloDe: (x) => x,
            aoMudar: (v) => setState(() => _lembrete = v),
          ),
          const SizedBox(height: 6),
          AgendaLiga(
            icone: Icons.how_to_reg_outlined,
            titulo: 'Pedir confirmação de presença',
            texto: 'Cada convidado responde Vou, Talvez ou Não vou.',
            valor: _confirmar,
            aoMudar: (v) => setState(() => _confirmar = v),
          ),
          const LfRegra(),
          AgendaLiga(
            icone: Icons.photo_library_outlined,
            titulo: 'Criar álbum na Galeria depois',
            texto: 'Cria o álbum vazio ligado a este evento.',
            valor: _album,
            aoMudar: (v) => setState(() => _album = v),
          ),
        ]),
      ),
    ]);

    final previa = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const LfTituloGrupo('Prévia'),
      Container(
        decoration: BoxDecoration(
          color: LfCores.superficie,
          borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
          border: Border.all(color: LfCores.borda),
        ),
        padding: const EdgeInsets.all(14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          LfBlocoData(data: dataEv, ativo: true),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(width: 8, height: 8, decoration: BoxDecoration(color: _cor, shape: BoxShape.circle)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _titulo.text.isEmpty ? 'Título do evento' : _titulo.text,
                    style: LfTexto.forte,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ]),
              const SizedBox(height: 4),
              Text('${_diaInteiro ? 'Dia inteiro' : '${agendaHh(_ini)} às ${agendaHh(_fim)}'} · $local', style: LfTexto.rotulo),
              const SizedBox(height: 8),
              Text('$alcance convidados${_confirmar ? ' · pede confirmação' : ''}', style: LfTexto.legenda),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: LfCores.superficie,
          borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
          border: Border.all(color: LfCores.borda),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(
            conf != null
                ? 'Resolva o conflito de sala para criar o evento.'
                : 'Cria o evento e avisa $alcance pessoas${_lembrete == 'Sem lembrete' ? '' : ' com lembrete $_lembrete'}.',
            style: LfTexto.rotulo.copyWith(color: conf != null ? LfCores.erroTexto : null),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: LfBotao.contorno(rotulo: 'Cancelar', expandir: true, aoTocar: () => context.go('/agenda'))),
            const SizedBox(width: 8),
            Expanded(
              child: LfBotao(
                rotulo: 'Criar evento',
                icone: Icons.event_available_outlined,
                expandir: true,
                aoTocar: !podeCriar
                    ? null
                    : () {
                        final ev = s.criarEvento(
                          titulo: _titulo.text.trim(),
                          data: dataEv,
                          inicio: _ini,
                          fim: _fim,
                          local: local,
                          cor: _cor,
                          publico: Publico(_publico, valor),
                          salaIdx: _usaSala ? _sala : null,
                          lembrete: _lembrete,
                          pedeConfirmacao: _confirmar,
                          descricao: _desc.text.trim(),
                          diaInteiro: _diaInteiro,
                          criarAlbumDepois: _album,
                        );
                        lfAviso(context, 'Evento criado e convites enviados');
                        context.go('/agenda/${ev.id}');
                      },
              ),
            ),
          ]),
        ]),
      ),
    ]);

    return LfPagina(filhos: [
      AgendaTrilha(folha: 'Novo evento', voltar: () => context.go('/agenda')),
      const SizedBox(height: 10),
      const LfCabecalhoTela(titulo: 'Novo evento', descricao: 'Escolha data, local e quem recebe o convite'),
      const SizedBox(height: LfMedidas.e14),
      LfLayoutLateral(principal: form, lateral: previa, larguraLateral: 400),
    ]);
  }
}
