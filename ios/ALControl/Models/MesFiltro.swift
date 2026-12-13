import Foundation

/// Filtro por mês (com base na data de ENTRADA) ou "todos os meses".
enum MesFiltro: Hashable, Identifiable {
    case todos
    case mes(ano: Int, mes: Int)

    var id: Self { self }

    /// Cria o filtro correspondente ao mês de uma data.
    static func de(_ data: Date) -> MesFiltro {
        let c = Calendar.current.dateComponents([.year, .month], from: data)
        return .mes(ano: c.year ?? 0, mes: c.month ?? 1)
    }

    /// Indica se a data pertence ao filtro.
    func contem(_ data: Date) -> Bool {
        switch self {
        case .todos: return true
        case .mes:   return MesFiltro.de(data) == self
        }
    }

    /// Texto para mostrar na UI (ex.: "Novembro de 2026").
    var titulo: String {
        switch self {
        case .todos:
            return "Todos os meses"
        case let .mes(ano, mes):
            let data = Calendar.current.date(from: DateComponents(year: ano, month: mes, day: 1)) ?? .now
            let texto = data.formatted(.dateTime.month(.wide).year().locale(.pt))
            return texto.prefix(1).uppercased() + texto.dropFirst()
        }
    }

    /// Chave para ordenar meses cronologicamente.
    private var chave: Int {
        switch self {
        case .todos: return Int.max
        case let .mes(ano, mes): return ano * 12 + mes
        }
    }

    /// Opções do menu: "Todos" + meses existentes nas reservas (mais recente primeiro).
    /// Mantém sempre o filtro atual disponível, mesmo que já não tenha reservas.
    static func opcoes(para reservas: [Reserva], atual: MesFiltro) -> [MesFiltro] {
        var meses = Set(reservas.map { MesFiltro.de($0.entrada) })
        if atual != .todos { meses.insert(atual) }
        return [.todos] + meses.sorted { $0.chave > $1.chave }
    }
}
