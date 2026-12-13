import Foundation
import SwiftData

/// Uma reserva de Alojamento Local.
/// Todos os valores são os registados diretamente — sem taxas, impostos ou comissões.
@Model
final class Reserva {
    var nome: String
    var numPessoas: Int
    var entrada: Date
    var saida: Date
    /// Valor inteiro em euros, tal como registado.
    var pagamento: Int
    /// `true` quando o pagamento já foi recebido.
    var pago: Bool
    var notas: String
    var criadaEm: Date

    init(nome: String,
         numPessoas: Int,
         entrada: Date,
         saida: Date,
         pagamento: Int,
         pago: Bool = false,
         notas: String = "") {
        self.nome = nome
        self.numPessoas = numPessoas
        self.entrada = entrada
        self.saida = saida
        self.pagamento = pagamento
        self.pago = pago
        self.notas = notas
        self.criadaEm = .now
    }

    /// Número de noites entre entrada e saída (por dia de calendário).
    var noites: Int {
        let cal = Calendar.current
        let dias = cal.dateComponents([.day],
                                      from: cal.startOfDay(for: entrada),
                                      to: cal.startOfDay(for: saida)).day ?? 0
        return max(0, dias)
    }
}
