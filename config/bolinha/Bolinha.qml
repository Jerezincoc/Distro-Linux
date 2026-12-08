// IpeOS: a bolinha que vira cartão.
// Estados:  vazio (nada na tela) -> bolinha (aviso esperando) -> cartao (aviso aberto)
//           -> lista (você clicou na bolinha: mostra até 3 avisos) -> volta a bolinha.
// Movimento: abre em 250 ms, fecha em 200 ms, curva cubic-bezier(0.2, 0, 0, 1), sem quique.
// "Reduzir movimento": a forma não cresce; só aparece e some com um esmaecer curto.
import QtQuick

Item {
    id: raiz
    anchors.fill: parent

    // ---- vindo do Python (ponte.visual) ----
    readonly property var v: ponte.visual
    readonly property color corDestaque: v.destaque
    readonly property color corFundo: v.fundo
    readonly property color corTexto: v.texto
    readonly property color corTexto2: v.texto2
    readonly property real fator: v.fator          // velocidade das animações do sistema
    readonly property bool reduzir: v.reduzir || v.fator === 0
    readonly property string canto: v.canto
    readonly property bool emCima: canto.indexOf("superior") === 0
    readonly property bool aDireita: canto.indexOf("direito") > 0

    function ms(t) { return Math.round(t * fator) }
    readonly property var curva: [0.2, 0, 0, 1, 1, 1]   // cubic-bezier(0.2, 0, 0, 1)

    // ---- medidas ----
    readonly property int tamBolinha: 14
    readonly property int larguraCartao: 340
    readonly property int alturaCartao: 78

    // ---- estado ----
    property string estado: "vazio"
    ListModel { id: fila }                  // avisos esperando, o mais novo primeiro

    Connections {
        target: ponte
        function onChegou(c) {
            fila.insert(0, c)
            while (fila.count > 5) fila.remove(fila.count - 1)
            if (c.soBolinha) {               // Standby: telas apagadas, só acende a bolinha
                if (raiz.estado === "vazio") raiz.estado = "bolinha"
                return
            }
            // Do nada: primeiro nasce a bolinha, um instante depois ela vira cartão.
            if (raiz.estado === "vazio" && !raiz.reduzir) {
                raiz.estado = "bolinha"
                nascer.restart()
            } else {
                raiz.estado = "cartao"
                fechaSozinho.restart()
            }
        }
    }

    Timer {
        id: nascer
        interval: Math.max(1, raiz.ms(160))
        onTriggered: { raiz.estado = "cartao"; fechaSozinho.restart() }
    }

    Timer {
        id: fechaSozinho
        interval: raiz.v.segundos * 1000
        running: false
        onTriggered: if (!hover.hovered && raiz.estado === "cartao") raiz.estado = "bolinha"
    }

    function dispensar(i) {
        if (i >= 0 && i < fila.count) fila.remove(i)
        if (fila.count === 0) estado = "vazio"
        else if (estado === "cartao") estado = "bolinha"
    }

    // A área que recebe o mouse (o resto da janela deixa o clique passar).
    readonly property rect areaMouse: {
        var x1 = Math.min(forma.x, extras.height > 0 ? extras.x : forma.x)
        var y1 = Math.min(forma.y, extras.height > 0 ? extras.y : forma.y)
        var x2 = Math.max(forma.x + forma.width, extras.height > 0 ? extras.x + extras.width : 0)
        var y2 = Math.max(forma.y + forma.height, extras.height > 0 ? extras.y + extras.height : 0)
        return Qt.rect(x1, y1, x2 - x1, y2 - y1)
    }
    onAreaMouseChanged: atualizarMascara()
    onEstadoChanged: atualizarMascara()
    function atualizarMascara() {
        if (estado === "vazio") ponte.mascara(0, 0, 1, 1)
        else ponte.mascara(Math.floor(areaMouse.x), Math.floor(areaMouse.y),
                           Math.ceil(areaMouse.width), Math.ceil(areaMouse.height))
    }

    function agir(i) {
        if (i < fila.count) { ponte.abrir(fila.get(i)); dispensar(i) }
    }

    // ---- desenho ----
    // 1) A forma principal: bolinha <-> cartão, grudada no canto escolhido.
    Rectangle {
        id: forma
        readonly property bool aberto: raiz.estado === "cartao" || raiz.estado === "lista"
        readonly property var atual: fila.count > 0 ? fila.get(0) : null
        x: raiz.aDireita ? raiz.width - width : 0
        y: raiz.emCima ? 0 : raiz.height - height

        width: aberto ? raiz.larguraCartao : raiz.tamBolinha
        height: aberto ? raiz.alturaCartao : raiz.tamBolinha
        radius: aberto ? 16 : raiz.tamBolinha / 2
        color: aberto ? raiz.corFundo : (atual && atual.erro ? raiz.v.erro : raiz.corDestaque)
        border.width: aberto ? 1 : 0
        border.color: Qt.rgba(raiz.corTexto.r, raiz.corTexto.g, raiz.corTexto.b, 0.10)
        opacity: raiz.estado === "vazio" ? 0 : 1
        scale: raiz.estado === "vazio" && !raiz.reduzir ? 0.3 : 1
        transformOrigin: raiz.emCima ? (raiz.aDireita ? Item.TopRight : Item.TopLeft)
                                     : (raiz.aDireita ? Item.BottomRight : Item.BottomLeft)
        antialiasing: true

        Behavior on width  { enabled: !raiz.reduzir; NumberAnimation { duration: forma.aberto ? raiz.ms(250) : raiz.ms(200); easing.type: Easing.BezierSpline; easing.bezierCurve: raiz.curva } }
        Behavior on height { enabled: !raiz.reduzir; NumberAnimation { duration: forma.aberto ? raiz.ms(250) : raiz.ms(200); easing.type: Easing.BezierSpline; easing.bezierCurve: raiz.curva } }
        Behavior on radius { enabled: !raiz.reduzir; NumberAnimation { duration: raiz.ms(200); easing.type: Easing.BezierSpline; easing.bezierCurve: raiz.curva } }
        Behavior on color  { enabled: !raiz.reduzir; ColorAnimation { duration: raiz.ms(120) } }
        Behavior on opacity { NumberAnimation { duration: raiz.ms(150) } }
        Behavior on scale  { NumberAnimation { duration: raiz.ms(150); easing.type: Easing.BezierSpline; easing.bezierCurve: raiz.curva } }

        HoverHandler {
            id: hover
            onHoveredChanged: if (!hovered && raiz.estado === "cartao") fechaSozinho.restart()
        }

        // Mouse na forma: segura o cartão aberto; clique na bolinha abre a lista;
        // botão direito dispensa tudo.
        MouseArea {
            id: mouse
            anchors.fill: parent
            anchors.margins: forma.aberto ? 0 : -6   // bolinha pequena, área de clique um pouco maior
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: (ev) => {
                if (ev.button === Qt.RightButton) { fila.clear(); raiz.estado = "vazio"; return }
                if (raiz.estado === "bolinha") raiz.estado = "lista"
                else raiz.agir(0)
            }
        }

        // Número de avisos esperando (só quando há mais de um), ao lado da bolinha
        Text {
            visible: !forma.aberto && fila.count > 1
            anchors.verticalCenter: parent.verticalCenter
            x: raiz.aDireita ? -width - 6 : parent.width + 6
            text: fila.count
            color: raiz.corTexto2
            font.pixelSize: 11; font.weight: Font.DemiBold
        }

        CartaoConteudo {
            anchors.fill: parent
            dados: forma.atual
            tema: raiz
            visible: opacity > 0
            opacity: forma.aberto ? 1 : 0
            Behavior on opacity {
                SequentialAnimation {
                    // o texto entra depois da forma crescer (para não "espremer" letras)
                    PauseAnimation { duration: forma.aberto && !raiz.reduzir ? raiz.ms(150) : 0 }
                    NumberAnimation { duration: raiz.ms(forma.aberto ? 100 : 60) }
                }
            }
            onFechar: raiz.dispensar(0)
            onAbrir: raiz.agir(0)
        }
    }

    // 2) Na lista: os outros avisos esperando (até mais 2), abaixo (ou acima, nos cantos de baixo).
    Column {
        id: extras
        spacing: 8
        x: raiz.aDireita ? raiz.width - width : 0
        y: raiz.emCima ? forma.y + forma.height + 8 : forma.y - 8 - height
        HoverHandler { id: hoverExtras }
        Repeater {
            model: raiz.estado === "lista" ? Math.min(fila.count - 1, 2) : 0
            delegate: Rectangle {
                id: extra
                required property int index
                // nos cantos de baixo, o mais novo fica mais perto da forma principal
                readonly property int posFila: raiz.emCima ? index + 1 : Math.min(fila.count - 1, 2) - index
                width: raiz.larguraCartao; height: raiz.alturaCartao; radius: 16
                color: raiz.corFundo
                border.width: 1
                border.color: Qt.rgba(raiz.corTexto.r, raiz.corTexto.g, raiz.corTexto.b, 0.10)
                opacity: 0
                Component.onCompleted: opacity = 1
                Behavior on opacity { NumberAnimation { duration: raiz.ms(200) } }
                CartaoConteudo {
                    anchors.fill: parent
                    dados: fila.count > extra.posFila ? fila.get(extra.posFila) : null
                    tema: raiz
                    onFechar: raiz.dispensar(extra.posFila)
                    onAbrir: raiz.agir(extra.posFila)
                }
            }
        }
    }

    // Clique fora não existe (a janela deixa passar), então a lista fecha sozinha
    // depois de um tempo sem o mouse por perto.
    Timer {
        interval: 8000; repeat: true
        running: raiz.estado === "lista"
        onTriggered: if (!hover.hovered && !hoverExtras.hovered) raiz.estado = "bolinha"
    }
}
