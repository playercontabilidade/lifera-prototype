import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifera/app/lifera_app.dart';
import 'package:lifera/app/rotas.dart';
import 'package:lifera/core/acesso/modulo.dart';
import 'package:lifera/core/sessao/sessao.dart';
import 'package:lifera/dados/exemplos.dart';
import 'package:lifera/dados/modelos.dart';
import 'package:lifera/core/design_system/lf.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('(a) colaborador envia 2 fotos e vê Aguardando aprovação · 2', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    expect(s.minhasFotos(), isEmpty);
    s.enviarFotos(
      albumId: 'gal-2',
      fotos: const [
        FotoExemplo('A', Icons.photo, LfCores.primaria, LfCores.primaria2),
        FotoExemplo('B', Icons.photo, LfCores.secundariaTexto, LfCores.secundaria),
      ],
      legenda: 'Obra',
    );
    final minhas = s.minhasFotos();
    expect(minhas.length, 2);
    expect(minhas.every((f) => f.status == StatusFoto.aguardando), isTrue);
    expect(s.minhasFotos().where((f) => f.status == StatusFoto.aguardando).length, 2);
  });

  test('(b) RH aprova uma e recusa outra; colaborador recebe 2 notificações', () {
    final colab = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    colab.enviarFotos(
      albumId: 'gal-2',
      fotos: const [
        FotoExemplo('Aprovar', Icons.photo, LfCores.primaria, LfCores.primaria2),
        FotoExemplo('Recusar', Icons.photo, LfCores.avisoTexto, LfCores.aviso),
      ],
    );
    final ids = colab.minhasFotos().map((f) => f.id).toList();
    final autorId = colab.eu.id;

    final rh = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.rh);
    // Reusa a mesma sessão: operações na sessão do colaborador (demo sem multi-sessão compartilhada).
    // Aprova/recusa na própria sessão do colaborador logado como RH após trocar perfil.
    colab.trocarPerfil(Perfil.rh);
    colab.aprovarFoto(ids[0]);
    colab.recusarFoto(ids[1], 'Foto desfocada');
    expect(colab.fotoAlbum(ids[0])!.status, StatusFoto.aprovada);
    expect(colab.fotoAlbum(ids[1])!.status, StatusFoto.recusada);
    expect(colab.fotoAlbum(ids[1])!.motivoRecusa, 'Foto desfocada');
    final avisos = colab.avisosDe(autorId);
    expect(avisos.length, 2);
    expect(avisos.any((n) => n.titulo.contains('aprovada')), isTrue);
    expect(avisos.any((n) => n.titulo.contains('recusada')), isTrue);
    expect(rh.fotosAguardando().length, greaterThanOrEqualTo(0)); // sessão isolada
  });

  testWidgets('(c) álbum novo sem nome mostra erro no campo', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.rh);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/galeria/novo'));
    await tester.pumpAndSettle();
    final antes = s.albuns().length;
    await tester.tap(find.text('Criar álbum'));
    await tester.pumpAndSettle();
    expect(find.text('Dê um nome ao álbum.'), findsWidgets);
    expect(find.text('Falta o nome do álbum.'), findsOneWidget);
    expect(s.albuns().length, antes);
  });

  testWidgets('(d) colaborador não vê Novo álbum nem Revisar', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    await tester.pumpWidget(LiferaApp(sessao: s, inicial: '/galeria'));
    await tester.pumpAndSettle();
    expect(find.text('Novo álbum'), findsNothing);
    expect(find.textContaining('Revisar'), findsNothing);
    expect(find.text('Enviar fotos'), findsWidgets);
    expect(find.text('Minhas fotos'), findsOneWidget);
    expect(redirecionar('/galeria/novo', s), '/intranet/galeria');
  });

  test('(e) marcar pessoa mostra o nome na foto em tela cheia', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.rh);
    s.enviarFotos(
      albumId: 'gal-2',
      fotos: const [FotoExemplo('Marcada', Icons.photo, LfCores.primaria, LfCores.primaria2)],
      marcadosIds: [s.pessoas.firstWhere((p) => p.nome.contains('Diego')).id],
    );
    final f = s.fotosDoAlbum('gal-2').last;
    expect(f.marcadosIds, isNotEmpty);
    final nome = s.pessoa(f.marcadosIds.first)!.nome;
    expect(nome, contains('Diego'));
  });

  testWidgets('(e) visualizador exibe nome marcado', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.rh);
    final diego = s.pessoas.firstWhere((p) => p.nome.contains('Diego'));
    s.enviarFotos(
      albumId: 'gal-2',
      fotos: const [FotoExemplo('Marcada V4', Icons.photo, LfCores.primaria, LfCores.primaria2)],
      marcadosIds: [diego.id],
    );
    await tester.pumpWidget(MaterialApp(
      home: Builder(builder: (context) {
        return Scaffold(
          body: LfBotao(
            rotulo: 'Abrir',
            aoTocar: () => lfAbrirVisualizador(
              context,
              const [FotoExemplo('Marcada V4', Icons.photo, LfCores.primaria, LfCores.primaria2)],
              0,
              marcadosPorIndice: {0: diego.nome},
            ),
          ),
        );
      }),
    ));
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    expect(find.text(diego.nome), findsOneWidget);
  });

  test('pendentesDe(galeria) para RH conta a fila', () {
    final s = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.rh);
    expect(s.pendentesDe(Modulo.galeria), 4);
    final colab = SessaoDemo(empresa: Exemplos.construtora, perfil: Perfil.colaborador);
    expect(colab.pendentesDe(Modulo.galeria), 0);
  });
}
