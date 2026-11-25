import SwiftUI

/// Cartão de uma reserva na lista.
/// O botão "Pagamento recebido" altera `pago` diretamente no modelo (SwiftData),
/// o que atualiza de imediato a lista e as estatísticas (via @Query).
struct ReservaRow: View {
    @Bindable var reserva: Reserva
    var aoEditar: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            // Nome + valor
            HStack(alignment: .firstTextBaseline) {
                Text(reserva.nome)
                    .font(.headline)
                    .lineLimit(2)
                Spacer(minLength: 12)
                Text(reserva.pagamento.eur)
                    .font(.title3.bold())
                    .monospacedDigit()
            }

            // Estado
            EstadoBadge(pago: reserva.pago)

            // Pessoas + noites
            HStack(spacing: 16) {
                Label("\(reserva.numPessoas) \(reserva.numPessoas == 1 ? "pessoa" : "pessoas")",
                      systemImage: "person.2.fill")
                Label("\(reserva.noites) \(reserva.noites == 1 ? "noite" : "noites")",
                      systemImage: "moon.stars.fill")
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)

            // Datas
            HStack(spacing: 6) {
                Image(systemName: "calendar")
                Text(reserva.entrada.curta)
                Image(systemName: "arrow.right").font(.caption)
                Text(reserva.saida.curta)
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)

            // Notas (se existirem)
            if !reserva.notas.isEmpty {
                Label(reserva.notas, systemImage: "note.text")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .lineLimit(3)
            }

            // Botão rápido de pagamento
            Button {
                withAnimation(.snappy) { reserva.pago.toggle() }
            } label: {
                Label(reserva.pago ? "Pagamento recebido" : "Marcar pagamento recebido",
                      systemImage: reserva.pago ? "checkmark.circle.fill" : "circle")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(reserva.pago ? .green : .orange)
            .controlSize(.large)
            .sensoryFeedback(.success, trigger: reserva.pago)
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .onTapGesture(perform: aoEditar)
    }
}

/// Selo "Pago" / "Por receber".
struct EstadoBadge: View {
    let pago: Bool

    var body: some View {
        Text(pago ? "Pago" : "Por receber")
            .font(.caption.weight(.bold))
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background((pago ? Color.green : Color.orange).opacity(0.18), in: Capsule())
            .foregroundStyle(pago ? Color.green : Color.orange)
    }
}
