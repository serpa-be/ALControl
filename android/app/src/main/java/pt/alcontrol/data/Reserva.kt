package pt.alcontrol.data

import androidx.room.Entity
import androidx.room.PrimaryKey
import java.time.LocalDate

/**
 * Uma reserva de Alojamento Local.
 * Valores diretos, sem taxas, impostos ou comissões.
 * As datas guardam-se como "epoch day" (dias desde 1970-01-01).
 */
@Entity(tableName = "reservas")
data class Reserva(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val nome: String,
    val numPessoas: Int,
    val entrada: Long,
    val saida: Long,
    val pagamento: Int,
    val pago: Boolean = false,
    val notas: String = ""
)

val Reserva.entradaData: LocalDate get() = LocalDate.ofEpochDay(entrada)
val Reserva.saidaData: LocalDate get() = LocalDate.ofEpochDay(saida)
val Reserva.noites: Int get() = maxOf(0, (saida - entrada).toInt())
