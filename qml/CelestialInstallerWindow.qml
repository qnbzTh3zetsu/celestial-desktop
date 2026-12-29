import QtQuick
import QtQuick.Window
import QtQuick.Controls
import QtQuick.Layouts

Window {
    id: installerRoot
    width: 1020
    height: 670
    minimumWidth: 860
    minimumHeight: 580
    visible: false
    title: "Install Celestial OS 1.0"
    color: "#090710"

    property int stepIndex: 0
    property string langCode: "en"
    property string selectedLanguage: "English (Philippines)"
    property string selectedTimezone: "Philippines — Asia/Manila (UTC+8)"
    property string tzSearchQuery: ""
    property string selectedKeyboard: "English (US)"
    property string partitionMode: "erase"
    property int selectedDiskIndex: 0
    property string fullName: "Celestial User"
    property string userName: "celestial"
    property string hostName: "celestial-pc"
    property string userPassword: ""
    property bool requireLockPassword: true
    property bool installing: false
    property bool installComplete: false
    property real installProgress: 0.0
    property string installStageText: ""

    readonly property var languages: [
        { code: "en", label: "English (Philippines)" },
        { code: "tl", label: "Filipino (Pilipinas)" },
        { code: "es", label: "Español (España / Latinoamérica)" },
        { code: "fr", label: "Français (France / Canada)" },
        { code: "de", label: "Deutsch (Deutschland)" },
        { code: "ja", label: "日本語 (日本)" },
        { code: "ko", label: "한국어 (대한민국)" },
        { code: "zh", label: "简体中文 (中国 / 新加坡)" },
        { code: "id", label: "Bahasa Indonesia" },
        { code: "vi", label: "Tiếng Việt (Việt Nam)" },
        { code: "pt", label: "Português (Brasil / Portugal)" },
        { code: "ru", label: "Русский (Россия)" }
    ]

    readonly property var translations: ({
        "en": {
            welcome: "Welcome to Celestial OS 1.0",
            welcomeSub: "Cosmic Liquid Glass desktop built on Raye Linux. Choose your language to begin.",
            regionTitle: "Country & Timezone",
            regionSub: "Search any country or city worldwide and test your keyboard layout.",
            storageTitle: "Storage & Disk Setup",
            storageSub: "Select target drive and installation mode.",
            accountTitle: "Create Your Account",
            accountSub: "Set up your administrator profile and Celestial Lock Screen security.",
            summaryTitle: "Ready to Install Celestial OS",
            doneTitle: "Installation Complete",
            back: "‹ Back",
            next: "Continue ›",
            installNow: "Install Now",
            finish: "Finish & Close",
            s0: "Welcome", s1: "Region", s2: "Storage", s3: "Account", s4: "Install"
        },
        "tl": {
            welcome: "Maligayang pagdating sa Celestial OS 1.0",
            welcomeSub: "Cosmic Liquid Glass desktop na gawa sa Raye Linux. Piliin ang iyong wika.",
            regionTitle: "Bansa at Timezone",
            regionSub: "Maghanap ng kahit anong bansa o lungsod at subukan ang iyong keyboard.",
            storageTitle: "Imbakan at Disk",
            storageSub: "Piliin ang target na drive at paraan ng pag-install.",
            accountTitle: "Gumawa ng Account",
            accountSub: "I-set up ang iyong profile at seguridad ng Celestial Lock Screen.",
            summaryTitle: "Handa nang i-install ang Celestial OS",
            doneTitle: "Tapos na ang Pag-install",
            back: "‹ Bumalik",
            next: "Magpatuloy ›",
            installNow: "I-install Ngayon",
            finish: "Tapusin at Isara",
            s0: "Simula", s1: "Rehiyon", s2: "Disk", s3: "Account", s4: "I-install"
        },
        "es": {
            welcome: "Bienvenido a Celestial OS 1.0",
            welcomeSub: "Escritorio Liquid Glass cósmico basado en Raye Linux. Elige tu idioma.",
            regionTitle: "País y Zona Horaria",
            regionSub: "Busca cualquier país o ciudad del mundo y prueba tu teclado.",
            storageTitle: "Almacenamiento y Discos",
            storageSub: "Selecciona el disco de destino y el modo de instalación.",
            accountTitle: "Crea tu Cuenta",
            accountSub: "Configura tu perfil de administrador y la pantalla de bloqueo.",
            summaryTitle: "Listo para instalar Celestial OS",
            doneTitle: "Instalación Completada",
            back: "‹ Atrás",
            next: "Continuar ›",
            installNow: "Instalar Ahora",
            finish: "Finalizar y Cerrar",
            s0: "Inicio", s1: "Región", s2: "Disco", s3: "Cuenta", s4: "Instalar"
        },
        "fr": {
            welcome: "Bienvenue sur Celestial OS 1.0",
            welcomeSub: "Bureau cosmique Liquid Glass basé sur Raye Linux. Choisissez votre langue.",
            regionTitle: "Pays et Fuseau Horaire",
            regionSub: "Recherchez n'importe quel pays ou ville et testez votre clavier.",
            storageTitle: "Stockage et Disques",
            storageSub: "Sélectionnez le disque cible et le mode d'installation.",
            accountTitle: "Créer votre Compte",
            accountSub: "Configurez votre profil administrateur et l'écran de verrouillage.",
            summaryTitle: "Prêt à installer Celestial OS",
            doneTitle: "Installation Terminée",
            back: "‹ Retour",
            next: "Continuer ›",
            installNow: "Installer",
            finish: "Terminer",
            s0: "Accueil", s1: "Région", s2: "Disque", s3: "Compte", s4: "Installer"
        },
        "de": {
            welcome: "Willkommen bei Celestial OS 1.0",
            welcomeSub: "Kosmischer Liquid-Glass-Desktop auf Raye-Linux-Basis. Sprache wählen.",
            regionTitle: "Land & Zeitzone",
            regionSub: "Suchen Sie nach einem beliebigen Land oder einer Stadt weltweit.",
            storageTitle: "Speicher & Festplatte",
            storageSub: "Ziellaufwerk und Installationsmodus auswählen.",
            accountTitle: "Benutzerkonto erstellen",
            accountSub: "Administratorprofil und Sperrbildschirm-Sicherheit einrichten.",
            summaryTitle: "Bereit zur Installation von Celestial OS",
            doneTitle: "Installation abgeschlossen",
            back: "‹ Zurück",
            next: "Weiter ›",
            installNow: "Jetzt installieren",
            finish: "Fertigstellen",
            s0: "Start", s1: "Region", s2: "Speicher", s3: "Konto", s4: "Installieren"
        },
        "ja": {
            welcome: "Celestial OS 1.0 へようこそ",
            welcomeSub: "Raye Linux ベースのコズミック Liquid Glass デスクトップ。言語を選択してください。",
            regionTitle: "国とタイムゾーン",
            regionSub: "世界中の国や都市を検索し、キーボードレイアウトを確認します。",
            storageTitle: "ストレージとディスク設定",
            storageSub: "インストール先のドライブと方式を選択してください。",
            accountTitle: "アカウントの作成",
            accountSub: "管理者プロフィールとロック画面のセキュリティを設定します。",
            summaryTitle: "Celestial OS のインストール準備完了",
            doneTitle: "インストール完了",
            back: "‹ 戻る",
            next: "次へ ›",
            installNow: "今すぐインストール",
            finish: "完了して閉じる",
            s0: "ようこそ", s1: "地域", s2: "ディスク", s3: "アカウント", s4: "インストール"
        },
        "ko": {
            welcome: "Celestial OS 1.0에 오신 것을 환영합니다",
            welcomeSub: "Raye Linux 기반 코스믹 Liquid Glass 데스크톱. 언어를 선택하세요.",
            regionTitle: "국가 및 시간대",
            regionSub: "전 세계 국가 또는 도시를 검색하고 키보드를 테스트하세요.",
            storageTitle: "저장소 및 디스크 설정",
            storageSub: "대상 드라이브와 설치 모드를 선택하세요.",
            accountTitle: "계정 만들기",
            accountSub: "관리자 프로필과 잠금 화면 보안을 설정합니다.",
            summaryTitle: "Celestial OS 설치 준비 완료",
            doneTitle: "설치 완료",
            back: "‹ 이전",
            next: "계속 ›",
            installNow: "지금 설치",
            finish: "완료 및 닫기",
            s0: "환영", s1: "지역", s2: "저장소", s3: "계정", s4: "설치"
        },
        "zh": {
            welcome: "欢迎使用 Celestial OS 1.0",
            welcomeSub: "基于 Raye Linux 的宇宙液态玻璃桌面系统。请选择您的语言。",
            regionTitle: "国家与时区",
            regionSub: "搜索全球任意国家或城市并测试键盘布局。",
            storageTitle: "存储与磁盘设置",
            storageSub: "选择目标磁盘和安装模式。",
            accountTitle: "创建您的账户",
            accountSub: "设置管理员账户与锁屏安全密码。",
            summaryTitle: "准备安装 Celestial OS",
            doneTitle: "安装完成",
            back: "‹ 上一步",
            next: "继续 ›",
            installNow: "立即安装",
            finish: "完成并关闭",
            s0: "欢迎", s1: "地区", s2: "磁盘", s3: "账户", s4: "安装"
        },
        "id": {
            welcome: "Selamat datang di Celestial OS 1.0",
            welcomeSub: "Desktop Liquid Glass kosmik berbasis Raye Linux. Pilih bahasa Anda.",
            regionTitle: "Negara & Zona Waktu",
            regionSub: "Cari negara atau kota di seluruh dunia dan uji keyboard Anda.",
            storageTitle: "Penyimpanan & Disk",
            storageSub: "Pilih drive tujuan dan mode instalasi.",
            accountTitle: "Buat Akun Anda",
            accountSub: "Atur profil administrator dan keamanan layar kunci.",
            summaryTitle: "Siap Menginstal Celestial OS",
            doneTitle: "Instalasi Selesai",
            back: "‹ Kembali",
            next: "Lanjutkan ›",
            installNow: "Instal Sekarang",
            finish: "Selesai & Tutup",
            s0: "Mulai", s1: "Wilayah", s2: "Disk", s3: "Akun", s4: "Instal"
        },
        "vi": {
            welcome: "Chào mừng đến với Celestial OS 1.0",
            welcomeSub: "Giao diện Liquid Glass vũ trụ trên nền Raye Linux. Chọn ngôn ngữ của bạn.",
            regionTitle: "Quốc gia & Múi giờ",
            regionSub: "Tìm kiếm bất kỳ quốc gia hoặc thành phố nào trên thế giới.",
            storageTitle: "Ổ đĩa & Phân vùng",
            storageSub: "Chọn ổ đĩa đích và chế độ cài đặt.",
            accountTitle: "Tạo Tài khoản",
            accountSub: "Thiết lập hồ sơ quản trị và bảo mật màn hình khóa.",

summaryTitle: "Sẵn sàng cài đặt Celestial OS",
doneTitle: "Cài đặt Hoàn tất",
back: "‹ Quay lại",
next: "Tiếp tục ›",
installNow: "Cài đặt Ngay",
finish: "Hoàn tất",
s0: "Chào mừng", s1: "Khu vực", s2: "Ổ đĩa", s3: "Tài khoản", s4: "Cài đặt"
},
"pt": {
welcome: "Bem-vindo ao Celestial OS 1.0",
welcomeSub: "Desktop cósmico Liquid Glass baseado no Raye Linux. Escolha seu idioma.",
regionTitle: "País e Fuso Horário",
regionSub: "Pesquise qualquer país ou cidade do mundo e teste seu teclado.",
storageTitle: "Armazenamento e Disco",
storageSub: "Selecione a unidade de destino e o modo de instalação.",
accountTitle: "Crie sua Conta",
accountSub: "Configure seu perfil de administrador e a tela de bloqueio.",
summaryTitle: "Pronto para instalar o Celestial OS",
doneTitle: "Instalação Concluída",
back: "‹ Voltar",
next: "Continuar ›",
installNow: "Instalar Agora",
finish: "Concluir",
s0: "Início", s1: "Região", s2: "Disco", s3: "Conta", s4: "Instalar"
},
"ru": {
welcome: "Добро пожаловать в Celestial OS 1.0",
welcomeSub: "Космический рабочий стол Liquid Glass на базе Raye Linux. Выберите язык.",
regionTitle: "Страна и часовой пояс",
regionSub: "Найдите любую страну или город мира и проверьте раскладку.",
storageTitle: "Хранилище и диски",
storageSub: "Выберите целевой диск и режим установки.",
accountTitle: "Создание учётной записи",
accountSub: "Настройте профиль администратора и экран блокировки.",
summaryTitle: "Готово к установке Celestial OS",
doneTitle: "Установка завершена",
back: "‹ Назад",
next: "Далее ›",
installNow: "Установить",
finish: "Завершить",
s0: "Старт", s1: "Регион", s2: "Диск", s3: "Профиль", s4: "Установка"
}
})
function tr(key) {
var dict = translations[langCode] || translations["en"]
return dict[key] || translations["en"][key] || key
}
readonly property var worldTimezones: [
"Philippines — Asia/Manila (UTC+8)",
"United States (East) — America/New_York (UTC-5)",
"United States (Central) — America/Chicago (UTC-6)",
"United States (Pacific) — America/Los_Angeles (UTC-8)",
"Canada (Toronto) — America/Toronto (UTC-5)",
"Canada (Vancouver) — America/Vancouver (UTC-8)",
"Mexico — America/Mexico_City (UTC-6)",
"Brazil — America/Sao_Paulo (UTC-3)",
"Argentina — America/Argentina/Buenos_Aires (UTC-3)",
"United Kingdom — Europe/London (UTC+0)",
"Ireland — Europe/Dublin (UTC+0)",
"France — Europe/Paris (UTC+1)",
"Germany — Europe/Berlin (UTC+1)",
"Spain — Europe/Madrid (UTC+1)",
"Italy — Europe/Rome (UTC+1)",
"Netherlands — Europe/Amsterdam (UTC+1)",
"Sweden — Europe/Stockholm (UTC+1)",
"Poland — Europe/Warsaw (UTC+1)",
"Ukraine — Europe/Kyiv (UTC+2)",
"Turkey — Europe/Istanbul (UTC+3)",
"Russia (Moscow) — Europe/Moscow (UTC+3)",
"United Arab Emirates — Asia/Dubai (UTC+4)",
"Saudi Arabia — Asia/Riyadh (UTC+3)",
"India — Asia/Kolkata (UTC+5:30)",
"Pakistan — Asia/Karachi (UTC+5)",
"Thailand — Asia/Bangkok (UTC+7)",
"Vietnam — Asia/Ho_Chi_Minh (UTC+7)",
"Indonesia (Jakarta) — Asia/Jakarta (UTC+7)",
"Singapore — Asia/Singapore (UTC+8)",
"Malaysia — Asia/Kuala_Lumpur (UTC+8)",
"China — Asia/Shanghai (UTC+8)",
"Hong Kong — Asia/Hong_Kong (UTC+8)",
"Taiwan — Asia/Taipei (UTC+8)",
"Japan — Asia/Tokyo (UTC+9)",
"South Korea — Asia/Seoul (UTC+9)",
"Australia (Sydney) — Australia/Sydney (UTC+10)",
"Australia (Perth) — Australia/Perth (UTC+8)",
"New Zealand — Pacific/Auckland (UTC+12)",
"South Africa — Africa/Johannesburg (UTC+2)",
"Egypt — Africa/Cairo (UTC+2)",
"Nigeria — Africa/Lagos (UTC+1)",
"UTC — Coordinated Universal Time (UTC+0)"
]
function filteredTimezones() {
var q = tzSearchQuery.trim().toLowerCase()
if (q.length === 0)
return worldTimezones
var out = []
for (var i = 0; i < worldTimezones.length; i++) {
if (worldTimezones[i].toLowerCase().indexOf(q) !== -1)
out.push(worldTimezones[i])
}
return out
}
function resetInstaller() {
stepIndex = 0
installing = false
installComplete = false
installProgress = 0.0
installStageText = "Preparing Celestial OS system image…"
}
Timer {
id: installSimTimer
interval: 220
repeat: true
running: installerRoot.installing && !installerRoot.installComplete
onTriggered: {
installerRoot.installProgress = Math.min(1.0, installerRoot.installProgress + 0.045)
if (installerRoot.installProgress < 0.25)
installerRoot.installStageText = "Formatting partitions & mounting target filesystem…"
else if (installerRoot.installProgress < 0.55)
installerRoot.installStageText = "Deploying Celestial OS 1.0 Liquid Glass desktop & Celestial-Dark theme…"
else if (installerRoot.installProgress < 0.80)
installerRoot.installStageText = "Creating user '" + installerRoot.userName + "' & configuring Celestial Lock Screen…"
else if (installerRoot.installProgress < 0.99)
installerRoot.installStageText = "Installing UEFI bootloader & Celestial Plymouth splash…"
else {
installerRoot.installStageText = installerRoot.tr("doneTitle")
installerRoot.installing = false
installerRoot.installComplete = true
}
}
}
Rectangle {
anchors.fill: parent
gradient: Gradient {
GradientStop { position: 0.0; color: "#140E29" }
GradientStop { position: 0.55; color: "#0B0818" }
GradientStop { position: 1.0; color: "#06040E" }
}
}
RowLayout {
anchors.fill: parent
anchors.margins: 16
spacing: 16
// Left Milestone Sidebar
Rectangle {
Layout.preferredWidth: 235
Layout.fillHeight: true
radius: 22
gradient: Gradient {
GradientStop { position: 0.0; color: "#D61D1734" }
GradientStop { position: 1.0; color: "#C8120E22" }
}
border.width: 1
border.color: "#559D84D8"
ColumnLayout {
anchors.fill: parent
anchors.margins: 18
spacing: 12
RowLayout {
spacing: 10
Rectangle {
width: 36
height: 36
radius: 11
color: "#4B327A"
border.width: 1
border.color: "#93E7C4"
Text {
anchors.centerIn: parent
text: "✦"
color: "#93E7C4"
font.pixelSize: 18
font.bold: true
}
}
ColumnLayout {
spacing: 1
Text { text: "CELESTIAL OS"; color: "#F3EFFF"; font.pixelSize: 15; font.bold: true; font.letterSpacing: 1 }
Text { text: "SYSTEM INSTALLER"; color: "#93E7C4"; font.pixelSize: 10; font.bold: true }
}
}
Rectangle { Layout.fillWidth: true; height: 1; color: "#389D84D8" }
Repeater {
model: [
installerRoot.tr("s0"),
installerRoot.tr("s1"),
installerRoot.tr("s2"),
installerRoot.tr("s3"),
installerRoot.tr("s4")
]
delegate: Rectangle {
required property string modelData
required property int index
readonly property bool isCurrent: installerRoot.stepIndex === index
readonly property bool isDone: installerRoot.stepIndex > index || installerRoot.installComplete
Layout.fillWidth: true
Layout.preferredHeight: 46
radius: 13
color: isCurrent ? "#5E453276" : "transparent"
border.width: 1
border.color: isCurrent ? "#8593E7C4" : "transparent"
RowLayout {
anchors.fill: parent
anchors.margins: 10
spacing: 10
Rectangle {
width: 24
height: 24
radius: 12
color: isDone ? "#3A7A65" : isCurrent ? "#5C3F94" : "#2D2345"
border.width: 1
border.color: isDone || isCurrent ? "#93E7C4" : "#557B65B0"
Text {
anchors.centerIn: parent
text: isDone ? "✓" : String(index + 1)
color: "#F3EFFF"
font.pixelSize: 11
font.bold: true
}
}
Text {
Layout.fillWidth: true
text: modelData
color: isCurrent || isDone ? "#F5F2FF" : "#A9A2C2"
font.pixelSize: 13
font.bold: isCurrent
}
}
}
}
Item { Layout.fillHeight: true }
Text {
text: "Celestial OS 1.0 · Raye Linux"
color: "#8E87A8"
font.pixelSize: 10
}
}
}
// Right Step Content Card
Rectangle {
Layout.fillWidth: true
Layout.fillHeight: true
radius: 22
gradient: Gradient {
GradientStop { position: 0.0; color: "#C8161128" }
GradientStop { position: 1.0; color: "#D80E0B1C" }
}
border.width: 1
border.color: "#488871C2"
WindowControls {
targetWindow: installerRoot
anchors.top: parent.top
anchors.right: parent.right
anchors.topMargin: 16
anchors.rightMargin: 18
}
ColumnLayout {
anchors.fill: parent
anchors.margins: 26
anchors.topMargin: 44
spacing: 14
StackLayout {
Layout.fillWidth: true
Layout.fillHeight: true
currentIndex: installerRoot.stepIndex
// STEP 0: WELCOME & 12-LANGUAGE GRID
ColumnLayout {
spacing: 12
Image {
Layout.alignment: Qt.AlignHCenter
Layout.preferredWidth: 130
Layout.preferredHeight: 80
source: "qrc:/qt/qml/Celestial/assets/celestial-galaxy-emblem.png"
fillMode: Image.PreserveAspectFit
sourceSize: Qt.size(260, 160)
}
Text {
Layout.alignment: Qt.AlignHCenter
text: installerRoot.tr("welcome")
color: "#F5F2FF"
font.pixelSize: 24
font.bold: true
}
Text {
Layout.alignment: Qt.AlignHCenter
text: installerRoot.tr("welcomeSub")
color: "#A9A2C2"
font.pixelSize: 12
}
GridView {
Layout.fillWidth: true
Layout.fillHeight: true
clip: true
cellWidth: Math.floor(width / 3)
cellHeight: 54
model: installerRoot.languages
delegate: Item {
required property var modelData
width: GridView.view.cellWidth
height: GridView.view.cellHeight
Rectangle {
readonly property bool active: installerRoot.langCode === modelData.code
anchors.fill: parent
anchors.margins: 4
radius: 12
color: active ? "#4D34665A" : "#44281F45"
border.width: active ? 2 : 1
border.color: active ? "#93E7C4" : "#557E67B5"
Text {
anchors.centerIn: parent
width: parent.width - 16
horizontalAlignment: Text.AlignHCenter
elide: Text.ElideRight
text: modelData.label
color: active ? "#93E7C4" : "#F1ECFF"
font.pixelSize: 12
font.bold: active
}
MouseArea {
anchors.fill: parent
cursorShape: Qt.PointingHandCursor
onClicked: {
installerRoot.langCode = modelData.code
installerRoot.selectedLanguage = modelData.label
}
}
}
}
}
}
// STEP 1: GLOBAL COUNTRY & TIMEZONE PICKER
ColumnLayout {
spacing: 12
Text { text: installerRoot.tr("regionTitle"); color: "#F5F2FF"; font.pixelSize: 24; font.bold: true }
Text { text: installerRoot.tr("regionSub"); color: "#A9A2C2"; font.pixelSize: 12 }
Rectangle {
Layout.fillWidth: true
Layout.preferredHeight: 38
radius: 11
color: "#452A2147"
border.width: 1
border.color: tzSearchInput.activeFocus ? "#93E7C4" : "#55826BB8"
RowLayout {
anchors.fill: parent
anchors.leftMargin: 12
anchors.rightMargin: 10
spacing: 8
Text { text: "⌕"; color: "#93E7C4"; font.pixelSize: 15 }
TextField {
id: tzSearchInput
Layout.fillWidth: true
placeholderText: "Search country, city, or UTC offset (e.g. Philippines, Japan, USA, London)…"
placeholderTextColor: "#8A83A3"
color: "#F1ECFF"
font.pixelSize: 12
background: Item {}
onTextChanged: installerRoot.tzSearchQuery = text
}
}
}
ListView {
Layout.fillWidth: true
Layout.fillHeight: true
clip: true
spacing: 6
model: installerRoot.filteredTimezones()
delegate: Rectangle {
required property string modelData
readonly property bool active: installerRoot.selectedTimezone === modelData
width: ListView.view.width
height: 42
radius: 11
color: active ? "#4D34665A" : "#44281F45"
border.width: active ? 2 : 1
border.color: active ? "#93E7C4" : "#557E67B5"
RowLayout {
anchors.fill: parent
anchors.leftMargin: 14
anchors.rightMargin: 14
Text {
text: modelData
color: active ? "#93E7C4" : "#F1ECFF"
font.pixelSize: 12
font.bold: active
Layout.fillWidth: true
}
Text {
visible: active
text: "✓ Selected"
color: "#93E7C4"
font.pixelSize: 11
font.bold: true
}
}
MouseArea {
anchors.fill: parent
cursorShape: Qt.PointingHandCursor
onClicked: installerRoot.selectedTimezone = modelData
}
}
}
Rectangle {
Layout.fillWidth: true
Layout.preferredHeight: 68
radius: 12
color: "#44281F45"
border.width: 1
border.color: "#557E67B5"
RowLayout {
anchors.fill: parent
anchors.margins: 12
spacing: 10
Text { text: "Keyboard (" + installerRoot.selectedKeyboard + "):"; color: "#CFC9E4"; font.pixelSize: 12 }
TextField {
Layout.fillWidth: true
placeholderText: "Type here to test your keyboard…"
color: "#F3EFFF"
placeholderTextColor: "#8E87A8"
}
}
}
}
// STEP 2: STORAGE & PARTITIONING
ColumnLayout {
spacing: 12
Text { text: installerRoot.tr("storageTitle"); color: "#F5F2FF"; font.pixelSize: 24; font.bold: true }
Text { text: installerRoot.tr("storageSub"); color: "#A9A2C2"; font.pixelSize: 12 }
Repeater {
model: systemMonitor.storageVolumes
delegate: Rectangle {
required property var modelData
required property int index
readonly property bool active: installerRoot.selectedDiskIndex === index
Layout.fillWidth: true
Layout.preferredHeight: 64
radius: 14
color: active ? "#4D34665A" : "#44281F45"
border.width: active ? 2 : 1
border.color: active ? "#93E7C4" : "#557E67B5"
RowLayout {
anchors.fill: parent
anchors.margins: 14
ColumnLayout {
Layout.fillWidth: true
spacing: 2
Text { text: modelData.device || "Target Disk"; color: "#F3EFFF"; font.pixelSize: 14; font.bold: true }
Text { text: "Mount: " + modelData.mountPoints.join(", "); color: "#A9A2C2"; font.pixelSize: 11 }
}
Text {
text: active ? "Selected Target" : "Click to select"
color: active ? "#93E7C4" : "#A9A2C2"
font.pixelSize: 12
font.bold: active
}
}
MouseArea {
anchors.fill: parent
cursorShape: Qt.PointingHandCursor
onClicked: installerRoot.selectedDiskIndex = index
}
}
}
RowLayout {
Layout.fillWidth: true
spacing: 12
Repeater {
model: [
{ id: "erase", title: "Erase Disk & Install Celestial OS", desc: "Automatically creates EFI & root partitions with Liquid Glass defaults" },
{ id: "dual",  title: "Install Alongside Existing OS",   desc: "Shrinks available space to keep your existing OS intact" }
]
delegate: Rectangle {
required property var modelData
readonly property bool active: installerRoot.partitionMode === modelData.id
Layout.fillWidth: true
Layout.preferredHeight: 90
radius: 14
color: active ? "#4D34665A" : "#44281F45"
border.width: active ? 2 : 1
border.color: active ? "#93E7C4" : "#557E67B5"
ColumnLayout {
anchors.fill: parent
anchors.margins: 14
spacing: 4
Text { text: modelData.title; color: active ? "#93E7C4" : "#F3EFFF"; font.pixelSize: 13; font.bold: true }
Text { text: modelData.desc; color: "#A9A2C2"; font.pixelSize: 11; wrapMode: Text.WordWrap; Layout.fillWidth: true }
}
MouseArea {
anchors.fill: parent
cursorShape: Qt.PointingHandCursor
onClicked: installerRoot.partitionMode = modelData.id
}
}
}
}
Item { Layout.fillHeight: true }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: systemInstallerBackend.mokEnabled ? 172 : 52
                            radius: 14
                            color: "#4D2B204D"
                            border.width: 1
                            border.color: systemInstallerBackend.mokEnabled ? "#93E7C4" : "#557E67B5"

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 8

                                RowLayout {
                                    Layout.fillWidth: true
                                    Text {
                                        text: "Secure Boot MOK Code (For Locked-BIOS / Secure Boot PCs)"
                                        color: "#F3EFFF"
                                        font.pixelSize: 13
                                        font.bold: true
                                        Layout.fillWidth: true
                                    }
                                    Switch {
                                        checked: systemInstallerBackend.mokEnabled
                                        onToggled: systemInstallerBackend.mokEnabled = checked
                                    }
                                }

                                RowLayout {
                                    visible: systemInstallerBackend.mokEnabled
                                    Layout.fillWidth: true
                                    spacing: 8

                                    Rectangle {
                                        Layout.preferredWidth: 160
                                        Layout.preferredHeight: 34
                                        radius: 9
                                        color: "#1B1330"
                                        border.width: 1
                                        border.color: "#93E7C4"
                                        Text {
                                            anchors.centerIn: parent
                                            text: systemInstallerBackend.mokCode
                                            color: "#93E7C4"
                                            font.family: "Monospace"
                                            font.pixelSize: 16
                                            font.bold: true
                                            font.letterSpacing: 2
                                        }
                                    }

                                    Button {
                                        text: installerRoot.mokCopied ? "✓ Copied" : "Copy Code"
                                        implicitHeight: 34
                                        onClicked: { systemInstallerBackend.copyMokCodeToClipboard(); installerRoot.mokCopied = true }
                                    }

                                    Button {
                                        text: "New Code"
                                        implicitHeight: 34
                                        onClicked: { installerRoot.mokCopied = false; systemInstallerBackend.regenerateMokCode() }
                                    }

                                    Text {
                                        text: "No clock timer · Consumed after reboot attempt"
                                        color: "#CFC9E4"
                                        font.pixelSize: 11
                                        Layout.fillWidth: true
                                        elide: Text.ElideRight
                                    }
                                }

                                Rectangle {
                                    visible: systemInstallerBackend.mokEnabled
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 72
                                    radius: 10
                                    color: "#3814274A"
                                    border.width: 1
                                    border.color: "#6667A8FF"

                                    ColumnLayout {
                                        anchors.fill: parent
                                        anchors.margins: 8
                                        spacing: 2
                                        Text {
                                            text: "First time on Linux? Do not worry about the blue screen on reboot!"
                                            color: "#93E7C4"
                                            font.pixelSize: 11
                                            font.bold: true
                                        }
                                        Text {
                                            text: "Your Celestial OS desktop is safe. On first reboot, press any key -> select Enroll MOK -> Continue -> Yes -> type " + systemInstallerBackend.mokCode + " -> Reboot. If skipped or mistyped, reboot the USB or re-enroll in Settings."
                                            color: "#E8E6F5"
                                            font.pixelSize: 10
                                            wrapMode: Text.WordWrap
                                            Layout.fillWidth: true
                                        }
                                    }
                                }
                            }
                        }
}
// STEP 3: ACCOUNT & LOCK SCREEN SECURITY
ColumnLayout {
spacing: 12
Text { text: installerRoot.tr("accountTitle"); color: "#F5F2FF"; font.pixelSize: 24; font.bold: true }
Text { text: installerRoot.tr("accountSub"); color: "#A9A2C2"; font.pixelSize: 12 }
GridLayout {
columns: 2
Layout.fillWidth: true
columnSpacing: 12
rowSpacing: 10
ColumnLayout {
Layout.fillWidth: true
Text { text: "Full Name"; color: "#CFC9E4"; font.pixelSize: 12 }
TextField {
Layout.fillWidth: true
text: installerRoot.fullName
onTextChanged: installerRoot.fullName = text
color: "#F3EFFF"
}
}
ColumnLayout {
Layout.fillWidth: true
Text { text: "Username"; color: "#CFC9E4"; font.pixelSize: 12 }
TextField {
Layout.fillWidth: true
text: installerRoot.userName
onTextChanged: installerRoot.userName = text
color: "#F3EFFF"
}
}
ColumnLayout {
Layout.fillWidth: true
Text { text: "Password"; color: "#CFC9E4"; font.pixelSize: 12 }
TextField {
Layout.fillWidth: true
echoMode: TextInput.Password
placeholderText: "Create password"
text: installerRoot.userPassword
onTextChanged: installerRoot.userPassword = text
color: "#F3EFFF"
}
}
ColumnLayout {
Layout.fillWidth: true
Text { text: "Computer Hostname"; color: "#CFC9E4"; font.pixelSize: 12 }
TextField {
Layout.fillWidth: true
text: installerRoot.hostName
onTextChanged: installerRoot.hostName = text
color: "#F3EFFF"
}
}
}
Rectangle {
Layout.fillWidth: true
Layout.preferredHeight: 58
radius: 14
color: "#44281F45"
border.width: 1
border.color: "#557E67B5"
RowLayout {
anchors.fill: parent
anchors.margins: 14
Text {
text: "Require password on Celestial Lock Screen"
color: "#F1ECFF"
font.pixelSize: 13
Layout.fillWidth: true
}
Switch {
checked: installerRoot.requireLockPassword
onToggled: installerRoot.requireLockPassword = checked
}
}
}
Item { Layout.fillHeight: true }
}
// STEP 4: SUMMARY & LIVE INSTALL PROGRESS
ColumnLayout {
spacing: 14
Text {
text: installerRoot.installComplete ? installerRoot.tr("doneTitle") : installerRoot.tr("summaryTitle")
color: "#F5F2FF"
font.pixelSize: 24
font.bold: true
}
Rectangle {
Layout.fillWidth: true
Layout.preferredHeight: 168
radius: 16
color: "#44281F45"
border.width: 1
border.color: "#7593E7C4"
ColumnLayout {
anchors.fill: parent
anchors.margins: 16
spacing: 6
Text { text: "• Language: " + installerRoot.selectedLanguage; color: "#F1ECFF"; font.pixelSize: 13 }
Text { text: "• Country & Timezone: " + installerRoot.selectedTimezone; color: "#F1ECFF"; font.pixelSize: 13 }
Text { text: "• Storage Mode: " + (installerRoot.partitionMode === "erase" ? "Erase Disk & Install Celestial OS" : "Install Alongside Existing OS"); color: "#F1ECFF"; font.pixelSize: 13 }
Text { text: "• User Account: " + installerRoot.fullName + " (" + installerRoot.userName + "@" + installerRoot.hostName + ")"; color: "#93E7C4"; font.pixelSize: 13; font.bold: true }
Text { text: "• Desktop & Theme: Celestial OS 1.0 Liquid Glass + Celestial-Dark Icon Theme"; color: "#CDBDFF"; font.pixelSize: 13 }
}
}
ColumnLayout {
visible: installerRoot.installing || installerRoot.installComplete
Layout.fillWidth: true
spacing: 8
RowLayout {
Layout.fillWidth: true
Text {
text: installerRoot.installStageText
color: "#93E7C4"
font.pixelSize: 13
font.bold: true
Layout.fillWidth: true
}
Text {
text: Math.round(installerRoot.installProgress * 100) + "%"
color: "#F5F2FF"
font.pixelSize: 13
font.bold: true
}
}
Rectangle {
Layout.fillWidth: true
height: 12
radius: 6
color: "#2D2345"
Rectangle {
width: parent.width * installerRoot.installProgress
height: parent.height
radius: 6
color: "#93E7C4"
}
}
}
Item { Layout.fillHeight: true }
}
}
// Bottom Navigation Bar
RowLayout {
Layout.fillWidth: true
spacing: 10
Button {
visible: installerRoot.stepIndex > 0 && !installerRoot.installing && !installerRoot.installComplete
text: installerRoot.tr("back")
implicitHeight: 38
leftPadding: 16
rightPadding: 16
onClicked: installerRoot.stepIndex -= 1
}
Item { Layout.fillWidth: true }
Button {
id: primaryActionBtn
implicitHeight: 40
leftPadding: 20
rightPadding: 20
enabled: !installerRoot.installing
text: installerRoot.installComplete
? installerRoot.tr("finish")
: installerRoot.stepIndex === 4
? installerRoot.tr("installNow")
: installerRoot.tr("next")
onClicked: {
if (installerRoot.installComplete) {
installerRoot.resetInstaller()
installerRoot.close()
} else if (installerRoot.stepIndex < 4) {
installerRoot.stepIndex += 1
} else {
installerRoot.installing = true
}
}
background: Rectangle {
radius: 12
color: primaryActionBtn.enabled ? "#3A7A65" : "#2D2345"
border.width: 1
border.color: primaryActionBtn.enabled ? "#93E7C4" : "#557B65B0"
}
contentItem: Text {
text: primaryActionBtn.text
color: "#F3FFF9"
font.pixelSize: 13
font.bold: true
horizontalAlignment: Text.AlignHCenter
verticalAlignment: Text.AlignVCenter
}
}
}
}
}
}
}
