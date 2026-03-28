import 'package:flutter/material.dart';
import 'tela_listagem.dart';

/// Credenciais fixas para esta versão do aplicativo.
///
/// Em uma versão de produção, a autenticação seria feita via API ou banco.
const String _usuarioValido = 'admin';
const String _senhaValida = '1234';

/// Tela de login da aplicação.
///
/// Responsabilidades:
///  1. Coletar usuário e senha.
///  2. Validar contra as credenciais fixas.
///  3. Após autenticação bem-sucedida, navegar para [TelaListagem] limpando
///     toda a pilha de navegação (sem possibilidade de voltar ao login).
class TelaLogin extends StatefulWidget {
  const TelaLogin({super.key});

  @override
  State<TelaLogin> createState() => _TelaLoginState();
}

class _TelaLoginState extends State<TelaLogin> {
  // ─── Chave do formulário ──────────────────────────────────────────────────
  final _formKey = GlobalKey<FormState>();

  // ─── Controllers ─────────────────────────────────────────────────────────
  final _usuarioController = TextEditingController();
  final _senhaController = TextEditingController();

  // ─── Estado local ─────────────────────────────────────────────────────────
  /// Controla a visibilidade do texto da senha (olhinho).
  bool _senhaVisivel = false;

  /// Indica se o login está em andamento (evita duplo toque).
  bool _carregando = false;

  // ─── Ciclo de vida ────────────────────────────────────────────────────────

  @override
  void dispose() {
    _usuarioController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  // ─── Handlers ─────────────────────────────────────────────────────────────

  /// Valida o formulário e authentica o usuário.
  ///
  /// Em caso de sucesso, navega para [TelaListagem] com
  /// `pushAndRemoveUntil` para limpar toda a pilha de navegação.
  Future<void> _entrar() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    // Simula um breve processamento para feedback visual
    setState(() => _carregando = true);
    await Future.delayed(const Duration(milliseconds: 600));

    final usuario = _usuarioController.text.trim();
    final senha = _senhaController.text;

    // Verifica as credenciais fixas
    final credenciaisValidas =
        usuario == _usuarioValido && senha == _senhaValida;

    if (!mounted) return;
    setState(() => _carregando = false);

    if (credenciaisValidas) {
      // Navega para a tela principal e REMOVE toda a pilha anterior.
      // Isso impede que o botão "Voltar" retorne à tela de login.
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const TelaListagem()),
        (route) => false, // Remove todas as rotas anteriores
      );
    } else {
      // Exibe mensagem de erro sem redirecionar
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Usuário ou senha incorretos.'),
          backgroundColor: Colors.redAccent,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      // Fundo com gradiente suave para visual premium
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colorScheme.primaryContainer,
              colorScheme.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── Ícone / Logo ──────────────────────────────────────────
                  CircleAvatar(
                    radius: 44,
                    backgroundColor: colorScheme.primary,
                    child: const Icon(
                      Icons.lock_outline,
                      size: 48,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Título ────────────────────────────────────────────────
                  Text(
                    'Bem-vindo',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    'Faça login para continuar',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colorScheme.outline,
                    ),
                  ),

                  const SizedBox(height: 36),

                  // ── Card com o formulário ─────────────────────────────────
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // ── Campo: Usuário ────────────────────────────
                            TextFormField(
                              controller: _usuarioController,
                              // Identificador único para testes
                              key: const Key('campo_usuario'),
                              decoration: InputDecoration(
                                labelText: 'Usuário',
                                hintText: 'Digite seu usuário',
                                prefixIcon:
                                    const Icon(Icons.person_outline),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: colorScheme.primary,
                                    width: 2,
                                  ),
                                ),
                              ),
                              textInputAction: TextInputAction.next,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Informe o usuário.';
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 16),

                            // ── Campo: Senha ──────────────────────────────
                            TextFormField(
                              controller: _senhaController,
                              key: const Key('campo_senha'),
                              obscureText: !_senhaVisivel,
                              decoration: InputDecoration(
                                labelText: 'Senha',
                                hintText: 'Digite sua senha',
                                prefixIcon: const Icon(Icons.lock_outline),
                                // Botão para mostrar/ocultar a senha
                                suffixIcon: IconButton(
                                  tooltip:
                                      _senhaVisivel
                                          ? 'Ocultar senha'
                                          : 'Mostrar senha',
                                  icon: Icon(
                                    _senhaVisivel
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                  ),
                                  onPressed: () => setState(
                                    () => _senhaVisivel = !_senhaVisivel,
                                  ),
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: colorScheme.primary,
                                    width: 2,
                                  ),
                                ),
                              ),
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _entrar(),
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return 'Informe a senha.';
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 28),

                            // ── Botão Entrar ──────────────────────────────
                            SizedBox(
                              height: 52,
                              child: ElevatedButton(
                                key: const Key('botao_entrar'),
                                onPressed: _carregando ? null : _entrar,
                                style: ElevatedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  textStyle: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                child:
                                    _carregando
                                        ? const SizedBox(
                                          height: 22,
                                          width: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.5,
                                            color: Colors.white,
                                          ),
                                        )
                                        : const Text('Entrar'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Dica de acesso (versão de desenvolvimento) ────────────
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 16,
                          color: colorScheme.outline,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Usuário: admin  •  Senha: 1234',
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(
                            color: colorScheme.outline,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
