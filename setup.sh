mkdir -p app/src/main/res/drawable
mkdir -p app/src/main/res/values
IMG_FILE=$(ls *.jpg *.png 2>/dev/null | head -n 1)
if [ -n "$IMG_FILE" ]; then
  pip install -q pillow && python3 -c "from PIL import Image; Image.open('$IMG_FILE').resize((256,256)).save('app/src/main/res/drawable/ic_launcher_pqd.png')"
fi

cat << 'EOF' > settings.gradle
pluginManagement { repositories { google(); mavenCentral(); gradlePluginPortal() } }
dependencyResolutionManagement { repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS); repositories { google(); mavenCentral() } }
rootProject.name = "ProjetoPQD"
include ':app'
EOF

cat << 'EOF' > build.gradle
plugins { id 'com.android.application' version '8.5.2' apply false; id 'org.jetbrains.kotlin.android' version '1.9.24' apply false }
EOF

cat << 'EOF' > gradle.properties
org.gradle.jvmargs=-Xmx2048m -Dfile.encoding=UTF-8
android.useAndroidX=true
kotlin.code.style=official
EOF

cat << 'EOF' > app/build.gradle
plugins { id 'com.android.application'; id 'org.jetbrains.kotlin.android' }
android {
    namespace 'com.projetopqd.app'
    compileSdk 34
    defaultConfig { applicationId "com.projetopqd.app"; minSdk 24; targetSdk 34; versionCode 2; versionName "2.0" }
    buildFeatures { compose true }
    composeOptions { kotlinCompilerExtensionVersion '1.5.14' }
    compileOptions { sourceCompatibility JavaVersion.VERSION_17; targetCompatibility JavaVersion.VERSION_17 }
    kotlinOptions { jvmTarget = '17' }
}
dependencies {
    implementation platform('androidx.compose:compose-bom:2024.06.00')
    implementation 'androidx.core:core-ktx:1.13.1'
    implementation 'androidx.activity:activity-compose:1.9.0'
    implementation 'androidx.compose.ui:ui'
    implementation 'androidx.compose.material3:material3'
    implementation 'androidx.compose.material:material-icons-extended'
}
EOF

echo "PHJlc291cmNlcz48c3RyaW5nIG5hbWU9ImFwcF9uYW1lIj5Qcm9qZXRvIFBRRDwvc3RyaW5nPjwvcmVzb3VyY2VzPg==" | base64 -d > app/src/main/res/values/strings.xml

echo "PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0idXRmLTgiPz4KPG1hbmlmZXN0IHhtbG5zOmFuZHJvaWQ9Imh0dHA6Ly9zY2hlbWFzLmFuZHJvaWQuY29tL2Fway9yZXMvYW5kcm9pZCI+CiAgICA8YXBwbGljYXRpb24KICAgICAgICBhbmRyb2lkOmFsbG93QmFja3VwPSJ0cnVlIgogICAgICAgIGFuZHJvaWQ6aWNvbj0iQGRyYXdhYmxlL2ljX2xhdW5jaGVyX3BxZCIKICAgICAgICBhbmRyb2lkOnJvdW5kSWNvbj0iQGRyYXdhYmxlL2ljX2xhdW5jaGVyX3BxZCIKICAgICAgICBhbmRyb2lkOmxhYmVsPSJAc3RyaW5nL2FwcF9uYW1lIgogICAgICAgIGFuZHJvaWQ6c3VwcG9ydHNSdGw9InRydWUiCiAgICAgICAgYW5kcm9pZDp0aGVtZT0iQGFuZHJvaWQ6c3R5bGUvVGhlbWUuTWF0ZXJpYWwuTm9BY3Rpb25CYXIiPgogICAgICAgIDxhY3Rpdml0eQogICAgICAgICAgICBhbmRyb2lkOm5hbWU9Ii5NYWluQWN0aXZpdHkiCiAgICAgICAgICAgIGFuZHJvaWQ6ZXhwb3J0ZWQ9InRydWUiCiAgICAgICAgICAgIGFuZHJvaWQ6d2luZG93U29mdElucHV0TW9kZT0iYWRqdXN0UmVzaXplIj4KICAgICAgICAgICAgPGludGVudC1maWx0ZXI+CiAgICAgICAgICAgICAgICA8YWN0aW9uIGFuZHJvaWQ6bmFtZT0iYW5kcm9pZC5pbnRlbnQuYWN0aW9uLk1BSU4iIC8+CiAgICAgICAgICAgICAgICA8Y2F0ZWdvcnkgYW5kcm9pZDpuYW1lPSJhbmRyb2lkLmludGVudC5jYXRlZ29yeS5MQVVOQ0hFUiIgLz4KICAgICAgICAgICAgPC9pbnRlbnQtZmlsdGVyPgogICAgICAgIDwvYWN0aXZpdHk+CiAgICA8L2FwcGxpY2F0aW9uPgo8L21hbmlmZXN0Pg==" | base64 -d > app/src/main/AndroidManifest.xml
package com.projetopqd.app
mkdir -p app/src/main/java/com/projetopqd/app
cat << 'EOF' > app/src/main/java/com/projetopqd/app/MainActivity.kt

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
        val novaLista = listOf(reg).plus(registros)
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
            NavigationBar(containerColor = CardDark, contentColor = TextLight, tonalElevation = 0.dp) {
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
                    DropdownMenuItem(
                        text = { Text("Semana $sem") },
                        onClick = { onMudarSemana(sem); menuAberto = false }
                    )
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
        0 to ("Segunda-feira • FORÇA SUPERIOR" to listOf(
            "Barra Fixa (Rumo às 25)" to "5 séries submáximas limpas",
            "Flexão de Braço" to "4x 20-30 repetições controladas",
            "Isometria na Barra" to "3x tempo máximo no queixo acima"
        )),
        1 to ("Terça-feira • TIROS DE VELOCIDADE" to listOf(
            "Aquecimento + Trote" to "10 min leve",
            "Tiros de 400m" to "6x 400m forte com 90s descanso",
            "Desaquecimento" to "5 min caminhada/trote"
        )),
        2 to ("Quarta-feira • RESISTÊNCIA" to listOf(
            "Pirâmide Barra Fixa" to "1-2-3-4-5-4-3-2-1 reps",
            "Flexão Explosiva" to "4x 15 repetições",
            "Abdominal Supra/Infra" to "4x 30 repetições"
        )),
        3 to ("Quinta-feira • CORRIDA TROTE" to listOf(
            "Trote Contínuo" to "30 a 40 min em ritmo confortável",
            "Mobilidade Articular" to "10 min foco em quadril e tornozelo"
        )),
        4 to ("Sexta-feira • SIMULADO TAF" to listOf(
            "Máximo de Barra" to "Buscar recorde (Meta: 25)",
            "Máximo de Flexão" to "Sem pausa excessiva",
            "Corrida 12 min" to "Buscar 3.200m+"
        )),
        5 to ("Sábado • RODAGEM LEVE" to listOf(
            "Trote Regenerativo" to "20 a 25 min solto",
            "Abdominal Remador" to "4x 25 repetições"
        )),
        6 to ("Domingo • DESCANSO" to listOf(
            "Recuperação Muscular" to "Hidratação, sono e alongamento"
        ))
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
                    modifier = Modifier
                        .size(42.dp)
                        .clip(CircleShape)
                        .background(if (ativo) OliveAccent else CardDark)
                        .clickable { diaSel = idx },
                    contentAlignment = Alignment.Center
                ) {
                    Text(nome, color = if (ativo) BgDark else TextLight, fontWeight = FontWeight.Bold, fontSize = 12.sp)
                }
            }
        }
        Spacer(modifier = Modifier.height(16.dp))
EOF
