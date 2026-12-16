import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';
import '../../core/util/formatos.dart';
import '../../dados/ponto/enums_ponto.dart';
import '../../dados/ponto/escalas_ponto.dart';
import 'semana_da_escala.dart';

const _diasLongos = ['Segunda', 'Terça', 'Quarta', 'Quinta', 'Sexta', 'Sábado', 'Domingo'];
bool _tipoNaoConferido(TipoEscala t) =>
    t == TipoEscala.seisPorUm ||
    t == TipoEscala.cincoPorDois ||
    t == TipoEscala.quatroPorDois ||
    t == TipoEscala.intermitente;

/// Editor de escala (nova ou existente via `?id=`).
class EscalaEditorTela extends StatefulWidget {
  const EscalaEditorTela({super.key, this.escalaId});
  final String? escalaId;

  @override
  State<EscalaEditorTela> createState() => _EscalaEditorTelaState();
}

class _EscalaEditorTelaState extends State<EscalaEditorTela> {
  late final TextEditingController _nome;
  late final TextEditingController _tol;
  late final TextEditingController _horas;
  late final TextEditingController _minutos;
  late final TextEditingController _desc;
  late TipoEscala _tipo;
  late Set<int> _trabalha;
  late Map<int, List<Jornada>> _semana;
  var _iniciado = false;

  bool get _editando => widget.escalaId != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_iniciado) return;
    _iniciado = true;
    final s = context.sessao;
    final base = widget.escalaId == null
        ? null
        : s.escalas.where((e) => e.id == widget.escalaId).firstOrNull;

    if (base == null) {
      _nome = TextEditingController();
      _tol = TextEditingController(text: '10');
      _horas = TextEditingController(text: '44');
      _minutos = TextEditingController(text: '00');
      _desc = TextEditingController();
      _tipo = TipoEscala.padrao;
      _trabalha = {1, 2, 3, 4, 5};
      _semana = {
        for (var d = 1; d <= 5; d++) d: [const Jornada(480, 720), const Jornada(780, 1068)],
      };
    } else {
      _nome = TextEditingController(text: base.nome);
      _tol = TextEditingController(text: '${base.toleranciaMin}');
      _horas = TextEditingController(text: '${base.cargaSemanalMin ~/ 60}');
      _minutos = TextEditingController(text: Fmt.horaDoDia(base.cargaSemanalMin % 60).substring(3));
      _desc = TextEditingController(text: base.descricao);
      _tipo = base.tipo;
      _semana = {
        for (final e in base.semana.entries) e.key: [...e.value],
      };
      _trabalha = {
        for (final e in base.semana.entries)
          if (e.key >= 1 && e.key <= 7 && e.value.isNotEmpty) e.key,
      };
    }
  }

  @override
  void dispose() {
    _nome.dispose();
    _tol.dispose();
    _horas.dispose();
    _minutos.dispose();
    _desc.dispose();
    super.dispose();
  }

  Escala get _atual => Escala(
        id: widget.escalaId ?? 'nova',
        nome: _nome.text,
        tipo: _tipo,
        semana: {
          for (final e in _semana.entries)
            if (_tipo.cicloUnico ? e.key == 0 : _trabalha.contains(e.key)) e.key: e.value,
        },
        toleranciaMin: int.tryParse(_tol.text) ?? 10,
        cargaSemanalMin: (int.tryParse(_horas.text) ?? 0) * 60 + (int.tryParse(_minutos.text) ?? 0),
        descricao: _desc.text,
      );

  bool _validarHoras(TextEditingController ini, TextEditingController fim) {
    final a = Fmt.minutosDeHora(ini.text.trim());
    final b = Fmt.minutosDeHora(fim.text.trim());
    if (a == null || b == null || a == b) {
      lfAviso(context, 'Informe entrada e saída no formato HH:MM', ok: false);
      return false;
    }
    return true;
  }

  void _adicionar(BuildContext context, int dia) {
    final ini = TextEditingController();
    final fim = TextEditingController();
    var noturna = false;
    lfAbrirModal(
      context,
      titulo: 'Adicionar jornada',
      subtitulo: dia == 0 ? 'Jornada-modelo' : _diasLongos[dia - 1],
      formulario: true,
      rotuloAcao: 'Salvar',
      validar: () => _validarHoras(ini, fim),
      aoConfirmar: () => setState(() {
        final a = Fmt.minutosDeHora(ini.text.trim())!;
        final b = Fmt.minutosDeHora(fim.text.trim())!;
        (_semana[dia] ??= []).add(Jornada(a, b, noturna: noturna || b < a));
      }),
      corpo: StatefulBuilder(builder: (context, setLocal) {
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(
              child: LfCampo(rotulo: 'Hora de entrada', controlador: ini, dica: 'HH:MM', obrigatorio: true),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: LfCampo(rotulo: 'Hora de saída', controlador: fim, dica: 'HH:MM', obrigatorio: true),
            ),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Checkbox(value: noturna, onChanged: (v) => setLocal(() => noturna = v ?? false)),
            Text('Jornada noturna', style: LfTexto.corpo),
          ]),
        ]);
      }),
    );
  }

  void _editar(BuildContext context, int dia, int i) {
    final j = _semana[dia]![i];
    final ini = TextEditingController(text: Fmt.horaDoDia(j.entrada));
    final fim = TextEditingController(text: Fmt.horaDoDia(j.saida));
    lfAbrirModal(
      context,
      titulo: 'Editar jornada',
      subtitulo: dia == 0 ? 'Jornada-modelo' : _diasLongos[dia - 1],
      formulario: true,
      rotuloAcao: 'Salvar',
      validar: () => _validarHoras(ini, fim),
      aoConfirmar: () => setState(() {
        final a = Fmt.minutosDeHora(ini.text.trim())!;
        final b = Fmt.minutosDeHora(fim.text.trim())!;
        _semana[dia]![i] = Jornada(a, b, noturna: j.noturna || b < a);
      }),
      corpo: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
            child: LfCampo(rotulo: 'Hora de entrada', controlador: ini, dica: 'HH:MM', obrigatorio: true),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: LfCampo(rotulo: 'Hora de saída', controlador: fim, dica: 'HH:MM', obrigatorio: true),
          ),
        ]),
        const SizedBox(height: 12),
        LfBotao.fantasma(
          rotulo: 'Remover esta jornada',
          icone: Icons.delete_outline,
          pequeno: true,
          aoTocar: () {
            setState(() => _semana[dia]!.removeAt(i));
            // showDialog usa o rootNavigator; o context da tela é o do ShellRoute.
            Navigator.of(context, rootNavigator: true).pop();
          },
        ),
      ]),
    );
  }

  /// Marca/desmarca o dia; ao marcar sem jornada, cria 08:00–12:00 e 13:00–17:48.
  void _aoMarcarDia(int d, bool marcado) {
    setState(() {
      if (marcado) {
        _trabalha.add(d);
        _semana[d] ??= [const Jornada(480, 720), const Jornada(780, 1068)];
      } else {
        _trabalha.remove(d);
      }
    });
  }

  Widget _caixaDia(int d, bool ativo) => SizedBox(
        width: 28,
        child: Checkbox(
          value: ativo,
          visualDensity: VisualDensity.compact,
          onChanged: (v) => _aoMarcarDia(d, v ?? false),
        ),
      );

  Widget _grade(BuildContext context, List<int> dias, Escala e) {
    return LayoutBuilder(builder: (context, c) {
      final estreita = c.maxWidth < 560;
      const larguraNome = 120.0;
      const larguraFim = 112.0;

      Widget linha(int d) {
        final ativo = d == 0 || _trabalha.contains(d);
        final jors = _semana[d] ?? [];
        final previsto = e.previstoDia(d);
        final nome = Text(
          d == 0 ? 'Jornada (modelo)' : _diasLongos[d - 1],
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: LfTexto.forte.copyWith(fontSize: 13, color: ativo ? LfCores.texto : LfCores.texto2),
        );
        final total = ativo && jors.isNotEmpty
            ? Text(
                Fmt.horasMin(previsto),
                style: LfTexto.rotulo.copyWith(color: LfCores.texto, fontWeight: FontWeight.w600),
              )
            : null;
        final mais = ativo
            ? LfBotaoIcone(
                icone: Icons.add,
                dica: 'Adicionar jornada',
                aoTocar: () => _adicionar(context, d),
              )
            : null;
        final regua = LfRegua(
          jornadas: jors,
          altura: 28,
          textos: true,
          aoTocar: (i) => _editar(context, d, i),
        );

        if (estreita) {
          return Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: LfCores.regra))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                if (d != 0) _caixaDia(d, ativo),
                Expanded(child: nome),
                if (!ativo) Text('Folga', style: LfTexto.rotulo),
                ?total,
                ?mais,
              ]),
              if (ativo) ...[
                const SizedBox(height: 6),
                regua,
              ],
            ]),
          );
        }

        return Container(
          constraints: const BoxConstraints(minHeight: 46),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: LfCores.regra))),
          child: Row(children: [
            SizedBox(
              width: larguraNome,
              child: Row(children: [
                if (d != 0) _caixaDia(d, ativo),
                Expanded(child: nome),
              ]),
            ),
            Expanded(
              child: ativo ? regua : Text('Folga', style: LfTexto.rotulo),
            ),
            SizedBox(
              width: larguraFim,
              child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                ?total,
                ?mais,
              ]),
            ),
          ]),
        );
      }

      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (_tipo.cicloUnico)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: LfCores.nota,
              borderRadius: BorderRadius.circular(LfMedidas.cantoCaixa),
              border: Border.all(color: LfCores.notaBorda),
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.info_outline, size: 18, color: LfCores.avisoTexto),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Para a escala 12x36 e 24x48 funcionar, preencha a Data de início no cadastro de cada colaborador que a usa.',
                  style: LfTexto.corpo2.copyWith(color: LfCores.avisoTexto),
                ),
              ),
            ]),
          ),
        if (estreita)
          const LfRegua(jornadas: [], altura: 0, marcas: true)
        else
          const Row(children: [
            SizedBox(width: larguraNome),
            Expanded(child: LfRegua(jornadas: [], altura: 0, marcas: true)),
            SizedBox(width: larguraFim),
          ]),
        const SizedBox(height: 8),
        for (final d in dias) linha(d),
        const SizedBox(height: 4),
        Text(
          'Toque numa barra para editar ou remover a jornada. Use o + para adicionar outra no mesmo dia.',
          style: LfTexto.rotulo,
        ),
        const SizedBox(height: 12),
        const LegendaDaEscala(),
      ]);
    });
  }

  void _salvar() {
    if (_nome.text.trim().isEmpty) {
      lfAviso(context, 'Informe o nome da escala', ok: false);
      return;
    }
    lfAviso(context, 'Protótipo: nada foi salvo');
    context.go('/escalas');
  }

  @override
  Widget build(BuildContext context) {
    final e = _atual;
    final dias = _tipo.cicloUnico ? [0] : [1, 2, 3, 4, 5, 6, 7];
    final migalha = _editando ? (_nome.text.isEmpty ? 'Editar escala' : _nome.text) : 'Nova escala';

    final form = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LfBlocoNumerado(
        numero: 1,
        titulo: 'Identificação',
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          LfCampo(
            rotulo: 'Nome da escala',
            controlador: _nome,
            obrigatorio: true,
            aoMudar: (_) => setState(() {}),
          ),
          const SizedBox(height: 14),
          LfSelecao<TipoEscala>(
            largura: double.infinity,
            rotulo: 'Tipo de escala',
            valor: _tipo,
            opcoes: TipoEscala.values,
            rotuloDe: (t) => t.rotulo,
            aoMudar: (t) => setState(() {
              _tipo = t;
              if (t.cicloUnico) {
                _semana[0] ??= [const Jornada(1140, 420, noturna: true)];
              }
            }),
          ),
          if (_tipoNaoConferido(_tipo)) ...[
            const SizedBox(height: 8),
            Text(
              'Este tipo ainda não foi conferido no Ponto Ágil real; aqui usa a mesma grade do Padrão.',
              style: LfTexto.rotulo.copyWith(color: LfCores.avisoTexto),
            ),
          ],
          const SizedBox(height: 14),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(
              width: 160,
              child: LfCampo(rotulo: 'Tolerância (minutos)', controlador: _tol, aoMudar: (_) => setState(() {})),
            ),
            const SizedBox(width: 12),
            Expanded(child: LfCampo(rotulo: 'Descrição', controlador: _desc, dica: 'Opcional')),
          ]),
        ]),
      ),
      const SizedBox(height: LfMedidas.e16),
      LfBlocoNumerado(
        numero: 2,
        titulo: 'Carga horária normal semanal',
        filho: _tipo.cicloUnico
            ? Text('Escala de plantão: a carga vem do ciclo, não da semana.', style: LfTexto.corpo2)
            : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(
                    width: 110,
                    child: LfCampo(rotulo: 'Horas', controlador: _horas, aoMudar: (_) => setState(() {})),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 110,
                    child: LfCampo(rotulo: 'Minutos', controlador: _minutos, aoMudar: (_) => setState(() {})),
                  ),
                ]),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  LfPilula(
                    icone: Icons.schedule,
                    texto: 'Prevista pelos horários: ${Fmt.horasMin(e.previstoSemana)}',
                  ),
                  LfSelo(
                    icone: e.excedenteMin > 0 ? Icons.trending_up : Icons.check,
                    texto: 'Excedente programado: ${Fmt.horasMin(e.excedenteMin)}',
                    cor: e.excedenteMin > 0 ? LfCores.avisoTexto : LfCores.okTexto,
                    fundo: e.excedenteMin > 0 ? LfCores.nota : LfCores.secundaria50,
                  ),
                ]),
              ]),
      ),
      const SizedBox(height: LfMedidas.e16),
      LfBlocoNumerado(
        numero: 3,
        titulo: 'Horários de trabalho',
        filho: _grade(context, dias, e),
      ),
    ]);

    final dTrab = [for (var d = 1; d <= 7; d++) if (_trabalha.contains(d)) diasCurtosEscala[d - 1]];
    final lateral = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LfCartao(
        titulo: 'Resumo',
        descricao: 'Como a escala vai aparecer',
        icone: Icons.visibility_outlined,
        filho: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(
            _nome.text.isEmpty ? 'Sem nome' : _nome.text,
            style: LfTexto.forte.copyWith(fontSize: 15),
          ),
          const SizedBox(height: 6),
          Wrap(spacing: 6, runSpacing: 4, children: [
            LfSelo(texto: _tipo.rotulo),
            LfPilula(
              icone: Icons.timer_outlined,
              texto: 'Tolerância ${int.tryParse(_tol.text) ?? 10} min',
            ),
          ]),
          const SizedBox(height: 12),
          if (!_tipo.cicloUnico) ...[
            LfLinhaDado(
              icone: Icons.calendar_today_outlined,
              rotulo: 'Dias de trabalho',
              valor: dTrab.isEmpty ? 'Nenhum' : dTrab.join(', '),
            ),
            LfLinhaDado(
              icone: Icons.schedule,
              rotulo: 'Carga prevista',
              valor: '${Fmt.horasMin(e.previstoSemana)} por semana',
            ),
          ],
          if (_tipo.cicloUnico)
            const LfLinhaDado(
              icone: Icons.autorenew,
              rotulo: 'Ciclo',
              valor: '1 dia de trabalho, 1 de folga (12x36)',
            ),
          const SizedBox(height: 6),
          const LfRegra(),
          const SizedBox(height: 10),
          SemanaDaEscala(escala: e),
        ]),
      ),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: lfCaixa,
        child: Row(children: [
          Expanded(
            child: LfBotao.contorno(
              rotulo: 'Cancelar',
              expandir: true,
              aoTocar: () => context.go('/escalas'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: LfBotao(
              rotulo: 'Salvar escala',
              icone: Icons.check,
              expandir: true,
              aoTocar: _salvar,
            ),
          ),
        ]),
      ),
    ]);

    return LfPagina(filhos: [
      InkWell(
        onTap: () => context.go('/escalas'),
        child: Row(children: [
          const Icon(Icons.arrow_back, size: 16, color: LfCores.primaria),
          const SizedBox(width: 6),
          Text('Escalas e jornada', style: LfTexto.forte.copyWith(color: LfCores.primaria)),
          const Icon(Icons.chevron_right, size: 16, color: LfCores.textoFraco),
          Flexible(child: Text(migalha, style: LfTexto.rotulo, overflow: TextOverflow.ellipsis)),
        ]),
      ),
      const SizedBox(height: 10),
      LfCabecalhoTela(
        titulo: _editando ? 'Editar escala' : 'Nova escala',
        descricao: 'Defina os horários de cada dia na régua de 24 horas',
      ),
      const SizedBox(height: LfMedidas.e14),
      LfLayoutLateral(principal: form, lateral: lateral, larguraLateral: 400),
    ]);
  }
}

