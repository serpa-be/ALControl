import SwiftUI
import SwiftData

struct CalendarioView: View {
    @Query(sort: \Reserva.entrada) private var reservas: [Reserva]

    @State private var mesExibido: Date = .now
    @State private var diaSelecionado: Date = .now

    private let calendar = Calendar.current

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    cabecalhoMes
                    diasDaSemana
                    grelhaDiasMes
                    secaoDiaSelecionado
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Calendário")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Hoje") {
                        withAnimation {
                            mesExibido = .now
                            diaSelecionado = .now
                        }
                    }
                }
            }
        }
    }

    // MARK: - Cabeçalho do Mês 

    private var cabecalhoMes: some View {
        HStack {
            Button {
                alterarMes(por: -1)
            } label: {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .padding(8)
            }

            Spacer()

            Text(mesExibido, format: .dateTime.month(.wide).year())
                .font(.title3.weight(.semibold))
                .textCase(.capitalize)

            Spacer()

            Button {
                alterarMes(por: 1)
            } label: {
                Image(systemName: "chevron.right")
                    .font(.headline)
                    .padding(8)
            }
        }
    }

    // MARK: - Dias da Semana

    private var diasDaSemana: some View {
        let simbolos = orderedWeekdaySymbols()
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 7), spacing: 8) {
            ForEach(Array(simbolos.enumerated()), id: \.offset) { _, simbolo in
                Text(simbolo)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Grelha ao Estilo Airbnb

    private var grelhaDiasMes: some View {
        let dias = gerarDiasDoMes(para: mesExibido)

        return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 7), spacing: 6) {
            ForEach(Array(dias.enumerated()), id: \.offset) { _, item in
                if let data = item {
                    celulaDiaAirbnb(data)
                } else {
                    Color.clear
                        .frame(height: 50)
                }
            }
        }
        .padding(.vertical, 6)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .gesture(
            DragGesture(minimumDistance: 35)
                .onEnded { value in
                    let horizontal = value.translation.width
                    let vertical = value.translation.height

                    guard abs(horizontal) > abs(vertical) else { return }

                    if horizontal < -45 {
                        alterarMes(por: 1)
                    } else if horizontal > 45 {
                        alterarMes(por: -1)
                    }
                }
        )
    }

    private func celulaDiaAirbnb(_ data: Date) -> some View {
        let mesmoMes = calendar.isDate(data, equalTo: mesExibido, toGranularity: .month)
        let selecionado = calendar.isDate(data, inSameDayAs: diaSelecionado)
        let eHoje = calendar.isDateInToday(data)
        let segmentos = segmentosOcupacao(no: data)

        return Button {
            withAnimation(.snappy) {
                diaSelecionado = data
            }
        } label: {
            ZStack {
                VStack(spacing: 3) {
                    ForEach(Array(segmentos.prefix(2).enumerated()), id: \.offset) { _, segmento in
                        barraSegmento(segmento)
                            .frame(height: segmentos.count > 1 ? 14 : 28)
                    }
                }
                .padding(.horizontal, 1)

                if selecionado {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(Color.primary, lineWidth: 2)
                        .padding(2)
                }

                VStack(spacing: 1) {
                    Text(data, format: .dateTime.day())
                        .font(.subheadline.weight(selecionado || eHoje ? .bold : .medium))
                        .foregroundStyle(
                            !mesmoMes ? .tertiary :
                            corTextoNumero(para: segmentos)
                        )

                    if eHoje {
                        Circle()
                            .fill(Color.primary)
                            .frame(width: 4, height: 4)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func barraSegmento(_ segmento: SegmentoDia) -> some View {
        let cor = segmento.pago ? Color.green.opacity(0.28) : Color.orange.opacity(0.28)
        let borda = segmento.pago ? Color.green : Color.orange

        GeometryReader { geo in
            switch segmento.tipo {
            case .noiteCheia:
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(cor)
                    .overlay {
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .stroke(borda.opacity(0.45), lineWidth: 0.75)
                    }

            case .entrada:
                HStack(spacing: 0) {
                    Color.clear
                        .frame(width: geo.size.width * 0.45)

                    UnevenRoundedRectangle(
                        topLeadingRadius: 6,
                        bottomLeadingRadius: 6,
                        bottomTrailingRadius: 6,
                        topTrailingRadius: 6,
                        style: .continuous
                    )
                    .fill(cor)
                    .overlay {
                        UnevenRoundedRectangle(
                            topLeadingRadius: 6,
                            bottomLeadingRadius: 6,
                            bottomTrailingRadius: 6,
                            topTrailingRadius: 6,
                            style: .continuous
                        )
                        .stroke(borda.opacity(0.55), lineWidth: 0.75)
                    }
                }

            case .saida:
                HStack(spacing: 0) {
                    UnevenRoundedRectangle(
                        topLeadingRadius: 6,
                        bottomLeadingRadius: 6,
                        bottomTrailingRadius: 6,
                        topTrailingRadius: 6,
                        style: .continuous
                    )
                    .fill(cor)
                    .overlay {
                        UnevenRoundedRectangle(
                            topLeadingRadius: 6,
                            bottomLeadingRadius: 6,
                            bottomTrailingRadius: 6,
                            topTrailingRadius: 6,
                            style: .continuous
                        )
                        .stroke(borda.opacity(0.55), lineWidth: 0.75)
                    }

                    Color.clear
                        .frame(width: geo.size.width * 0.45)
                }
            }
        }
    }

    private func corTextoNumero(para segmentos: [SegmentoDia]) -> Color {
        guard let primeiro = segmentos.first else { return .primary }
        return primeiro.pago ? Color.green.opacity(0.95) : Color.orange.opacity(0.95)
    }

    // MARK: - Detalhe do Dia Selecionado

    private var secaoDiaSelecionado: some View {
        let doDia = reservasRelacionadas(no: diaSelecionado)
        let totalDia = doDia.reduce(0) { $0 + $1.pagamento }

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(diaSelecionado, format: .dateTime.weekday(.wide).day().month(.wide))
                        .font(.headline)
                        .textCase(.capitalize)
                    Text(doDia.isEmpty ? "Dia disponível" : "\(doDia.count) \(doDia.count == 1 ? "reserva" : "reservas")")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if !doDia.isEmpty {
                    Text(totalDia.eur)
                        .font(.headline)
                        .monospacedDigit()
                }
            }

            if doDia.isEmpty {
                ContentUnavailableView(
                    "Dia livre",
                    systemImage: "calendar.badge.checkmark",
                    description: Text("Não existem entradas, estadias ou saídas neste dia.")
                )
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
            } else {
                ForEach(doDia) { reserva in
                    LinhaReservaCalendario(reserva: reserva, diaReferencia: diaSelecionado)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    // MARK: - Lógica de Datas e Ocupação

    private enum TipoSegmento {
        case entrada
        case noiteCheia
        case saida
    }

    private struct SegmentoDia {
        let tipo: TipoSegmento
        let pago: Bool
    }

    private func segmentosOcupacao(no dia: Date) -> [SegmentoDia] {
        let d = calendar.startOfDay(for: dia)
        var resultado: [SegmentoDia] = []

        for reserva in reservas {
            let entrada = calendar.startOfDay(for: reserva.entrada)
            let saida = calendar.startOfDay(for: reserva.saida)

            guard entrada < saida else { continue }

            if d == entrada {
                resultado.append(SegmentoDia(tipo: .entrada, pago: reserva.pago))
            } else if d == saida {
                resultado.append(SegmentoDia(tipo: .saida, pago: reserva.pago))
            } else if d > entrada && d < saida {
                resultado.append(SegmentoDia(tipo: .noiteCheia, pago: reserva.pago))
            }
        }

        return resultado
    }

    private func reservasRelacionadas(no dia: Date) -> [Reserva] {
        let d = calendar.startOfDay(for: dia)

        return reservas.filter { reserva in
            let entrada = calendar.startOfDay(for: reserva.entrada)
            let saida = calendar.startOfDay(for: reserva.saida)
            return d >= entrada && d <= saida
        }
    }

    private func alterarMes(por deslocamento: Int) {
        if let novoMes = calendar.date(byAdding: .month, value: deslocamento, to: mesExibido) {
            withAnimation {
                mesExibido = novoMes
            }
        }
    }

    private func orderedWeekdaySymbols() -> [String] {
        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        let firstIndex = calendar.firstWeekday - 1
        return Array(symbols[firstIndex...]) + Array(symbols[..<firstIndex])
    }

    private func gerarDiasDoMes(para mes: Date) -> [Date?] {
        guard let intervalo = calendar.dateInterval(of: .month, for: mes),
              let primeiroDiaSemana = calendar.dateInterval(of: .weekOfMonth, for: intervalo.start) else {
            return []
        }

        var datas: [Date?] = []
        var atual = primeiroDiaSemana.start

        while atual < intervalo.end || datas.count % 7 != 0 {
            if calendar.isDate(atual, equalTo: mes, toGranularity: .month) {
                datas.append(atual)
            } else if atual < intervalo.start {
                datas.append(nil)
            } else if datas.count % 7 != 0 {
                datas.append(nil)
            } else {
                break
            }
            guard let proximo = calendar.date(byAdding: .day, value: 1, to: atual) else { break }
            atual = proximo
        }

        return datas
    }
}

// MARK: - Linha de Reserva (Apenas Visualização)

private struct LinhaReservaCalendario: View {
    let reserva: Reserva
    let diaReferencia: Date

    private let calendar = Calendar.current

    private var etiquetaMovimento: String? {
        if calendar.isDate(reserva.entrada, inSameDayAs: diaReferencia) {
            return "Check-in"
        } else if calendar.isDate(reserva.saida, inSameDayAs: diaReferencia) {
            return "Check-out"
        }
        return nil
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Text(reserva.nome)
                            .font(.body.weight(.semibold))

                        if let etiquetaMovimento {
                            Text(etiquetaMovimento)
                                .font(.caption2.weight(.semibold))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(
                                    etiquetaMovimento == "Check-in"
                                        ? Color.green.opacity(0.15)
                                        : Color.orange.opacity(0.15),
                                    in: Capsule()
                                )
                                .foregroundStyle(etiquetaMovimento == "Check-in" ? .green : .orange)
                        }
                    }

                    Text("\(reserva.numPessoas) \(reserva.numPessoas == 1 ? "pessoa" : "pessoas") • \(reserva.noites) \(reserva.noites == 1 ? "noite" : "noites")")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text(reserva.pagamento.eur)
                        .font(.body.weight(.semibold))
                        .monospacedDigit()

                    Label(
                        reserva.pago ? "Pago" : "Por pagar",
                        systemImage: reserva.pago ? "checkmark.circle.fill" : "clock"
                    )
                    .font(.caption.weight(.medium))
                    .foregroundStyle(reserva.pago ? .green : .orange)
                }
            }

            if !reserva.notas.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text(reserva.notas)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(12)
        .background(Color(.tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}