mkdir -p app/src/main/java/com/projetopqd/app
mkdir -p app/src/main/res/drawable
mkdir -p app/src/main/res/values
IMG_FILE=$(ls *.jpg *.png 2>/dev/null | head -n 1)
if [ -n "$IMG_FILE" ]; then
  cp "$IMG_FILE" app/src/main/res/drawable/ic_launcher_pqd.jpg
fi

cat << 'EOF' > settings.gradle
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
}
rootProject.name = "ProjetoPQD"
include ':app'
EOF

cat << 'EOF' > build.gradle
plugins {
    id 'com.android.application' version '8.5.2' apply false
    id 'org.jetbrains.kotlin.android' version '1.9.24' apply false
}
EOF

cat << 'EOF' > gradle.properties
org.gradle.jvmargs=-Xmx2048m -Dfile.encoding=UTF-8
android.useAndroidX=true
kotlin.code.style=official
EOF

cat << 'EOF' > app/build.gradle
plugins {
    id 'com.android.application'
    id 'org.jetbrains.kotlin.android'
}
android {
    namespace 'com.projetopqd.app'
    compileSdk 34
    defaultConfig {
        applicationId "com.projetopqd.app"
        minSdk 24
        targetSdk 34
        versionCode 2
        versionName "2.0"
    }
    buildFeatures {
        compose true
    }
    composeOptions {
        kotlinCompilerExtensionVersion '1.5.14'
    }
    compileOptions {
        sourceCompatibility JavaVersion.VERSION_17
        targetCompatibility JavaVersion.VERSION_17
    }
    kotlinOptions {
        jvmTarget = '17'
    }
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

cat << 'EOF' > app/src/main/res/values/strings.xml
<resources>
    <string name="app_name">Projeto PQD</string>
</resources>
EOF

cat << 'EOF' > app/src/main/AndroidManifest.xml
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://android.com">
    <application
        android:allowBackup="true"
        android:icon="@drawable/ic_launcher_pqd"
        android:roundIcon="@drawable/ic_launcher_pqd"
        android:label="@string/app_name"
        android:supportsRtl="true"
        android:theme="@android:style/Theme.Material.NoActionBar">
        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:windowSoftInputMode="adjustResize">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
    </application>
</manifest>
EOF

cat << 'EOF' > app/src/main/java/com/projetopqd/app/MainActivity.kt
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
            NavigationBar(
                containerColor = CardDark,
                contentColor = TextLight,
                tonalElevation = 8.dp
            ) {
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
        Box(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding)
                .padding(horizontal = 16.dp)
        ) {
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
        modifier = Modifier
            .fillMaxWidth()
            .statusBarsPadding()
            .padding(horizontal = 16.dp, vertical = 12.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.SpaceBetween
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Image(
                painter = painterResource(id = R.drawable.ic_launcher_pqd),
                contentDescription = "Logo PQD",
                modifier = Modifier
                    .size(46.dp)
                    .clip(CircleShape)
                    .border(1.5.dp, GoldAccent, CircleShape)
            )
            Spacer(modifier = Modifier.width(12.dp))
            Column {
                Text(
                    "PREPARAÇÃO • DISCIPLINA • EVOLUÇÃO",
                    color = GoldAccent,
                    fontSize = 9.sp,
                    fontWeight = FontWeight.Bold
                )
                Text(
                    "PROJETO PQD",
                    color = TextLight,
                    fontSize = 20.sp,
                    fontWeight = FontWeight.ExtraBold
                )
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
