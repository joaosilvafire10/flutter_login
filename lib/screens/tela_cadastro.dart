import 'package:flutter/material.dart';

import '../models/cadastro_model.dart';
import '../validators/form_validators.dart';
import '../utils/input_formatters.dart';
import '../widgets/campo_formulario.dart';

/// Tela de cadastro/edição de um registro.
///
/// Opera em dois modos:
/// - **Criação**: [cadastroParaEditar] é `null` → formulário em branco.
/// - **Edição**: [cadastroParaEditar] preenchido → campos pré-carregados
///   com os dados anteriores.
///
/// Ao confirmar, faz `Navigator.pop` devolvendo o [CadastroModel] salvo.
class TelaCadastro extends StatefulWidget {
  /// Registro a editar. Se `null`, a tela opera em modo de criação.
  final CadastroModel? cadastroParaEditar;

  const TelaCadastro({super.key, this.cadastroParaEditar});

  @override
  State<TelaCadastro> createState() => _TelaCadastroState();
}

class _TelaCadastroState extends State<TelaCadastro> {
  // ─── Chave global do formulário ───────────────────────────────────────────
  final _formKey = GlobalKey<FormState>();

  // ─── Controladores de texto ───────────────────────────────────────────────
  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _cpfController = TextEditingController();
  final _telefoneController = TextEditingController();

  /// Retorna `true` quando a tela está editando um registro existente.
  bool get _modoEdicao => widget.cadastroParaEditar != null;

  // ─── Ciclo de vida ────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    // Se estiver em modo edição, pré-carrega os campos com os dados anteriores
    final c = widget.cadastroParaEditar;
    if (c != null) {
      _nomeController.text = c.nome;
      _emailController.text = c.email;
      _cpfController.text = c.cpf;
      _telefoneController.text = c.telefone;
    }
  }

  @override
  void dispose() {
    // Libera os controllers da memória ao sair da tela
    _nomeController.dispose();
    _emailController.dispose();
    _cpfController.dispose();
    _telefoneController.dispose();
    super.dispose();
  }

  // ─── Handlers ─────────────────────────────────────────────────────────────

  /// Valida o formulário e devolve o [CadastroModel] via [Navigator.pop].
  ///
  /// - Em **criação**: gera um novo `id` via timestamp.
  /// - Em **edição**: preserva o `id` original via `copyWith`.
  void _submeterFormulario() {
    final formularioValido = _formKey.currentState?.validate() ?? false;
    if (!formularioValido) return;

    final CadastroModel resultado;

    if (_modoEdicao) {
      // Preserva o id e atualiza somente os campos alterados
      resultado = widget.cadastroParaEditar!.copyWith(
        nome: _nomeController.text.trim(),
        email: _emailController.text.trim(),
        cpf: _cpfController.text.trim(),
        telefone: _telefoneController.text.trim(),
      );
    } else {
      // Cria um novo registro com id único baseado em timestamp
      resultado = CadastroModel(
        id: DateTime.now().microsecondsSinceEpoch,
        nome: _nomeController.text.trim(),
        email: _emailController.text.trim(),
        cpf: _cpfController.text.trim(),
        telefone: _telefoneController.text.trim(),
      );
    }

    // Devolve o resultado para a tela anterior (TelaListagem)
    Navigator.of(context).pop(resultado);
  }

  /// Limpa os campos sem fechar a tela (somente disponível no modo criação).
  void _limparFormulario() {
    _formKey.currentState?.reset();
    _nomeController.clear();
    _emailController.clear();
    _cpfController.clear();
    _telefoneController.clear();

    // Limpa o estado interno dos formatadores de máscara
    InputFormatters.cpf.clear();
    InputFormatters.telefone.clear();
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Título dinâmico conforme o modo de operação
        title: Text(_modoEdicao ? 'Editar Cadastro' : 'Novo Cadastro'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: _construirFormulario(),
      ),
    );
  }

  // ─── Construtor do formulário ─────────────────────────────────────────────

  /// Constrói o formulário com todos os campos e botões de ação.
  Widget _construirFormulario() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Título da seção
          Text(
            _modoEdicao ? 'Alterar informações' : 'Preencha os dados',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          // ── Campo: Nome ───────────────────────────────────────────────
          CampoFormulario(
            controller: _nomeController,
            label: 'Nome',
            hint: 'Ex.: João da Silva',
            icon: Icons.person_outline,
            validator: validarNome,
            maxLength: 150,
            textCapitalization: TextCapitalization.words,
          ),

          const SizedBox(height: 16),

          // ── Campo: E-mail ─────────────────────────────────────────────
          CampoFormulario(
            controller: _emailController,
            label: 'E-mail',
            hint: 'Ex.: joao@email.com',
            icon: Icons.email_outlined,
            validator: validarEmail,
            keyboardType: TextInputType.emailAddress,
          ),

          const SizedBox(height: 16),

          // ── Campo: CPF ────────────────────────────────────────────────
          CampoFormulario(
            controller: _cpfController,
            label: 'CPF',
            hint: '000.000.000-00',
            icon: Icons.credit_card_outlined,
            validator: validarCpf,
            keyboardType: TextInputType.number,
            inputFormatters: [InputFormatters.cpf],
          ),

          const SizedBox(height: 16),

          // ── Campo: Telefone ───────────────────────────────────────────
          CampoFormulario(
            controller: _telefoneController,
            label: 'Telefone',
            hint: '(00) 00000-0000',
            icon: Icons.phone_outlined,
            validator: validarTelefone,
            keyboardType: TextInputType.phone,
            inputFormatters: [InputFormatters.telefone],
          ),

          const SizedBox(height: 28),

          // ── Botão principal: Salvar / Cadastrar ───────────────────────
          ElevatedButton.icon(
            onPressed: _submeterFormulario,
            icon: Icon(_modoEdicao ? Icons.check_outlined : Icons.save_outlined),
            label: Text(_modoEdicao ? 'Salvar Alterações' : 'Cadastrar'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          // ── Botão secundário: Limpar (somente no modo criação) ────────
          if (!_modoEdicao) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _limparFormulario,
              icon: const Icon(Icons.clear_outlined),
              label: const Text('Limpar Campos'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
