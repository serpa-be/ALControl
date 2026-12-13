import Foundation

// MARK: - Ordenação

enum CampoOrdenacao: String, CaseIterable, Identifiable {
    case entrada = "Entrada"
    case pagamento = "Pagamento"
    var id: Self { self }
}

struct Ordenacao: Hashable {
    var campo: CampoOrdenacao = .entrada
    var crescente: Bool = true

    /// Rótulo da direção, adaptado ao campo escolhido.
    func rotulo(crescente: Bool) -> String {
        switch campo {
        case .entrada:   return crescente ? "Mais próxima primeiro" : "Mais recente primeiro"
        case .pagamento: return crescente ? "Crescente" : "Decrescente"
        }
    }

    var resumo: String { "\(campo.rawValue) · \(rotulo(crescente: crescente))" }
}

// MARK: - Filtro + ordenação

enum ReservasQuery {
    /// Filtra por mês (data de entrada) e ordena.
    static func aplicar(_ reservas: [Reserva], mes: MesFiltro, ordenacao: Ordenacao) -> [Reserva] {
        reservas
            .filter { mes.contem($0.entrada) }
            .sorted { a, b in
                switch ordenacao.campo {
                case .entrada:
                    if a.entrada != b.entrada {
                        return ordenacao.crescente ? a.entrada < b.entrada : a.entrada > b.entrada
                    }
                case .pagamento:
                    if a.pagamento != b.pagamento {
                        return ordenacao.crescente ? a.pagamento < b.pagamento : a.pagamento > b.pagamento
                    }
                }
                // Desempate estável por nome.
                return a.nome.localizedCompare(b.nome) == .orderedAscending
            }
    }
}

// MARK: - Estatísticas

/// Ponto do gráfico mensal (por mês de entrada).
struct PontoMensal: Identifiable {
    let mes: Date
    let recebido: Int
    let pendente: Int
    var id: Date { mes }
}

/// Estatísticas calculadas dinamicamente — soma direta, sem taxas.
struct Estatisticas {
    let numReservas: Int
    let total: Int
    let recebido: Int
    let pendente: Int
    let totalPessoas: Int
    let totalNoites: Int
    let media: Double
    let pontosMensais: [PontoMensal]

    init(reservas: [Reserva]) {
        numReservas = reservas.count
        total = reservas.reduce(0) { $0 + $1.pagamento }
        recebido = reservas.filter(\.pago).reduce(0) { $0 + $1.pagamento }
        pendente = total - recebido
        totalPessoas = reservas.reduce(0) { $0 + $1.numPessoas }
        totalNoites = reservas.reduce(0) { $0 + $1.noites }
        media = reservas.isEmpty ? 0 : Double(total) / Double(reservas.count)

        // Agrupa por mês de entrada para o gráfico de barras.
        let cal = Calendar.current
        let grupos = Dictionary(grouping: reservas) {
            cal.date(from: cal.dateComponents([.year, .month], from: $0.entrada)) ?? $0.entrada
        }
        pontosMensais = grupos
            .map { mes, itens in
                PontoMensal(mes: mes,
                            recebido: itens.filter(\.pago).reduce(0) { $0 + $1.pagamento },
                            pendente: itens.filter { !$0.pago }.reduce(0) { $0 + $1.pagamento })
            }
            .sorted { $0.mes < $1.mes }
    }
}
