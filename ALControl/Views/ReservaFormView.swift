import SwiftUI
import SwiftData

/// Formulário para criar ou editar uma reserva.
/// `reserva == nil` → nova reserva; caso contrário → edição.
struct ReservaFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    let reserva: Reserva?

    @State private var nome: String
    @State private var numPessoas: Int
    @State private var entrada: Date
    @State private var saida: Date
    @State private var pagamentoTexto: String
    @State private var pago: Bool
    @State private var notas: String
    @State private var confirmarEliminar = false

    init(reserva: Reserva? = nil) {
        self.reserva = reserva
        let hoje = Calendar.current.startOfDay(for: .now)
        _nome           = State(initialValue: reserva?.nome ?? "")
        _numPessoas     = State(initialValue: reserva?.numPessoas ?? 2)
        _entrada        = State(initialValue: reserva?.entrada ?? hoje)
        _saida          = State(initialValue: reserva?.saida
                                ?? Calendar.current.date(byAdding: .day, value: 1, to: hoje)!)
        _pagamentoTexto = State(initialValue: reserva.map { String($0.pagamento) } ?? "")
        _pago           = State(initialValue: reserva?.pago ?? false)
        _notas          = State(initialValue: reserva?.notas ?? "")
    }

    // MARK: Validação

    private var pagamentoValor: Int? {
        Int(pagamentoTexto.trimmingCharacters(in: .whitespaces))
    }
    private var nomeValido: Bool { !nome.trimmingCharacters(in: .whitespaces).isEmpty }
    private var pessoasValidas: Bool { numPessoas > 0 }
    private var datasValidas: Bool { saida >= entrada }
    private var pagamentoValido: Bool { (pagamentoValor ?? -1) >= 0 }
    private var formularioValido: Bool {
        nomeValido && pessoasValidas && datasValidas && pagamentoValido
    }

    // MARK: UI

    var body: some View {
        NavigationStack {
            Form {
                Section("Hóspede") {
                    TextField("Nome da reserva / hóspede", text: $nome)
                        .textInputAutocapitalization(.words)
                    Stepper(value: $numPessoas, in: 1...99) {
                        Text("Nº de pessoas: \(numPessoas)")
                    }
                }

                Section {
                    DatePicker("Entrada", selection: $entrada, displayedComponents: .date)
                    DatePicker("Saída", selection: $saida, in: entrada..., displayedComponents: .date)
                } header: {
                    Text("Datas")
                } footer: {
                    if !datasValidas {
                        Text("A saída tem de ser igual ou posterior à entrada.")
                            .foregroundStyle(.red)
                    }
                }

                Section {
                    HStack {
                        Text("Pagamento")
                        Spacer()
                        TextField("0", text: $pagamentoTexto)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(maxWidth: 140)
                        Text("€").foregroundStyle(.secondary)
                    }
                    Toggle("Pagamento recebido", isOn: $pago)
                } header: {
                    Text("Pagamento")
                } footer: {
                    Text("Valor inteiro, tal como acordado. Sem taxas nem comissões.")
                }

                Section("Notas (opcional)") {
                    TextField("Ex.: chegada tarde, pedidos especiais…",
                              text: $notas, axis: .vertical)
                        .lineLimit(3...6)
                }

                if reserva != nil {
                    Section {
                        Button("Eliminar reserva", role: .destructive) {
                            confirmarEliminar = true
                        }
                    }
                }
            }
            .navigationTitle(reserva == nil ? "Nova reserva" : "Editar reserva")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar", action: guardar)
                        .disabled(!formularioValido)
                        .fontWeight(.semibold)
                }
            }
            // Se a entrada passar a ser depois da saída, ajusta a saída.
            .onChange(of: entrada) { _, nova in
                if saida < nova { saida = nova }
            }
            .confirmationDialog("Eliminar esta reserva?",
                                isPresented: $confirmarEliminar,
                                titleVisibility: .visible) {
                Button("Eliminar", role: .destructive) {
                    if let reserva { context.delete(reserva) }
                    dismiss()
                }
            }
        }
        .presentationDetents([.large])
    }

    // MARK: Guardar

    private func guardar() {
        guard formularioValido, let valor = pagamentoValor else { return }
        let nomeLimpo = nome.trimmingCharacters(in: .whitespaces)
        let notasLimpas = notas.trimmingCharacters(in: .whitespacesAndNewlines)

        if let reserva {
            // Edição: atualiza o objeto existente (SwiftData guarda automaticamente).
            reserva.nome = nomeLimpo
            reserva.numPessoas = numPessoas
            reserva.entrada = entrada
            reserva.saida = saida
            reserva.pagamento = valor
            reserva.pago = pago
            reserva.notas = notasLimpas
        } else {
            context.insert(Reserva(nome: nomeLimpo, numPessoas: numPessoas,
                                   entrada: entrada, saida: saida,
                                   pagamento: valor, pago: pago, notas: notasLimpas))
        }
        dismiss()
    }
}

#Preview {
    ReservaFormView()
        .modelContainer(SeedData.previewContainer)
}
