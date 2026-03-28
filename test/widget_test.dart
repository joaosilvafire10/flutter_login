import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meu_app/main.dart';
import 'package:meu_app/models/cadastro_model.dart';
import 'package:meu_app/validators/form_validators.dart';
import 'package:meu_app/screens/tela_login.dart';
import 'package:meu_app/screens/tela_cadastro.dart';
import 'package:meu_app/screens/tela_listagem.dart';
import 'package:meu_app/widgets/card_cadastro.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Helpers de teste
// ─────────────────────────────────────────────────────────────────────────────

/// Monta o [MeuApp] completo (inicia em TelaLogin).
Future<void> iniciarApp(WidgetTester tester) async {
  await tester.pumpWidget(const MeuApp());
  await tester.pumpAndSettle();
}

/// Realiza o fluxo de login com as credenciais fornecidas.
Future<void> fazerLogin(
  WidgetTester tester, {
  String usuario = 'admin',
  String senha = '1234',
}) async {
  await tester.enterText(find.byKey(const Key('campo_usuario')), usuario);
  await tester.enterText(find.byKey(const Key('campo_senha')), senha);
  await tester.tap(find.byKey(const Key('botao_entrar')));
  // Aguarda animações + atraso simulado de 600ms do login
  await tester.pumpAndSettle(const Duration(seconds: 1));
}

/// Cria um [CadastroModel] com dados de teste.
CadastroModel criarCadastroFake({
  int id = 1,
  String nome = 'João Silva',
  String email = 'joao@email.com',
  String cpf = '529.982.247-25',
  String telefone = '(11) 91234-5678',
}) => CadastroModel(
  id: id,
  nome: nome,
  email: email,
  cpf: cpf,
  telefone: telefone,
);

// ─────────────────────────────────────────────────────────────────────────────
// Grupo 1 — Modelo: CadastroModel
// ─────────────────────────────────────────────────────────────────────────────

void main() {
  group('CadastroModel', () {
    test('deve armazenar os campos corretamente', () {
      final cadastro = criarCadastroFake();
      expect(cadastro.id, equals(1));
      expect(cadastro.nome, equals('João Silva'));
      expect(cadastro.email, equals('joao@email.com'));
      expect(cadastro.cpf, equals('529.982.247-25'));
      expect(cadastro.telefone, equals('(11) 91234-5678'));
    });

    test('copyWith deve preservar o id e atualizar somente os campos fornecidos', () {
      final original = criarCadastroFake();
      final alterado = original.copyWith(nome: 'Maria Souza');
      expect(alterado.id, equals(original.id));
      expect(alterado.nome, equals('Maria Souza'));
      expect(alterado.email, equals(original.email));
      expect(alterado.cpf, equals(original.cpf));
      expect(alterado.telefone, equals(original.telefone));
    });

    test('copyWith sem argumentos deve retornar cópia idêntica', () {
      final original = criarCadastroFake();
      final copia = original.copyWith();
      expect(copia.id, equals(original.id));
      expect(copia.nome, equals(original.nome));
      expect(copia.email, equals(original.email));
      expect(copia.cpf, equals(original.cpf));
      expect(copia.telefone, equals(original.telefone));
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // Grupo 2 — Validadores: form_validators
  // ─────────────────────────────────────────────────────────────────────────

  group('validarNome', () {
    test('retorna null para nome válido', () {
      expect(validarNome('João da Silva'), isNull);
    });
    test('retorna erro para campo vazio', () {
      expect(validarNome(''), isNotNull);
      expect(validarNome(null), isNotNull);
      expect(validarNome('   '), isNotNull);
    });
    test('retorna erro para mais de 150 caracteres', () {
      expect(validarNome('A' * 151), isNotNull);
    });
    test('aceita exatamente 150 caracteres', () {
      expect(validarNome('A' * 150), isNull);
    });
  });

  group('validarEmail', () {
    test('retorna null para e-mail válido', () {
      expect(validarEmail('joao@email.com'), isNull);
      // Formato com + no local-part e TLD de dois caracteres
      expect(validarEmail('user+tag@empresa.br'), isNull);
    });
    test('retorna erro para campo vazio', () {
      expect(validarEmail(''), isNotNull);
      expect(validarEmail(null), isNotNull);
    });
    test('retorna erro para e-mail sem @', () {
      expect(validarEmail('joaoemail.com'), isNotNull);
    });
    test('retorna erro para e-mail sem domínio', () {
      expect(validarEmail('joao@'), isNotNull);
    });
  });

  group('validarCpf', () {
    const cpfValido = '529.982.247-25';
    test('retorna null para CPF válido com máscara', () {
      expect(validarCpf(cpfValido), isNull);
    });
    test('retorna null para CPF válido sem formatação', () {
      expect(validarCpf('52998224725'), isNull);
    });
    test('retorna erro para campo vazio', () {
      expect(validarCpf(''), isNotNull);
      expect(validarCpf(null), isNotNull);
    });
    test('retorna erro para sequência repetida', () {
      expect(validarCpf('111.111.111-11'), isNotNull);
    });
    test('retorna erro para CPF com menos de 11 dígitos', () {
      expect(validarCpf('123.456.789'), isNotNull);
    });
    test('retorna erro para CPF com dígitos verificadores errados', () {
      expect(validarCpf('529.982.247-52'), isNotNull);
    });
  });

  group('validarTelefone', () {
    test('retorna null para celular válido com DDD', () {
      expect(validarTelefone('(11) 91234-5678'), isNull);
    });
    test('retorna null para celular válido sem formatação', () {
      expect(validarTelefone('11912345678'), isNull);
    });
    test('retorna erro para campo vazio', () {
      expect(validarTelefone(''), isNotNull);
      expect(validarTelefone(null), isNotNull);
    });
    test('retorna erro para número com menos de 11 dígitos', () {
      expect(validarTelefone('(11) 9123-5678'), isNotNull);
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // Grupo 3 — Widget: TelaLogin
  // ─────────────────────────────────────────────────────────────────────────

  group('TelaLogin', () {
    testWidgets('exibe os campos de usuário, senha e o botão Entrar', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: TelaLogin()));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('campo_usuario')), findsOneWidget);
      expect(find.byKey(const Key('campo_senha')), findsOneWidget);
      expect(find.byKey(const Key('botao_entrar')), findsOneWidget);
    });

    testWidgets('exibe erros de validação ao tentar entrar com campos vazios',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: TelaLogin()));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('botao_entrar')));
      await tester.pumpAndSettle();

      expect(find.text('Informe o usuário.'), findsOneWidget);
      expect(find.text('Informe a senha.'), findsOneWidget);
    });

    testWidgets('exibe SnackBar de erro para credenciais incorretas', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: TelaLogin()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('campo_usuario')), 'errado');
      await tester.enterText(find.byKey(const Key('campo_senha')), 'errado');
      await tester.tap(find.byKey(const Key('botao_entrar')));
      await tester.pumpAndSettle(const Duration(seconds: 1));

      expect(find.text('Usuário ou senha incorretos.'), findsOneWidget);
    });

    testWidgets('o botão de visibilidade da senha alterna o estado', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: TelaLogin()));
      await tester.pumpAndSettle();

      // Senha inicialmente oculta — ícone "olhinho fechado"
      expect(find.byTooltip('Mostrar senha'), findsOneWidget);

      // Toca no olhinho para revelar a senha
      await tester.tap(find.byTooltip('Mostrar senha'));
      await tester.pumpAndSettle();

      // Agora deve mostrar o ícone de "ocultar"
      expect(find.byTooltip('Ocultar senha'), findsOneWidget);
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // Grupo 4 — Widget: TelaListagem
  // ─────────────────────────────────────────────────────────────────────────

  group('TelaListagem', () {
    testWidgets('exibe estado vazio quando não há cadastros', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: TelaListagem()));
      await tester.pumpAndSettle();
      expect(find.text('Nenhum cadastro ainda.'), findsOneWidget);
    });

    testWidgets('AppBar exibe contador zerado inicialmente', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: TelaListagem()));
      await tester.pumpAndSettle();
      expect(find.text('Cadastros (0)'), findsOneWidget);
    });

    testWidgets('exibe botão + na AppBar', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: TelaListagem()));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Novo cadastro'), findsOneWidget);
    });

    testWidgets('exibe FAB com label "Novo Cadastro"', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: TelaListagem()));
      await tester.pumpAndSettle();
      // O FAB e o menu têm o mesmo texto; verificamos com findsWidgets
      expect(find.text('Novo Cadastro'), findsWidgets);
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // Grupo 5 — Widget: TelaCadastro
  // ─────────────────────────────────────────────────────────────────────────

  group('TelaCadastro', () {
    testWidgets('exibe título "Novo Cadastro" no modo criação', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: TelaCadastro()));
      await tester.pumpAndSettle();
      expect(find.text('Novo Cadastro'), findsWidgets);
    });

    testWidgets('exibe título "Editar Cadastro" no modo edição', (tester) async {
      final cadastro = criarCadastroFake();
      await tester.pumpWidget(
        MaterialApp(home: TelaCadastro(cadastroParaEditar: cadastro)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Editar Cadastro'), findsOneWidget);
    });

    testWidgets('pré-carrega os campos com os dados do cadastro no modo edição',
        (tester) async {
      final cadastro = criarCadastroFake();
      await tester.pumpWidget(
        MaterialApp(home: TelaCadastro(cadastroParaEditar: cadastro)),
      );
      await tester.pumpAndSettle();
      expect(find.text('João Silva'), findsOneWidget);
      expect(find.text('joao@email.com'), findsOneWidget);
    });

    testWidgets('exibe erros de validação ao tentar salvar campos vazios',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: TelaCadastro()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cadastrar'));
      await tester.pumpAndSettle();
      expect(find.text('Por favor, informe o nome.'), findsOneWidget);
    });

    testWidgets('exibe botão "Limpar Campos" somente no modo criação', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: TelaCadastro()));
      await tester.pumpAndSettle();
      expect(find.text('Limpar Campos'), findsOneWidget);

      final cadastro = criarCadastroFake();
      await tester.pumpWidget(
        MaterialApp(home: TelaCadastro(cadastroParaEditar: cadastro)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Limpar Campos'), findsNothing);
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // Grupo 6 — Widget: CardCadastro
  // ─────────────────────────────────────────────────────────────────────────

  group('CardCadastro', () {
    Widget construirCard({VoidCallback? onEditar, VoidCallback? onExcluir}) {
      return MaterialApp(
        home: Scaffold(
          body: CardCadastro(
            cadastro: criarCadastroFake(),
            indice: 1,
            onEditar: onEditar ?? () {},
            onExcluir: onExcluir ?? () {},
          ),
        ),
      );
    }

    testWidgets('exibe todos os campos do cadastro', (tester) async {
      await tester.pumpWidget(construirCard());
      await tester.pumpAndSettle();
      expect(find.text('João Silva'), findsOneWidget);
      expect(find.text('joao@email.com'), findsOneWidget);
      expect(find.text('529.982.247-25'), findsOneWidget);
      expect(find.text('(11) 91234-5678'), findsOneWidget);
    });

    testWidgets('exibe o número do cadastro no cabeçalho', (tester) async {
      await tester.pumpWidget(construirCard());
      await tester.pumpAndSettle();
      expect(find.text('Cadastro #1'), findsOneWidget);
    });

    testWidgets('chama onEditar ao tocar no botão editar', (tester) async {
      var chamado = false;
      await tester.pumpWidget(construirCard(onEditar: () => chamado = true));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Editar cadastro'));
      await tester.pumpAndSettle();
      expect(chamado, isTrue);
    });

    testWidgets('chama onExcluir ao tocar no botão excluir', (tester) async {
      var chamado = false;
      await tester.pumpWidget(construirCard(onExcluir: () => chamado = true));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Excluir cadastro'));
      await tester.pumpAndSettle();
      expect(chamado, isTrue);
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // Grupo 7 — Fluxo integrado: MeuApp
  // ─────────────────────────────────────────────────────────────────────────

  group('MeuApp — fluxo integrado', () {
    testWidgets('app inicia na TelaLogin', (tester) async {
      await iniciarApp(tester);
      // Campos de login devem estar visíveis
      expect(find.byKey(const Key('campo_usuario')), findsOneWidget);
      expect(find.byKey(const Key('botao_entrar')), findsOneWidget);
    });

    testWidgets('login com credenciais corretas navega para TelaListagem',
        (tester) async {
      await iniciarApp(tester);
      await fazerLogin(tester);
      // Após login deve estar na TelaListagem
      expect(find.text('Cadastros (0)'), findsOneWidget);
    });

    testWidgets(
        'após login, o botão voltar não retorna para TelaLogin '
        '(pilha limpa)', (tester) async {
      await iniciarApp(tester);
      await fazerLogin(tester);

      // Tenta simular o botão "voltar" do sistema
      final NavigatorState navigator = tester.state(find.byType(Navigator));
      expect(navigator.canPop(), isFalse); // a pilha deve estar vazia
    });

    testWidgets('navega para TelaCadastro ao tocar no FAB', (tester) async {
      await iniciarApp(tester);
      await fazerLogin(tester);

      await tester.tap(find.text('Novo Cadastro').last);
      await tester.pumpAndSettle();
      expect(find.text('Preencha os dados'), findsOneWidget);
    });
  });
}
