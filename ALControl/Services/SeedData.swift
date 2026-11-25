import Foundation
import SwiftData

/// Dados de exemplo (datas relativas ao mês atual) para testar filtros,
/// ordenação, marcação de pagamento e estatísticas.
enum SeedData {

    static func inserir(em context: ModelContext) {
        amostras().forEach { context.insert($0) }
    }

    static func amostras() -> [Reserva] {
        [
            Reserva(nome: "Família Silva", numPessoas: 4, entrada: dia(-2, 10), saida: dia(-2, 14),
                    pagamento: 520, pago: true, notas: "Chegada tarde, deixar chave no cofre."),
            Reserva(nome: "Hans Müller", numPessoas: 2, entrada: dia(-1, 3), saida: dia(-1, 8),
                    pagamento: 640, pago: true),
            Reserva(nome: "Sophie Martin", numPessoas: 3, entrada: dia(-1, 20), saida: dia(-1, 24),
                    pagamento: 480, pago: true, notas: "Pede berço de viagem."),
            Reserva(nome: "João & Ana", numPessoas: 2, entrada: dia(0, 2), saida: dia(0, 5),
                    pagamento: 330, pago: true),
            Reserva(nome: "Emma Johnson", numPessoas: 5, entrada: dia(0, 12), saida: dia(0, 19),
                    pagamento: 1150, pago: false, notas: "Grupo de amigas. Check-in às 16h."),
            Reserva(nome: "Carlos Mendes", numPessoas: 2, entrada: dia(0, 24), saida: dia(0, 27),
                    pagamento: 290, pago: false),
            Reserva(nome: "Lucía Fernández", numPessoas: 4, entrada: dia(1, 6), saida: dia(1, 13),
                    pagamento: 980, pago: false, notas: "Sinal por transferência pendente."),
            Reserva(nome: "Tom & Jerry Ltd.", numPessoas: 6, entrada: dia(1, 18), saida: dia(1, 22),
                    pagamento: 760, pago: false)
        ]
    }

    /// Data no dia `dia` do mês (atual + `mesOffset`).
    private static func dia(_ mesOffset: Int, _ dia: Int) -> Date {
        let cal = Calendar.current
        let base = cal.date(from: cal.dateComponents([.year, .month], from: .now))!
        let mes = cal.date(byAdding: .month, value: mesOffset, to: base)!
        return cal.date(byAdding: .day, value: dia - 1, to: mes)!
    }

    /// Contentor em memória com exemplos — para Previews.
    @MainActor
    static var previewContainer: ModelContainer {
        let container = try! ModelContainer(
            for: Reserva.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        inserir(em: container.mainContext)
        return container
    }
}
