import Foundation

extension Locale {
    /// Português de Portugal — usado em todas as formatações.
    static let pt = Locale(identifier: "pt_PT")
}

extension Int {
    /// Valor em euros sem casas decimais. Ex.: "1 250 €".
    var eur: String {
        formatted(.currency(code: "EUR").precision(.fractionLength(0)).locale(.pt))
    }
}

extension Double {
    /// Valor em euros com 2 casas decimais (usado na média).
    var eur2: String {
        formatted(.currency(code: "EUR").locale(.pt))
    }
}

extension Date {
    /// Data curta. Ex.: "12 nov. 2026".
    var curta: String {
        formatted(.dateTime.day().month(.abbreviated).year().locale(.pt))
    }
}
