package pt.alcontrol.ui

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import pt.alcontrol.data.*
import pt.alcontrol.logic.curta
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneOffset

/** Formulário de criar/editar. `reserva == null` → nova. Inclui validação. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ReservaFormDialog(
    reserva: Reserva?,
    aoFechar: () -> Unit,
    aoGuardar: (Reserva) -> Unit,
    aoEliminar: (() -> Unit)? = null
) {
    val hoje = LocalDate.now()
    var nome by remember { mutableStateOf(reserva?.nome ?: "") }
    var pessoas by remember { mutableIntStateOf(reserva?.numPessoas ?: 2) }
    var entrada by remember { mutableStateOf(reserva?.entradaData ?: hoje) }
    var saida by remember { mutableStateOf(reserva?.saidaData ?: hoje.plusDays(1)) }
    var pagTexto by remember { mutableStateOf(reserva?.pagamento?.toString() ?: "") }
    var pago by remember { mutableStateOf(reserva?.pago ?: false) }
    var notas by remember { mutableStateOf(reserva?.notas ?: "") }
    var escolher by remember { mutableStateOf<String?>(null) } // "entrada" | "saida"

    val valor = pagTexto.trim().toIntOrNull()
    val datasOk = !saida.isBefore(entrada)
    val valido = nome.isNotBlank() && pessoas > 0 && datasOk && (valor ?: -1) >= 0

    Dialog(onDismissRequest = aoFechar, properties = DialogProperties(usePlatformDefaultWidth = false)) {
        Surface(Modifier.fillMaxSize()) {
            Column(Modifier.verticalScroll(rememberScrollState()).padding(20.dp).statusBarsPadding(),
                verticalArrangement = Arrangement.spacedBy(12.dp)) {
                Text(if (reserva == null) "Nova reserva" else "Editar reserva",
                    style = MaterialTheme.typography.headlineSmall)

                OutlinedTextField(nome, { nome = it }, label = { Text("Nome da reserva / hóspede") },
                    singleLine = true, modifier = Modifier.fillMaxWidth())

                Row(verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                    Text("Nº de pessoas: $pessoas", Modifier.weight(1f))
                    OutlinedButton(onClick = { if (pessoas > 1) pessoas-- }) { Text("−") }
                    OutlinedButton(onClick = { if (pessoas < 99) pessoas++ }) { Text("+") }
                }

                OutlinedButton(onClick = { escolher = "entrada" }, Modifier.fillMaxWidth()) { Text("Entrada: ${entrada.curta()}") }
                OutlinedButton(onClick = { escolher = "saida" }, Modifier.fillMaxWidth()) { Text("Saída: ${saida.curta()}") }
                if (!datasOk) Text("A saída tem de ser igual ou posterior à entrada.",
                    color = MaterialTheme.colorScheme.error, style = MaterialTheme.typography.bodySmall)

                OutlinedTextField(pagTexto, { pagTexto = it.filter(Char::isDigit) },
                    label = { Text("Pagamento (€, valor inteiro)") },
                    supportingText = { Text("Sem taxas nem comissões.") },
                    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                    singleLine = true, modifier = Modifier.fillMaxWidth())

                Row(verticalAlignment = Alignment.CenterVertically) {
                    Text("Pagamento recebido", Modifier.weight(1f))
                    Switch(pago, { pago = it })
                }

                OutlinedTextField(notas, { notas = it }, label = { Text("Notas (opcional)") },
                    minLines = 3, modifier = Modifier.fillMaxWidth())

                Row(horizontalArrangement = Arrangement.spacedBy(8.dp), modifier = Modifier.fillMaxWidth()) {
                    OutlinedButton(onClick = aoFechar, Modifier.weight(1f)) { Text("Cancelar") }
                    Button(enabled = valido, modifier = Modifier.weight(1f), onClick = {
                        aoGuardar(Reserva(
                            id = reserva?.id ?: 0, nome = nome.trim(), numPessoas = pessoas,
                            entrada = entrada.toEpochDay(), saida = saida.toEpochDay(),
                            pagamento = valor ?: 0, pago = pago, notas = notas.trim()))
                    }) { Text("Guardar") }
                }
                if (aoEliminar != null) {
                    TextButton(onClick = aoEliminar, Modifier.fillMaxWidth()) {
                        Text("Eliminar reserva", color = MaterialTheme.colorScheme.error)
                    }
                }
            }
        }
    }

    escolher?.let { qual ->
        val inicial = if (qual == "entrada") entrada else saida
        val estado = rememberDatePickerState(
            initialSelectedDateMillis = inicial.atStartOfDay().toInstant(ZoneOffset.UTC).toEpochMilli())
        DatePickerDialog(
            onDismissRequest = { escolher = null },
            confirmButton = {
                TextButton(onClick = {
                    estado.selectedDateMillis?.let { ms ->
                        val d = Instant.ofEpochMilli(ms).atZone(ZoneOffset.UTC).toLocalDate()
                        if (qual == "entrada") { entrada = d; if (saida.isBefore(d)) saida = d } else saida = d
                    }
                    escolher = null
                }) { Text("OK") }
            },
            dismissButton = { TextButton(onClick = { escolher = null }) { Text("Cancelar") } }
        ) { DatePicker(estado) }
    }
}
