import 'package:flutter/material.dart';

import '../../core/acesso/modulo.dart';
import '../../core/design_system/lf.dart';
import '../../core/sessao/sessao.dart';
import '../../core/util/formatos.dart';
import '../../dados/modelos.dart';

enum AbaAdminIntranet {
  atalhos('Atalhos'),
  frases('Frases prontas'),
  mural('Mural de notícias'),
  aniversarios('Aniversários'),
  privacidade('Privacidade');

  const AbaAdminIntranet(this.rotulo);
  final String rotulo;
}


const _coresAtalho = [LfCores.primaria, LfCores.ok, LfCores.aviso, LfCores.erroTexto, LfCores.moldura2];

/// Linha editável (atalho ou frase) com os controladores do campo.
class _Item {
  _Item(String a, [String b = '', this.cor = LfCores.primaria]) : a = TextEditingController(text: a), b = TextEditingController(text: b);
  final TextEditingController a;
  final TextEditingController b;
  Color cor;

  void dispose() {
    a.dispose();
    b.dispose();
  }
}

/// V10 · Administração › Intranet (`/admin/intranet`), só Admin e RH.
class AdminIntranetTela extends StatefulWidget {
  const AdminIntranetTela({super.key, this.abaInicial = AbaAdminIntranet.atalhos});
  final AbaAdminIntranet abaInicial;

  @override
  State<AdminIntranetTela> createState() => _AdminIntranetTelaState();
}

class _AdminIntranetTelaState extends State<AdminIntranetTela> {
  late AbaAdminIntranet _aba = widget.abaInicial;
  bool _carregou = false;
  bool _mudou = false;
  bool _tentou = false;
  bool _previaCasa = false;

  late ConfigIntranet _c;
  late ConfigAniversarios _aniv;
  final _atalhos = <_Item>[];
  final _frases = <String, List<_Item>>{};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_carregou) return;
    _carregou = true;
    _carregar(context.sessao);
  }

  void _carregar(SessaoDemo s) {
    _c = s.configIntranet;
    _aniv = s.configAniversarios;
    for (final i in _atalhos) {
      i.dispose();
    }
    for (final l in _frases.values) {
      for (final i in l) {
        i.dispose();
      }
    }
    _atalhos
      ..clear()
      ..addAll([for (final a in _c.atalhos) _Item(a.nome, a.link, a.cor)]);
    _frases
      ..clear()
      ..addAll({
        for (final g in gruposFrases) g: [for (final f in _c.frasesDe(g)) _Item(f)],
      });
  }

  @override
  void dispose() {
    for (final i in _atalhos) {
      i.dispose();
    }
    for (final l in _frases.values) {
      for (final i in l) {
        i.dispose();
      }
    }
    super.dispose();
  }

  void _mexeu([VoidCallback? f]) => setState(() {
    f?.call();
    _mudou = true;
  });

  String? get _erro {
    for (final a in _atalhos) {
      if (a.a.text.trim().isEmpty) return 'Todo atalho precisa de nome.';
      if (a.b.text.trim().isEmpty) return 'Todo atalho precisa de link.';
    }
    for (final l in _frases.values) {
      if (l.any((f) => f.a.text.trim().isEmpty)) return 'Apague as frases vazias antes de salvar.';
    }
    return null;
  }

  void _salvar(SessaoDemo s) {
    setState(() => _tentou = true);
    final e = _erro;
    if (e != null) {
      if (_atalhos.any((a) => a.a.text.trim().isEmpty || a.b.text.trim().isEmpty)) setState(() => _aba = AbaAdminIntranet.atalhos);
      return;
    }
    s.salvarConfigIntranet(
      _c.copiaCom(
        atalhos: [for (final a in _atalhos) AtalhoConfig(nome: a.a.text.trim(), link: a.b.text.trim(), cor: a.cor)],
        frases: {
          for (final g in gruposFrases) g: [for (final f in _frases[g]!) f.a.text.trim()],
        },
      ),
    );
    s.alterarConfigAniversarios(_aniv);
    lfAviso(context, 'Configuração salva');
    setState(() {
      _mudou = false;
      _tentou = false;
    });
  }

  void _descartar(SessaoDemo s) {
    lfAbrirModal<void>(
      context,
      titulo: 'Descartar alterações?',
      subtitulo: 'Tudo volta para a última configuração salva.',
      rotuloAcao: 'Descartar alterações',
      perigo: true,
      corpo: Text('As mudanças nas 5 abas que ainda não foram salvas se perdem.', style: LfTexto.corpo2),
      aoConfirmar: () => setState(() {
        _carregar(s);
        _mudou = false;
        _tentou = false;
      }),
    );
  }

  // ------------------------------------------------------------ Listas

  Widget _lista(List<_Item> l, {required String rotA, String rotB = '', required String adicionar, bool cor = false, required String chave}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, it) in l.indexed) ...[
          if (i > 0) const LfRegra(),
          Padding(
            key: ObjectKey(it),
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: LayoutBuilder(
              builder: (context, c) {
                final largo = c.maxWidth >= 560;
                final a = LfCampo(rotulo: rotA, controlador: it.a, aoMudar: (_) => _mexeu());
                final b = rotB.isEmpty ? null : LfCampo(rotulo: rotB, controlador: it.b, aoMudar: (_) => _mexeu());
                final acoes = Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (cor)
                      Tooltip(
                        message: 'Trocar cor',
                        child: InkWell(
                          onTap: () => _mexeu(() => it.cor = _coresAtalho[(_coresAtalho.indexOf(it.cor) + 1) % _coresAtalho.length]),
                          customBorder: const CircleBorder(),
                          child: Container(
                            width: 20,
                            height: 20,
                            margin: const EdgeInsets.all(8),
                            decoration: BoxDecoration(color: it.cor, shape: BoxShape.circle),
                          ),
                        ),
                      ),
                    LfBotaoIcone(icone: Icons.arrow_upward, dica: 'Subir', aoTocar: i == 0 ? null : () => _mexeu(() => l.insert(i - 1, l.removeAt(i)))),
                    LfBotaoIcone(
                      icone: Icons.arrow_downward,
                      dica: 'Descer',
                      aoTocar: i == l.length - 1 ? null : () => _mexeu(() => l.insert(i + 1, l.removeAt(i))),
                    ),
                    LfBotaoIcone(icone: Icons.delete_outline, dica: 'Remover', aoTocar: () => _mexeu(() => l.removeAt(i).dispose())),
                  ],
                );
                if (largo) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (b == null) Expanded(child: a) else SizedBox(width: 240, child: a),
                      if (b != null) ...[const SizedBox(width: 10), Expanded(child: b)],
                      const SizedBox(width: 6),
                      acoes,
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    a,
                    if (b != null) ...[const SizedBox(height: 8), b],
                    Align(alignment: Alignment.centerRight, child: acoes),
                  ],
                );
              },
            ),
          ),
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: LfBotao.fantasma(
            key: ValueKey('adicionar-$chave'),
            rotulo: adicionar,
            icone: Icons.add,
            pequeno: true,
            aoTocar: () => _mexeu(() => l.add(_Item(''))),
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------ Aniversários

  Widget _arte(int i, {required bool casa, double altura = 110}) {
    final a = artesParabens[i];
    return Container(
      height: altura,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [a.$2, a.$3], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
      ),
      child: Row(
        children: [
          if (_c.fotoNaArte) ...[
            Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(color: LfCores.superficie, shape: BoxShape.circle),
              child: LfAvatar(nome: 'Camila Torres', tamanho: altura * 0.5),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Parabéns, Camila!',
                  style: LfTexto.forte.copyWith(color: LfCores.superficie),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(casa ? '5 anos de casa' : '29 anos hoje', style: LfTexto.rotulo.copyWith(color: LfCores.superficie)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _escolheArte({required bool casa}) {
    final sel = casa ? _c.arteCasa : _c.arteIdade;
    final modelo = casa ? _c.modeloCasa : _c.modeloIdade;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Escolha o layout. A foto e o nome vêm do perfil de cada pessoa.', style: LfTexto.rotulo),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (var i = 0; i < artesParabens.length; i++)
              InkWell(
                key: ValueKey('arte-${casa ? 'casa' : 'idade'}-$i'),
                onTap: () => _mexeu(() => _c = casa ? _c.copiaCom(arteCasa: i, limparModeloCasa: true) : _c.copiaCom(arteIdade: i, limparModeloIdade: true)),
                borderRadius: BorderRadius.circular(LfMedidas.cantoKpi + 3),
                child: Container(
                  width: 220,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(LfMedidas.cantoKpi + 3),
                    border: Border.all(color: modelo == null && sel == i ? LfCores.primaria : LfCores.superficie, width: 2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _arte(i, casa: casa, altura: 84),
                      Padding(
                        padding: const EdgeInsets.only(top: 4, left: 4),
                        child: Text(artesParabens[i].$1, style: LfTexto.legenda),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: LfCores.primaria50,
            borderRadius: BorderRadius.circular(LfMedidas.cantoKpi),
            border: Border.all(color: LfCores.primaria100),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(modelo == null ? Icons.image_outlined : Icons.check_circle, color: modelo == null ? LfCores.primaria : LfCores.ok),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(modelo ?? 'Ou use um modelo da empresa', style: LfTexto.forte),
                        Text(
                          modelo == null ? 'PNG ou JPG até 5 MB (de exemplo). O modelo anexado vale no lugar dos layouts.' : 'Vale no lugar dos 5 layouts.',
                          style: LfTexto.legenda,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: modelo == null
                    ? LfBotao.contorno(
                        rotulo: 'Anexar modelo',
                        icone: Icons.attach_file,
                        pequeno: true,
                        aoTocar: () =>
                            _mexeu(() => _c = casa ? _c.copiaCom(modeloCasa: 'modelo-tempo-de-casa.png') : _c.copiaCom(modeloIdade: 'modelo-aniversario.png')),
                      )
                    : LfBotao.fantasma(
                        rotulo: 'Remover',
                        icone: Icons.close,
                        pequeno: true,
                        aoTocar: () => _mexeu(() => _c = casa ? _c.copiaCom(limparModeloCasa: true) : _c.copiaCom(limparModeloIdade: true)),
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _previa() {
    final modelo = _previaCasa ? _c.modeloCasa : _c.modeloIdade;
    final sel = _previaCasa ? _c.arteCasa : _c.arteIdade;
    return LfCartao(
      titulo: 'Como sai no mural',
      descricao: _aniv.ligado ? 'Às ${_aniv.hora}, no dia' : 'Automático desligado',
      icone: Icons.auto_awesome_outlined,
      filho: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            children: [
              LfFiltroChip(rotulo: 'Idade', ativo: !_previaCasa, aoTocar: () => setState(() => _previaCasa = false)),
              LfFiltroChip(rotulo: 'Tempo de casa', ativo: _previaCasa, aoTocar: () => setState(() => _previaCasa = true)),
            ],
          ),
          const SizedBox(height: 10),
          Text(_previaCasa ? 'Camila Torres completa 5 anos de casa' : 'Camila Torres faz 29 anos hoje', style: LfTexto.forte),
          const SizedBox(height: 8),
          if (modelo == null)
            _arte(sel, casa: _previaCasa, altura: 130)
          else
            Container(
              height: 130,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: LfCores.primaria100, borderRadius: BorderRadius.circular(LfMedidas.cantoKpi)),
              child: Text('Modelo anexado: $modelo', style: LfTexto.legenda),
            ),
          if (!_c.fotoNaArte)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('Foto desligada: a arte sai sem o rosto.', style: LfTexto.legenda),
            ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------ Conteúdo

  Widget _liga({required String titulo, required String texto, required bool valor, required ValueChanged<bool> aoMudar, Key? chave}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(titulo, style: LfTexto.forte),
              Text(texto, style: LfTexto.rotulo),
            ],
          ),
        ),
        Switch(key: chave, value: valor, onChanged: aoMudar),
      ],
    ),
  );

  Widget _conteudo() {
    switch (_aba) {
      case AbaAdminIntranet.atalhos:
        return LfBlocoNumerado(
          numero: 1,
          titulo: 'Atalhos para sistemas',
          filho: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Aqui só se cadastra. Onde cada atalho aparece é decidido depois.', style: LfTexto.rotulo),
              const SizedBox(height: 6),
              _lista(_atalhos, rotA: 'Nome', rotB: 'Link', adicionar: 'Adicionar atalho', cor: true, chave: 'atalho'),
            ],
          ),
        );
      case AbaAdminIntranet.frases:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('[nome] vira o primeiro nome da pessoa; [anos], os anos de casa.', style: LfTexto.rotulo),
            for (final (i, g) in gruposFrases.indexed) ...[
              const SizedBox(height: 16),
              LfBlocoNumerado(
                numero: i + 1,
                titulo: g,
                filho: _lista(_frases[g]!, rotA: 'Frase', adicionar: 'Adicionar frase', chave: 'frase-$g'),
              ),
            ],
          ],
        );
      case AbaAdminIntranet.mural:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LfBlocoNumerado(
              numero: 1,
              titulo: 'O que aparece no mural de notícias',
              filho: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: 200,
                    child: LfSelecao<int>(
                      key: const Key('dias-mural'),
                      rotulo: 'Dias no ar',
                      largura: double.infinity,
                      valor: _c.diasMural,
                      opcoes: const [3, 5, 7, 14, 30],
                      rotuloDe: (d) => '$d dias',
                      aoMudar: (v) => _mexeu(() => _c = _c.copiaCom(diasMural: v)),
                    ),
                  ),
                  SizedBox(
                    width: 200,
                    child: LfSelecao<int>(
                      rotulo: 'Máximo de itens',
                      largura: double.infinity,
                      valor: _c.maxMural,
                      opcoes: const [3, 5, 8, 10],
                      rotuloDe: (d) => '$d itens',
                      aoMudar: (v) => _mexeu(() => _c = _c.copiaCom(maxMural: v)),
                    ),
                  ),
                  SizedBox(
                    width: 260,
                    child: LfSelecao<String>(
                      rotulo: 'Quem pode marcar para o mural',
                      largura: double.infinity,
                      valor: _c.quemMarca,
                      opcoes: ConfigIntranet.opcoesQuemMarca,
                      rotuloDe: (x) => x,
                      aoMudar: (v) => _mexeu(() => _c = _c.copiaCom(quemMarca: v)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            LfBlocoNumerado(
              numero: 2,
              titulo: 'Quem pode publicar e quem modera',
              filho: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: 300,
                      child: LfSelecao<String>(
                        rotulo: 'Publica no mural',
                        largura: double.infinity,
                        valor: _c.quemPublica,
                        opcoes: ConfigIntranet.opcoesQuemPublica,
                        rotuloDe: (x) => x,
                        aoMudar: (v) => _mexeu(() => _c = _c.copiaCom(quemPublica: v)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Qualquer pessoa pode denunciar. Só RH e Admin veem a fila de denúncias e removem.', style: LfTexto.rotulo),
                ],
              ),
            ),
          ],
        );
      case AbaAdminIntranet.aniversarios:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LfBlocoNumerado(
              numero: 1,
              titulo: 'Publicação automática',
              filho: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _liga(
                    chave: const Key('aniv-auto'),
                    titulo: 'Publicar o parabéns sozinho',
                    texto: 'No dia, o Lifera posta a arte no mural. Quem escondeu o aniversário não entra.',
                    valor: _aniv.ligado,
                    aoMudar: (v) => _mexeu(() => _aniv = _aniv.copiaCom(ligado: v)),
                  ),
                  const LfRegra(),
                  _liga(
                    titulo: 'Mostrar o rosto da pessoa na arte',
                    texto: 'Usa a foto do perfil. Sem foto, aparecem as iniciais.',
                    valor: _c.fotoNaArte,
                    aoMudar: (v) => _mexeu(() => _c = _c.copiaCom(fotoNaArte: v)),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: 200,
                      child: LfSelecao<String>(
                        rotulo: 'Hora da publicação',
                        largura: double.infinity,
                        valor: _aniv.hora,
                        opcoes: const ['07:00', '08:00', '09:00', '12:00'],
                        rotuloDe: (x) => x,
                        aoMudar: (v) => _mexeu(() => _aniv = _aniv.copiaCom(hora: v)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            LfBlocoNumerado(numero: 2, titulo: 'Arte do aniversário de idade', filho: _escolheArte(casa: false)),
            const SizedBox(height: 16),
            LfBlocoNumerado(numero: 3, titulo: 'Arte do tempo de casa', filho: _escolheArte(casa: true)),
          ],
        );
      case AbaAdminIntranet.privacidade:
        return LfBlocoNumerado(
          numero: 1,
          titulo: 'Padrões de privacidade',
          filho: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _liga(
                titulo: 'Esconder aniversário por padrão',
                texto: 'Quem entra já começa sem aparecer no calendário.',
                valor: _c.escondeAnivPadrao,
                aoMudar: (v) => _mexeu(() => _c = _c.copiaCom(escondeAnivPadrao: v)),
              ),
              const LfRegra(),
              _liga(
                titulo: 'Esconder celular por padrão',
                texto: 'O número só aparece para RH e o gestor da pessoa.',
                valor: _c.escondeCelularPadrao,
                aoMudar: (v) => _mexeu(() => _c = _c.copiaCom(escondeCelularPadrao: v)),
              ),
              const SizedBox(height: 6),
              Text('Cada pessoa pode mudar isso na própria Ficha.', style: LfTexto.legenda),
            ],
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.sessao;
    if (s.perfil != Perfil.admin && s.perfil != Perfil.rh) {
      return LfPagina(
        filhos: const [
          LfCabecalhoTela(titulo: 'Administração da Intranet', descricao: 'Configurações da Intranet'),
          SizedBox(height: LfMedidas.e14),
          LfVazio(titulo: 'Só Admin e RH entram aqui', texto: 'Fale com o RH se precisar mudar alguma configuração da Intranet.', icone: Icons.lock_outline),
        ],
      );
    }
    final erro = _erro;

    final lateral = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LfCartao(
          titulo: 'Salvar',
          descricao: _mudou ? 'Há alterações não salvas' : 'Tudo salvo',
          icone: Icons.save_outlined,
          destaque: _mudou ? LfCores.aviso : null,
          filho: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LfBotao(rotulo: 'Salvar alterações', icone: Icons.check, expandir: true, aoTocar: _mudou ? () => _salvar(s) : null),
              if (_mudou) ...[const SizedBox(height: 8), LfBotao.contorno(rotulo: 'Descartar', expandir: true, aoTocar: () => _descartar(s))],
              if (_tentou && erro != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(erro, style: LfTexto.rotulo.copyWith(color: LfCores.erroTexto)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (_aba == AbaAdminIntranet.aniversarios)
          _previa()
        else
          LfCartao(
            titulo: 'O que isso muda',
            icone: Icons.info_outline,
            filho: Text(switch (_aba) {
              AbaAdminIntranet.atalhos => '${Fmt.plural(_atalhos.length, 'atalho cadastrado', 'atalhos cadastrados')}. A ordem aqui é a ordem em que aparecem.',
              AbaAdminIntranet.frases =>
                'Aniversário e Tempo de casa aparecem em Aniversariantes ("Deseje algo a…"); Boas-vindas e Reconhecimento, no botão "Frase pronta" do Início.',
              AbaAdminIntranet.mural => 'Cada item fica ${_c.diasMural} dias no mural, até ${_c.maxMural} itens por vez. Publica: ${_c.quemPublica}.',
              AbaAdminIntranet.privacidade => 'Valem só para quem entrar daqui para frente. Quem já está mantém o que escolheu.',
              AbaAdminIntranet.aniversarios => '',
            }, style: LfTexto.rotulo),
          ),
      ],
    );

    return LfPagina(
      filhos: [
        const LfCabecalhoTela(titulo: 'Administração da Intranet', descricao: 'Atalhos, frases, mural, aniversários e privacidade'),
        const SizedBox(height: LfMedidas.e14),
        LfAbas<AbaAdminIntranet>(
          abas: [for (final a in AbaAdminIntranet.values) LfAba(a, a.rotulo)],
          selecionada: _aba,
          aoTrocar: (a) => setState(() => _aba = a),
        ),
        const SizedBox(height: LfMedidas.e16),
        LfLayoutLateral(principal: _conteudo(), lateral: lateral, larguraLateral: 380),
      ],
    );
  }
}
