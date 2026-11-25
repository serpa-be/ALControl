import SwiftUI
import SwiftData

/// Tab "Reservas": filtro por mês, ordenação, lista, adicionar/editar/eliminar.
struct ReservasView: View {
    @Environment(\.modelContext) private var context
    @Query private var reservas: [Reserva]

    @State private var mes: MesFiltro = .todos
    @State private var ordenacao = Ordenacao()
    @State private var mostrarNova = false
    @State private var reservaEmEdicao: Reserva?
    @State private var reservaParaApagar: Reserva?

    /// Lista final: filtrada e ordenada.
    private var lista: [Reserva] {
        ReservasQuery.aplicar(reservas, mes: mes, ordenacao: ordenacao)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                controlos

                if lista.isEmpty {
                    estadoVazio
                } else {
                    listaReservas
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Reservas")
            .overlay(alignment: .bottomTrailing) { botaoAdicionar }
            .sheet(isPresented: $mostrarNova) {
                ReservaFormView()
            }
            .sheet(item: $reservaEmEdicao) { reserva in
                ReservaFormView(reserva: reserva)
            }
            .confirmationDialog(
                "Eliminar esta reserva?",
                isPresented: Binding(get: { reservaParaApagar != nil },
                                     set: { if !$0 { reservaParaApagar = nil } }),
                titleVisibility: .visible
            ) {
                Button("Eliminar", role: .destructive) {
                    if let r = reservaParaApagar { withAnimation { context.delete(r) } }
                    reservaParaApagar = nil
                }
            } message: {
                Text("Esta ação não pode ser revertida.")
            }
        }
    }

    // MARK: Partes da UI

    /// Filtro de mês + ordenação + resumo rápido.
    private var controlos: some View {
        VStack(spacing: 8) {
            HStack(spacing: 10) {
                MesFiltroMenu(selecao: $mes, reservas: reservas)
                OrdenacaoMenu(ordenacao: $ordenacao)
                Spacer(minLength: 0)
            }
            HStack {
                Text("\(lista.count) \(lista.count == 1 ? "reserva" : "reservas")")
                Spacer()
                Text(lista.reduce(0) { $0 + $1.pagamento }.eur).monospacedDigit()
            }
            .font(.footnote.weight(.medium))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 4)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }

    private var listaReservas: some View {
        List {
            ForEach(lista) { reserva in
                ReservaRow(reserva: reserva) { reservaEmEdicao = reserva }
                    // Deslizar para a esquerda: eliminar / editar
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) { reservaParaApagar = reserva } label: {
                            Label("Eliminar", systemImage: "trash")
                        }
                        Button { reservaEmEdicao = reserva } label: {
                            Label("Editar", systemImage: "pencil")
                        }
                        .tint(.blue)
                    }
                    // Deslizar para a direita: alternar pagamento
                    .swipeActions(edge: .leading) {
                        Button { withAnimation { reserva.pago.toggle() } } label: {
                            Label(reserva.pago ? "Por receber" : "Recebido",
                                  systemImage: reserva.pago ? "xmark.circle" : "checkmark.circle")
                        }
                        .tint(reserva.pago ? .orange : .green)
                    }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        // Espaço extra para o botão flutuante não tapar a última reserva.
        .contentMargins(.bottom, 90, for: .scrollContent)
    }

    private var estadoVazio: some View {
        ContentUnavailableView {
            Label(reservas.isEmpty ? "Sem reservas" : "Sem reservas neste mês",
                  systemImage: "calendar.badge.exclamationmark")
        } description: {
            Text(reservas.isEmpty
                 ? "Toca em + para adicionar a tua primeira reserva."
                 : "Escolhe outro mês ou adiciona uma reserva.")
        } actions: {
            if reservas.isEmpty {
                Button("Carregar dados de exemplo") { SeedData.inserir(em: context) }
                    .buttonStyle(.bordered)
            }
        }
        .frame(maxHeight: .infinity)
    }

    /// Botão flutuante (fácil de alcançar com uma só mão).
    private var botaoAdicionar: some View {
        Button { mostrarNova = true } label: {
            Image(systemName: "plus")
                .font(.title2.weight(.bold))
                .frame(width: 60, height: 60)
                .background(Color.accentColor, in: Circle())
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.25), radius: 8, y: 4)
        }
        .padding(.trailing, 20)
        .padding(.bottom, 16)
        .accessibilityLabel("Adicionar reserva")
    }
}

#Preview {
    ReservasView()
        .modelContainer(SeedData.previewContainer)
}
