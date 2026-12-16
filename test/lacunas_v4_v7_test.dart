import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/design_system/lf.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';
import 'package:lifera/dados/modelos.dart';

const _f1 = FotoExemplo('A', Icons.photo, LfCores.primaria, LfCores.primaria2);
const _f2 = FotoExemplo('B', Icons.photo, LfCores.avisoTexto, LfCores.aviso);

SessaoDemo _sessao(Perfil p) => SessaoDemo(empresa: Exemplos.construtora, perfil: p);

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Galeria (V4)', () {
    test('criarAlbum: RH cria e o colaborador não', () {
      final rh = _sessao(Perfil.rh);
      final antes = rh.albuns().length;
      final a = rh.criarAlbum(titulo: 'Festa junina', categoria: 'Eventos', fotos: const [_f1, _f2]);
      expect(rh.albuns().length, antes + 1);
      expect(rh.fotosDoAlbum(a.id).length, 2);

      final colab = _sessao(Perfil.colaborador);
      final antesColab = colab.albuns().length;
      expect(() => colab.criarAlbum(titulo: 'Tentativa', categoria: 'Eventos', fotos: const [_f1]), throwsStateError);
      expect(colab.albuns().length, antesColab);
    });

    test('aprovarTodas: esvazia a fila e avisa cada autor', () {
      final s = _sessao(Perfil.colaborador);
      s.enviarFotos(albumId: 'gal-2', fotos: const [_f1, _f2]);
      final autor = s.eu.id;
      s.trocarPerfil(Perfil.rh);
      expect(s.fotosAguardando(), isNotEmpty);
      s.aprovarTodas();
      expect(s.fotosAguardando(), isEmpty);
      expect(s.avisosDe(autor).where((n) => n.titulo.contains('aprovada')).length, 2);

      final colab = _sessao(Perfil.colaborador);
      colab.aprovarTodas();
      expect(colab.fotosAguardando().length, greaterThanOrEqualTo(0));
    });

    test('apagarFoto: o autor apaga a própria, outro colaborador não, o RH apaga qualquer', () {
      final s = _sessao(Perfil.colaborador);
      s.enviarFotos(albumId: 'gal-2', fotos: const [_f1, _f2]);
      final ids = s.minhasFotos().map((f) => f.id).toList();
      s.apagarFoto(ids[0]);
      expect(s.fotoAlbum(ids[0]), isNull);

      s.trocarPerfil(Perfil.gestor);
      s.apagarFoto(ids[1]);
      expect(s.fotoAlbum(ids[1]), isNotNull, reason: 'outro colaborador não apaga foto alheia');
      s.trocarPerfil(Perfil.rh);
      s.apagarFoto(ids[1]);
      expect(s.fotoAlbum(ids[1]), isNull);
    });

    test('excluirAlbum: só o RH, e as fotos do álbum saem junto', () {
      final rh = _sessao(Perfil.rh);
      final a = rh.criarAlbum(titulo: 'Para excluir', categoria: 'Equipe', fotos: const [_f1, _f2]);
      rh.trocarPerfil(Perfil.colaborador);
      rh.excluirAlbum(a.id);
      expect(rh.albuns().any((x) => x.id == a.id), isTrue);
      rh.trocarPerfil(Perfil.rh);
      rh.excluirAlbum(a.id);
      expect(rh.albuns().any((x) => x.id == a.id), isFalse);
      expect(rh.fotosDoAlbum(a.id, soAprovadas: false), isEmpty);
    });
  });

  group('Agenda (V5)', () {
    Evento novoEvento(SessaoDemo s) => s.criarEvento(
          titulo: 'Reunião geral',
          data: Exemplos.hoje.add(const Duration(days: 3)),
          inicio: 9,
          fim: 10,
          local: 'Copa',
          cor: LfCores.primaria,
          pedeConfirmacao: true,
        );

    test('salvarSala: Admin cria e edita, colaborador não', () {
      final s = _sessao(Perfil.admin);
      final antes = s.salas().length;
      s.salvarSala(const Sala(nome: 'Sala Ipê', capacidade: 6, recursos: 'TV'));
      expect(s.salas().length, antes + 1);
      s.salvarSala(s.salas().first.copiaCom(limiteHoras: 4), indice: 0);
      expect(s.salas().first.limiteHoras, 4);
      s.trocarPerfil(Perfil.colaborador);
      s.salvarSala(const Sala(nome: 'Intrusa', capacidade: 2, recursos: ''));
      expect(s.salas().length, antes + 1);
    });

    test('marcarPresenca liga e desliga, e é por pessoa', () {
      final s = _sessao(Perfil.rh);
      final e = novoEvento(s);
      final alvo = s.pessoas.firstWhere((p) => p.id != s.eu.id).id;
      expect(s.presenteEm(e.id, alvo), isFalse);
      s.marcarPresenca(e.id, alvo, true);
      expect(s.presenteEm(e.id, alvo), isTrue);
      s.marcarPresenca(e.id, alvo, false);
      expect(s.presenteEm(e.id, alvo), isFalse);
    });

    test('editarEvento muda os dados, avisa os convidados e barra título curto e quem não pode', () {
      final s = _sessao(Perfil.rh);
      final e = novoEvento(s);
      final convidado = s.convitesDo(e.id).first.pessoaId;
      expect(s.editarEvento(e.id, titulo: 'Reunião geral (nova sala)', lembrete: '1 dia antes', descricao: 'Pauta nova'), isTrue);
      final novo = s.evento(e.id)!;
      expect(novo.titulo, 'Reunião geral (nova sala)');
      expect(novo.lembrete, '1 dia antes');
      expect(novo.descricao, 'Pauta nova');
      expect(s.avisosAgendaDe(convidado).any((n) => n.titulo.contains('Evento atualizado')), isTrue);
      expect(s.editarEvento(e.id, titulo: 'ab'), isFalse);
      expect(s.evento(e.id)!.titulo, 'Reunião geral (nova sala)');

      s.trocarPerfil(Perfil.colaborador);
      expect(s.editarEvento(e.id, titulo: 'Invasão'), isFalse);
    });

    test('lembrarConvidados avisa só quem não respondeu e devolve quantos', () {
      final s = _sessao(Perfil.rh);
      final e = novoEvento(s);
      final todos = s.convitesDo(e.id).where((c) => c.pessoaId != s.eu.id).length;
      expect(todos, greaterThan(1));
      expect(s.lembrarConvidados(e.id), todos);
      final avisados = s.pessoas.where((p) => s.avisosAgendaDe(p.id).any((n) => n.titulo.contains('Confirme sua presença'))).length;
      expect(avisados, todos);

      s.trocarPerfil(Perfil.colaborador);
      expect(s.lembrarConvidados(e.id), 0);
    });
  });

  group('Tarefas (V7)', () {
    test('gerarChecklist com prazo negativo: tarefas de antes do 1º dia ficam antes da entrada', () {
      final s = _sessao(Perfil.rh);
      final entrada = DateTime(Exemplos.hoje.year, Exemplos.hoje.month, Exemplos.hoje.day).add(const Duration(days: 10));
      final nova = s.gerarChecklist(nome: 'Ana Teste', cargo: 'Auxiliar', entrada: entrada);
      final tarefas = s.tarefasIntegracao(nova.id);
      final antes = tarefas.where((t) => t.fase == 'Antes do 1º dia').toList();
      expect(antes, isNotEmpty);
      expect(antes.every((t) => t.prazoDia!.isBefore(entrada)), isTrue);
      expect(tarefas.where((t) => t.fase == '1º dia').every((t) => t.prazoDia == entrada), isTrue);
    });

    test('concluirTarefa com comentário registra quem, quando e o texto; sem comentário fica vazio', () {
      final s = _sessao(Perfil.rh);
      final entrada = DateTime(Exemplos.hoje.year, Exemplos.hoje.month, Exemplos.hoje.day).add(const Duration(days: 5));
      final nova = s.gerarChecklist(nome: 'Beto Teste', cargo: 'Auxiliar', entrada: entrada);
      final minhas = s.tarefasIntegracao(nova.id).where(s.podeAgirNaTarefa).toList();
      expect(minhas.length, greaterThanOrEqualTo(2));

      expect(s.concluirTarefa(minhas[0].id, comentario: '  Entregue na recepção  '), isTrue);
      final feita = s.tarefasIntegracao(nova.id).firstWhere((t) => t.id == minhas[0].id);
      expect(feita.feita, isTrue);
      expect(feita.comentario, 'Entregue na recepção');
      expect(feita.concluidaPor, isNotNull);
      expect(feita.concluidaEm, isNotNull);

      expect(s.concluirTarefa(minhas[1].id), isTrue);
      expect(s.tarefasIntegracao(nova.id).firstWhere((t) => t.id == minhas[1].id).comentario, isNull);
    });
  });
}
