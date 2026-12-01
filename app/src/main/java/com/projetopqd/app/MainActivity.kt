package com.projetopqd.app

import android.content.Context
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import org.json.JSONArray
import org.json.JSONObject

val BgDark = Color(0xFF101511)
val CardDark = Color(0xFF1A221B)
val OliveAccent = Color(0xFF8EA870)
val GoldAccent = Color(0xFFD4AF37)
val TextLight = Color(0xFFF1F5F0)
val TextMuted = Color(0xFF9AA69B)

data class RegistroTAF(
    val semana: Int,
    val tipo: String,
    val valor: String,
    val avaliacao: String,
    val timestamp: Long
)

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            MaterialTheme(
                colorScheme = darkColorScheme(
                    background = BgDark,
                    surface = CardDark,
                    primary = OliveAccent,
                    secondary = GoldAccent
                )
            ) {
                AppProjetoPQD()
            }
        }
    }
}

@Composable
fun AppProjetoPQD() {
    val context = LocalContext.current
    val prefs = remember { context.getSharedPreferences("pqd_prefs", Context.MODE_PRIVATE) }

    var abaAtual by remember { mutableIntStateOf(0) }
    var semanaAtual by remember { mutableIntStateOf(prefs.getInt("semana_atual", 1)) }
    var registros by remember { mutableStateOf(carregarRegistros(prefs)) }
    var checksTreino by remember { mutableStateOf(carregarChecks(prefs)) }

    fun salvarNovoRegistro(reg: RegistroTAF) {
        val novaLista = listOf(reg) + registros
        registros = novaLista
        salvarRegistros(prefs, novaLista)
    }

    Scaffold(
        modifier = Modifier.fillMaxSize(),
        containerColor = BgDark,
        topBar = {
            CabecalhoPQD(
                semanaAtual = semanaAtual,
                onMudarSemana = { nova ->
                    semanaAtual = nova
                    prefs.edit().putInt("semana_atual", nova).apply()
                }
            )
        },
        bottomBar = {
            NavigationBar(containerColor = CardDark, contentColor = TextLight, tonalElevation = 8.dp) {
                val itens = listOf(
                    Triple("Treinos", Icons.Default.FitnessCenter, 0),
                    Triple("Registros", Icons.Default.EditNote, 1),
                    Triple("Evolução", Icons.Default.TrendingUp, 2),
                    Triple("Flexões", Icons.Default.MilitaryTech, 3)
                )
                itens.forEach { (titulo, icone, idx) ->
                    NavigationBarItem(
                        selected = abaAtual == idx,
                        onClick = { abaAtual = idx },
                        icon = { Icon(icone, contentDescription = titulo) },
                        label = { Text(titulo, fontSize = 11.sp) },
                        colors = NavigationBarItemDefaults.colors(
                            selectedIconColor = BgDark,
                            selectedTextColor = OliveAccent,
                            indicatorColor = OliveAccent,
                            unselectedIconColor = TextMuted,
                            unselectedTextColor = TextMuted
                        )
                    )
                }
            }
        }
    ) { innerPadding ->
        Box(modifier = Modifier.fillMaxSize().padding(innerPadding).padding(horizontal = 16.dp)) {
            when (abaAtual) {
                0 -> TelaTreinos(semanaAtual, checksTreino) { chave, marcado ->
                    val novoMapa = checksTreino.toMutableMap()
                    novoMapa[chave] = marcado
                    checksTreino = novoMapa
                    salvarChecks(prefs, novoMapa)
                }
                1 -> TelaRegistros(semanaAtual, registros, onSalvar = { salvarNovoRegistro(it) })
                2 -> TelaEvolucao(semanaAtual, registros)
                3 -> TelaFlexoes(semanaAtual, registros, onSalvar = { salvarNovoRegistro(it) })
            }
        }
    }
}

@Composable
fun CabecalhoPQD(semanaAtual: Int, onMudarSemana: (Int) -> Unit) {
    var menuAberto by remember { mutableStateOf(false) }
    Row(
        modifier = Modifier.fillMaxWidth().statusBarsPadding().padding(horizontal = 16.dp, vertical = 12.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.SpaceBetween
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Image(
                painter = painterResource(id = R.drawable.ic_launcher_pqd),
                contentDescription = "Logo PQD",
                modifier = Modifier.size(46.dp).clip(CircleShape).border(1.5.dp, GoldAccent, CircleShape)
            )
            Spacer(modifier = Modifier.width(12.dp))
            Column {
                Text("PREPARAÇÃO • DISCIPLINA • EVOLUÇÃO", color = GoldAccent, fontSize = 9.sp, fontWeight = FontWeight.Bold)
                Text("PROJETO PQD", color = TextLight, fontSize = 20.sp, fontWeight = FontWeight.ExtraBold)
            }
        }
        Box {
            OutlinedButton(
                onClick = { menuAberto = true },
                shape = RoundedCornerShape(12.dp),
                border = BorderStroke(1.dp, OliveAccent),
                contentPadding = PaddingValues(horizontal = 12.dp, vertical = 6.dp)
            ) {
                Text("Sem $semanaAtual", color = OliveAccent, fontWeight = FontWeight.Bold)
                Icon(Icons.Default.ArrowDropDown, contentDescription = null, tint = OliveAccent)
            }
            DropdownMenu(expanded = menuAberto, onDismissRequest = { menuAberto = false }) {
                (1..16).forEach { sem ->
                    DropdownMenuItem(text = { Text("Semana $sem") }, onClick = { onMudarSemana(sem); menuAberto = false })
                }
            }
        }
    }
}

@Composable
fun TelaTreinos(semanaAtual: Int, checks: Map<String, Boolean>, onToggle: (String, Boolean) -> Unit) {
    val dias = listOf("SEG", "TER", "QUA", "QUI", "SEX", "SÁB", "DOM")
    var diaSel by remember { mutableIntStateOf(0) }
    val plano = mapOf(
        0 to ("Segunda-feira • FORÇA SUPERIOR" to listOf("Barra Fixa (Rumo às 25)" to "5 séries submáximas limpas", "Flexão (Rumo às 50)" to "4 séries até perto da falha", "Abdominal Supra/Infra" to "4x30 repetições")),
        1 to ("Terça-feira • TIROS DE VELOCIDADE" to listOf("Aquecimento + Trote" to "10 min leve", "Tiros de 400m" to "6 a 8 tiros fortes com 1min30 descanso", "Desaquecimento" to "5 min caminhando")),
        2 to ("Quarta-feira • RESISTÊNCIA" to listOf("Pirâmide Barra Fixa" to "1-2-3-4-5-4-3-2-1 reps", "Flexão Explosiva" to "4 séries cadenciadas", "Prancha Isométrica" to "3x 1 minuto")),
        3 to ("Quinta-feira • CORRIDA TROTE" to listOf("Trote Contínuo" to "30 a 40 min em ritmo confortável", "Mobilidade" to "10 min após corrida")),
        4 to ("Sexta-feira • SIMULADO TAF" to listOf("Máximo de Barra" to "Buscar recorde (Meta: 25)", "Máximo de Flexão" to "Buscar recorde (Meta: 50)", "Simulado 3.200m" to "Ritmo forte até fechar 3.200m")),
        5 to ("Sábado • RODAGEM LEVE" to listOf("Trote Regenerativo" to "20 a 25 min solto", "Abdominal Remador" to "4x25 repetições")),
        6 to ("Domingo • DESCANSO" to listOf("Recuperação Muscular" to "Hidratação, sono e alongamento"))
    )
    val marcados = dias.indices.count { d -> checks["s${semanaAtual}_d${d}_0"] == true }

    Column(modifier = Modifier.fillMaxSize().verticalScroll(rememberScrollState())) {
        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            CartaoResumo("$marcados/7", "dias feitos", Modifier.weight(1f))
            CartaoResumo("25", "meta barras", Modifier.weight(1f))
            CartaoResumo("3.200m", "meta corrida", Modifier.weight(1f))
        }
        Spacer(modifier = Modifier.height(16.dp))
        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
            dias.forEachIndexed { idx, nome ->
                val ativo = diaSel == idx
                Box(
                    modifier = Modifier.clip(CircleShape).background(if (ativo) OliveAccent else CardDark).clickable { diaSel = idx }.padding(horizontal = 10.dp, vertical = 8.dp),
                    contentAlignment = Alignment.Center
                ) {
                    Text(nome, color = if (ativo) BgDark else TextLight, fontWeight = FontWeight.Bold, fontSize = 12.sp)
                }
            }
        }
        Spacer(modifier = Modifier.height(16.dp))
        val (tituloDia, exercicios) = plano[diaSel]!!
        Card(colors = CardDefaults.cardColors(containerColor = CardDark), shape = RoundedCornerShape(16.dp), modifier = Modifier.fillMaxWidth()) {
            Column(modifier = Modifier.padding(16.dp)) {
                Text(tituloDia, color = GoldAccent, fontWeight = FontWeight.Bold, fontSize = 15.sp)
                Spacer(modifier = Modifier.height(12.dp))
