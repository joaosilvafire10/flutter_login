import 'package:flutter/material.dart';

import '../models/cadastro_model.dart';
import '../widgets/card_cadastro.dart';
import 'tela_cadastro.dart';
import 'tela_login.dart';

/// Tela principal — listagem de todos os cadastros realizados.
///
/// Responsabilidades:
///  1. Exibir a lista de [CadastroModel] cadastrados.
///  2. Menu na AppBar com ação "Novo Cadastro" e "Sair".
///  3. FAB para inclusão rápida de novos registros.
///  4. Navegar para [TelaCadastro] em modo edição pelo botão do card.
///  5. Remover registros com confirmação via [AlertDialog].
class TelaListagem extends StatefulWidget {
  const TelaListagem({super.key});

  @override
  State<TelaListagem> createState() => _TelaListagemState();
}

class _TelaListagemState extends State<TelaListagem> {
  // ─── Lista de cadastros ───────────────────────────────────────────────────
  // Fonte de verdade da tela. Toda alteração (add/edit/remove) passa por aqui.
  final List<CadastroModel> _cadastros = [];

  // ─── Navegação ────────────────────────────────────────────────────────────

  /// Abre [TelaCadastro] no modo criação e adiciona o resultado à lista.
  Future<void> _abrirTelaNovoCadastro() async {
    final resultado = await Navigator.of(context).push<CadastroModel>(
      MaterialPageRoute(builder: (_) => const TelaCadastro()),
    );

    // Resultado é null quando o usuário cancela pelo botão voltar
    if (resultado == null) return;

    setState(() => _cadastros.add(resultado));
    _exibirSnackBar('Cadastro realizado com sucesso!', Colors.green);
  }

  /// Abre [TelaCadastro] no modo edição e substitui o registro na lista.
  Future<void> _editarCadastro(CadastroModel cadastro) async {
    final resultado = await Navigator.of(context).push<CadastroModel>(
      MaterialPageRoute(
        builder: (_) => TelaCadastro(cadastroParaEditar: cadastro),
      ),
    );

    if (resultado == null) return;

    // Localiza o índice pelo id único e substitui o registro antigo
    final indice = _cadastros.indexWhere((c) => c.id == resultado.id);
    if (indice != -1) {
      setState(() => _cadastros[indice] = resultado);
    }

    _exibirSnackBar('Cadastro atualizado com sucesso!', Colors.blue);
  }

  /// Exibe um [AlertDialog] de confirmação antes de excluir um registro.
  Future<void> _confirmarExclusao(CadastroModel cadastro) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Confirmar Exclusão'),
            content: Text(
              'Deseja excluir o cadastro de "${cadastro.nome}"?\n'
              'Esta ação não pode ser desfeita.',
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                ),
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text(
                  'Excluir',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
    );

    if (confirmado != true) return;

    setState(() => _cadastros.removeWhere((c) => c.id == cadastro.id));
    _exibirSnackBar('Cadastro de "${cadastro.nome}" excluído.', Colors.red);
  }

  /// Exibe confirmação de logout e, se confirmado, retorna à [TelaLogin]
  /// limpando toda a pilha de navegação.
  Future<void> _confirmarLogout() async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Sair'),
            content: const Text('Deseja encerrar a sessão?'),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Sair'),
              ),
            ],
          ),
    );

    if (confirmado != true) return;

    if (!mounted) return;

    // Limpa toda a pilha e vai para o login
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const TelaLogin()),
      (route) => false,
    );
  }

  /// Exibe um [SnackBar] com uma mensagem e cor específicos.
  void _exibirSnackBar(String mensagem, Color cor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: cor,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Cadastros (${_cadastros.length})'),
        centerTitle: true,
        // ── Ações da AppBar ───────────────────────────────────────────────
        actions: [
          // Botão de inclusão rápida (ícone +) na AppBar
          IconButton(
            tooltip: 'Novo cadastro',
            icon: const Icon(Icons.person_add_outlined),
            onPressed: _abrirTelaNovoCadastro,
          ),
          // Menu de opções (três pontos)
          PopupMenuButton<_OpcaoMenu>(
            tooltip: 'Menu',
            icon: const Icon(Icons.more_vert),
            onSelected: (opcao) {
              switch (opcao) {
                case _OpcaoMenu.novoCadastro:
                  _abrirTelaNovoCadastro();
                case _OpcaoMenu.sair:
                  _confirmarLogout();
              }
            },
            itemBuilder:
                (_) => const [
                  PopupMenuItem(
                    value: _OpcaoMenu.novoCadastro,
                    child: ListTile(
                      leading: Icon(Icons.person_add_outlined),
                      title: Text('Novo Cadastro'),
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                    ),
                  ),
                  PopupMenuDivider(),
                  PopupMenuItem(
                    value: _OpcaoMenu.sair,
                    child: ListTile(
                      leading: Icon(Icons.logout, color: Colors.redAccent),
                      title: Text(
                        'Sair',
                        style: TextStyle(color: Colors.redAccent),
                      ),
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                    ),
                  ),
                ],
          ),
        ],
      ),
      body: _cadastros.isEmpty ? _construirEstadoVazio() : _construirLista(),

      // FAB para inclusão rápida — fica flutuante sobre a lista
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirTelaNovoCadastro,
        icon: const Icon(Icons.person_add_outlined),
        label: const Text('Novo Cadastro'),
        tooltip: 'Adicionar novo cadastro',
      ),
    );
  }

  // ─── Construtores de seções ───────────────────────────────────────────────

  /// Exibido quando a lista está vazia — orienta o usuário a criar o primeiro.
  Widget _construirEstadoVazio() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.person_search_outlined,
            size: 80,
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'Nenhum cadastro ainda.',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Use o botão "+" ou "Novo Cadastro" para começar.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.outline,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// Constrói a lista de cards — exibe o mais recente no topo.
  Widget _construirLista() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88), // espaço para FAB
      itemCount: _cadastros.length,
      itemBuilder: (context, index) {
        // Inverte a ordem para exibir o registro mais recente no topo
        final indiceExibido = _cadastros.length - index;
        final cadastro = _cadastros[_cadastros.length - 1 - index];

        return CardCadastro(
          cadastro: cadastro,
          indice: indiceExibido,
          onEditar: () => _editarCadastro(cadastro),
          onExcluir: () => _confirmarExclusao(cadastro),
        );
      },
    );
  }
}

// ─── Enum de opções do menu ───────────────────────────────────────────────────

/// Opções disponíveis no [PopupMenuButton] da AppBar.
enum _OpcaoMenu { novoCadastro, sair }
