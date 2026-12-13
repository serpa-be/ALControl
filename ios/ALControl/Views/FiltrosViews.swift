import SwiftUI

/// Menu de seleção de mês (Todos os meses ou um mês/ano com base na data de entrada).
/// Reutilizado nas tabs Reservas e Estatísticas.
struct MesFiltroMenu: View {
    @Binding var selecao: MesFiltro
    let reservas: [Reserva]

    var body: some View {
        Menu {
            Picker("Mês", selection: $selecao) {
                ForEach(MesFiltro.opcoes(para: reservas, atual: selecao)) { opcao in
                    Text(opcao.titulo).tag(opcao)
                }
            }
        } label: {
            ChipLabel(texto: selecao.titulo, icone: "calendar")
        }
    }
}

/// Menu de ordenação: campo (Entrada / Pagamento) + direção.
struct OrdenacaoMenu: View {
    @Binding var ordenacao: Ordenacao

    var body: some View {
        Menu {
            Picker("Ordenar por", selection: $ordenacao.campo) {
                ForEach(CampoOrdenacao.allCases) { Text($0.rawValue).tag($0) }
            }
            Picker("Direção", selection: $ordenacao.crescente) {
                Text(ordenacao.rotulo(crescente: true)).tag(true)
                Text(ordenacao.rotulo(crescente: false)).tag(false)
            }
        } label: {
            ChipLabel(texto: ordenacao.campo.rawValue,
                      icone: ordenacao.crescente ? "arrow.up" : "arrow.down")
        }
    }
}

/// Aparência de "chip" partilhada pelos menus (alvo de toque confortável).
struct ChipLabel: View {
    let texto: String
    let icone: String

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icone)
            Text(texto).lineLimit(1)
            Image(systemName: "chevron.up.chevron.down").font(.caption2)
        }
        .font(.subheadline.weight(.semibold))
        .padding(.horizontal, 14)
        .frame(minHeight: 44)
        .background(Color(.secondarySystemGroupedBackground), in: Capsule())
        .foregroundStyle(.primary)
    }
}
