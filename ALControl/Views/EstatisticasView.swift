import SwiftUI
import SwiftData
import Charts

/// Tab "Estatísticas": cartões + gráficos calculados a partir dos dados guardados.
/// Tudo é soma direta do campo `pagamento` — sem taxas, impostos ou comissões.
struct EstatisticasView: View {
    @Query private var reservas: [Reserva]
    @State private var mes: MesFiltro = .todos

    private var filtradas: [Reserva] { reservas.filter { mes.contem($0.entrada) } }
    private var stats: Estatisticas { Estatisticas(reservas: filtradas) }

    private let colunas = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        MesFiltroMenu(selecao: $mes, reservas: reservas)
                        Spacer()
                    }

                    if filtradas.isEmpty {
                        ContentUnavailableView("Sem dados",
                                               systemImage: "chart.bar",
                                               description: Text("Não há reservas para este período."))
                            .padding(.top, 40)
                    } else {
                        cartaoTotal
                        LazyVGrid(columns: colunas, spacing: 12) {
                            StatCard(titulo: "Recebido", valor: stats.recebido.eur,
                                     icone: "checkmark.circle.fill", cor: .green)
                            StatCard(titulo: "Por receber", valor: stats.pendente.eur,
                                     icone: "clock.fill", cor: .orange)
                            StatCard(titulo: "Reservas", valor: "\(stats.numReservas)",
                                     icone: "calendar", cor: .blue)
                            StatCard(titulo: "Valor médio / reserva", valor: stats.media.eur2,
                                     icone: "divide.circle.fill", cor: .purple)
                            StatCard(titulo: "Total de pessoas", valor: "\(stats.totalPessoas)",
                                     icone: "person.2.fill", cor: .teal)
                            StatCard(titulo: "Total de noites", valor: "\(stats.totalNoites)",
                                     icone: "moon.stars.fill", cor: .indigo)
                        }
                        cartaoGrafico
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Estatísticas")
        }
    }

    // MARK: Cartão principal

    private var cartaoTotal: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Total de pagamentos")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text(stats.total.eur)
                .font(.system(size: 40, weight: .bold, design: .rounded))
                .monospacedDigit()
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            ProgressView(value: Double(stats.recebido), total: Double(max(stats.total, 1)))
                .tint(.green)
            HStack {
                Text("Recebido \(stats.recebido.eur)")
                Spacer()
                Text("Pendente \(stats.pendente.eur)")
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
        }
        .cartao()
    }

    // MARK: Gráficos

    @ViewBuilder
    private var cartaoGrafico: some View {
        VStack(alignment: .leading, spacing: 12) {
            if mes == .todos {
                Text("Pagamentos por mês").font(.headline)
                graficoMensal
            } else {
                Text("Recebido vs. por receber").font(.headline)
                graficoDonut
            }
        }
        .cartao()
    }

    /// Barras empilhadas por mês de entrada (recebido + pendente).
    private var graficoMensal: some View {
        Chart(stats.pontosMensais) { ponto in
            BarMark(x: .value("Mês", ponto.mes, unit: .month),
                    y: .value("Valor", ponto.recebido))
                .foregroundStyle(by: .value("Estado", "Recebido"))
            BarMark(x: .value("Mês", ponto.mes, unit: .month),
                    y: .value("Valor", ponto.pendente))
                .foregroundStyle(by: .value("Estado", "Por receber"))
        }
        .chartForegroundStyleScale(["Recebido": Color.green, "Por receber": Color.orange])
        .chartXAxis {
            AxisMarks(values: .stride(by: .month)) {
                AxisValueLabel(format: .dateTime.month(.abbreviated).locale(.pt))
            }
        }
        .chartYAxis {
            AxisMarks { valor in
                AxisGridLine()
                AxisValueLabel {
                    if let v = valor.as(Int.self) { Text(v.eur) }
                }
            }
        }
        .frame(height: 240)
    }

    /// Donut com a proporção recebido / por receber do mês selecionado.
    private var graficoDonut: some View {
        let dados = [("Recebido", stats.recebido), ("Por receber", stats.pendente)]
        return Chart(dados, id: \.0) { item in
            SectorMark(angle: .value("Valor", item.1),
                       innerRadius: .ratio(0.62),
                       angularInset: 2)
                .cornerRadius(5)
                .foregroundStyle(by: .value("Estado", item.0))
        }
        .chartForegroundStyleScale(["Recebido": Color.green, "Por receber": Color.orange])
        .chartBackground { _ in
            VStack(spacing: 2) {
                Text(stats.total.eur).font(.title3.bold()).monospacedDigit()
                Text("total").font(.caption).foregroundStyle(.secondary)
            }
        }
        .frame(height: 240)
    }
}

// MARK: - Componentes

/// Cartão pequeno de estatística.
struct StatCard: View {
    let titulo: String
    let valor: String
    let icone: String
    var cor: Color = .accentColor

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icone)
                .font(.title3)
                .foregroundStyle(cor)
            Text(valor)
                .font(.title2.bold())
                .monospacedDigit()
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            Text(titulo)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cartao()
    }
}

extension View {
    /// Estilo de cartão limpo, com suporte a Dark Mode.
    func cartao() -> some View {
        self
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemGroupedBackground),
                        in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

#Preview {
    EstatisticasView()
        .modelContainer(SeedData.previewContainer)
}
