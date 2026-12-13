package pt.alcontrol.logic

import pt.alcontrol.data.Reserva
import pt.alcontrol.data.entradaData
import pt.alcontrol.data.noites
import java.text.NumberFormat
import java.time.LocalDate
import java.time.YearMonth
import java.time.format.DateTimeFormatter
import java.util.Locale

// ---------- Formatação (pt-PT) ----------
val PT = Locale("pt", "PT")

/** Euros sem casas decimais. Ex.: "1 250 €". */
fun Int.eur(): String = NumberFormat.getCurrencyInstance(PT).apply {
    maximumFractionDigits = 0
    minimumFractionDigits = 0
}.format(this)

/** Euros com 2 casas decimais (média). */
fun Double.eur2(): String = NumberFormat.getCurrencyInstance(PT).format(this)

fun LocalDate.curta(): String = format(DateTimeFormatter.ofPattern("d MMM yyyy", PT))

// ---------- Filtro por mês (null = todos os meses) ----------
fun YearMonth?.titulo(): String =
    if (this == null) "Todos os meses"
    else format(DateTimeFormatter.ofPattern("MMMM 'de' yyyy", PT)).replaceFirstChar { it.uppercase() }

fun Reserva.mes(): YearMonth = YearMonth.from(entradaData)

/** Opções do menu: "Todos" + meses existentes (mais recente primeiro), mantendo o atual. */
fun opcoesMeses(reservas: List<Reserva>, atual: YearMonth?): List<YearMonth?> =
    listOf<YearMonth?>(null) +
        (reservas.map { it.mes() } + listOfNotNull(atual)).distinct().sortedDescending()

// ---------- Ordenação ----------
enum class CampoOrdenacao(val rotulo: String) { ENTRADA("Entrada"), PAGAMENTO("Pagamento") }

data class Ordenacao(val campo: CampoOrdenacao = CampoOrdenacao.ENTRADA, val crescente: Boolean = true) {
    fun rotuloDirecao(cresc: Boolean): String = when (campo) {
        CampoOrdenacao.ENTRADA -> if (cresc) "Mais próxima primeiro" else "Mais recente primeiro"
        CampoOrdenacao.PAGAMENTO -> if (cresc) "Crescente" else "Decrescente"
    }
}

fun aplicarFiltro(reservas: List<Reserva>, mes: YearMonth?, ord: Ordenacao): List<Reserva> {
    val filtradas = if (mes == null) reservas else reservas.filter { it.mes() == mes }
    val base: Comparator<Reserva> = when (ord.campo) {
        CampoOrdenacao.ENTRADA -> compareBy<Reserva> { it.entrada }
        CampoOrdenacao.PAGAMENTO -> compareBy<Reserva> { it.pagamento }
    }
    val cmp = if (ord.crescente) base else base.reversed()
    return filtradas.sortedWith(cmp.thenBy { it.nome.lowercase() })
}

// ---------- Estatísticas (soma direta, sem taxas) ----------
data class PontoMensal(val mes: YearMonth, val recebido: Int, val pendente: Int)

data class Estatisticas(
    val numReservas: Int,
    val total: Int,
    val recebido: Int,
    val pendente: Int,
    val totalPessoas: Int,
    val totalNoites: Int,
    val media: Double,
    val pontosMensais: List<PontoMensal>
) {
    companion object {
        fun de(rs: List<Reserva>): Estatisticas {
            val total = rs.sumOf { it.pagamento }
            val recebido = rs.filter { it.pago }.sumOf { it.pagamento }
            val pontos = rs.groupBy { it.mes() }.map { (mes, itens) ->
                PontoMensal(
                    mes,
                    itens.filter { it.pago }.sumOf { it.pagamento },
                    itens.filter { !it.pago }.sumOf { it.pagamento }
                )
            }.sortedBy { it.mes }
            return Estatisticas(
                numReservas = rs.size,
                total = total,
                recebido = recebido,
                pendente = total - recebido,
                totalPessoas = rs.sumOf { it.numPessoas },
                totalNoites = rs.sumOf { it.noites },
                media = if (rs.isEmpty()) 0.0 else total.toDouble() / rs.size,
                pontosMensais = pontos
            )
        }
    }
}
