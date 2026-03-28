/// Modelo que representa um cadastro de usuário.
///
/// Contém os quatro campos coletados no formulário:
/// [nome], [email], [cpf] e [telefone].
/// Cada instância possui um [id] único gerado automaticamente.
class CadastroModel {
  // ─── Atributos ────────────────────────────────────────────────────────────

  /// Identificador único do cadastro (gerado via DateTime.now().microsecondsSinceEpoch).
  final int id;

  /// Nome completo do usuário (máximo 150 caracteres).
  final String nome;

  /// Endereço de e-mail válido do usuário.
  final String email;

  /// CPF formatado (ex.: 000.000.000-00).
  final String cpf;

  /// Telefone formatado (ex.: (00) 00000-0000).
  final String telefone;

  // ─── Construtor ───────────────────────────────────────────────────────────

  /// Cria um [CadastroModel] com todos os campos obrigatórios.
  const CadastroModel({
    required this.id,
    required this.nome,
    required this.email,
    required this.cpf,
    required this.telefone,
  });

  // ─── copyWith ─────────────────────────────────────────────────────────────

  /// Retorna uma cópia do modelo com os campos informados substituídos.
  ///
  /// Útil para edição: preserva o [id] original e atualiza apenas
  /// os campos que foram alterados no formulário.
  CadastroModel copyWith({
    String? nome,
    String? email,
    String? cpf,
    String? telefone,
  }) {
    return CadastroModel(
      id: id, // mantém o mesmo identificador
      nome: nome ?? this.nome,
      email: email ?? this.email,
      cpf: cpf ?? this.cpf,
      telefone: telefone ?? this.telefone,
    );
  }
}
