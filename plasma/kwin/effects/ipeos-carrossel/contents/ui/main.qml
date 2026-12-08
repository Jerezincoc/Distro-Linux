// IpeOS: apps recentes em carrossel, estilo celular (efeito do KWin em QML, Plasma 6).
//
//  Meta+Tab           abre / fecha
//  rodinha, setas,    passa de um app para outro (o mais recente fica à direita)
//  arrastar o cartão
//  clique / Enter     vai para o app
//  arrastar p/ cima,  fecha aquele app (o app ainda pergunta se houver arquivo não salvo)
//  × ou Delete
//  "Fechar tudo"      fecha todos; se algum parece ter arquivo não salvo, pergunta antes
//  Esc / clique fora  sai sem mudar nada
//
// Por que um efeito do KWin (e não um script ou um widget): só o KWin (o compositor)
// enxerga as miniaturas das janelas no Wayland. É a mesma tecnologia da Visão Geral do Plasma,
// usando só a API pública "org.kde.kwin" (SceneEffect, WindowThumbnail, Workspace).
import QtQuick
import QtQuick.Effects
import org.kde.kirigami as Kirigami
import org.kde.kwin

SceneEffect {
    id: efeito

    // ---- cores do IpeOS (seguem o tema claro/escuro e a cor de destaque do sistema) ----
    readonly property color corDestaque: Kirigami.Theme.highlightColor     // ipê #E8B931 por padrão
    readonly property color corFundo: Kirigami.Theme.backgroundColor
    readonly property color corTexto: Kirigami.Theme.textColor
    readonly property color corTexto2: Kirigami.Theme.disabledTextColor
    readonly property int dur: Kirigami.Units.longDuration                   // ~200 ms; 0 se "reduzir movimento"
    readonly property var curva: [0.2, 0, 0, 1, 1, 1]                        // cubic-bezier(0.2, 0, 0, 1)

    // ---- estado ----
    property var janelas: []          // as janelas, da mais recente para a mais antiga
    property string telaDoCarrossel: ""
    property bool perguntando: false  // a caixinha "Fechar tudo?" está aberta
    property var suspeitas: []        // janelas que parecem ter arquivo não salvo

    // Título com sinal de "não salvo": "*arquivo", "arquivo*", "● arquivo", "(modificado)"...
    function pareceNaoSalvo(w) {
        var t = w.caption || ""
        return /^\s*\*|\*\s*(\[|—|–|-|$)|●|•\s|\[modificad|\(modificad|\[modified|\(modified|\bnão salvo/i.test(t)
    }

    function janelaValida(w) {
        if (!w || w.deleted || !w.normalWindow || w.skipSwitcher || w.transient) return false
        if (w.onAllDesktops) return true
        var ds = w.desktops || []
        for (var i = 0; i < ds.length; i++) if (ds[i] === Workspace.currentDesktop) return true
        return ds.length === 0
    }

    function reconstruir() {
        var pilha = Workspace.stackingOrder || []
        var lista = []
        for (var i = pilha.length - 1; i >= 0; i--)          // de cima (mais recente) para baixo
            if (janelaValida(pilha[i])) lista.push(pilha[i])
        janelas = lista
    }

    function abrir() {
        reconstruir()
        telaDoCarrossel = Workspace.activeScreen ? Workspace.activeScreen.name : ""
        perguntando = false
        visible = true
    }

    function sair() { visible = false; perguntando = false }

    function irPara(w) {
        if (!w) return sair()
        if (w.minimized) w.minimized = false
        Workspace.activeWindow = w
        sair()
    }

    // Pede ao app para fechar. Se ele não fechar logo (está perguntando "salvar?"),
    // o carrossel sai da frente para você ver a pergunta.
    property var pendentes: []
    function fechar(w) {
        if (!w || !w.closeable) return
        pendentes = pendentes.concat([w])
        w.closeWindow()
        conferir.restart()
    }
    Timer {
        id: conferir
        interval: 600
        onTriggered: {
            efeito.reconstruir()
            var aindaAbertas = efeito.pendentes.filter(function (w) { return efeito.janelas.indexOf(w) >= 0 })
            efeito.pendentes = []
            if (aindaAbertas.length > 0 || efeito.janelas.length === 0) efeito.sair()
        }
    }

    function fecharTudo(confirmado) {
        var s = janelas.filter(pareceNaoSalvo)
        if (s.length > 0 && !confirmado) { suspeitas = s; perguntando = true; return }
        perguntando = false
        var todas = janelas.slice()
        for (var i = 0; i < todas.length; i++) fechar(todas[i])
    }

    Connections {
        target: Workspace
        function onWindowRemoved() { if (efeito.visible) efeito.reconstruir() }
    }

    ShortcutHandler {
        name: "IpeOS apps recentes"
        text: "IpeOS: apps recentes (carrossel)"
        sequence: "Meta+Tab"
        onActivated: efeito.visible ? efeito.sair() : efeito.abrir()
    }

    // ------------------------------------------------------------------
    // Uma "tela" deste efeito para cada monitor. O carrossel aparece só
    // no monitor onde está o mouse; os outros ficam só escurecidos.
    // ------------------------------------------------------------------
    delegate: Item {
        id: tela
        readonly property bool principal: SceneView.screen && SceneView.screen.name === efeito.telaDoCarrossel
        focus: principal

        DesktopBackground {
            anchors.fill: parent
            activity: Workspace.currentActivity
            desktop: Workspace.currentDesktop
            outputName: tela.SceneView.screen ? tela.SceneView.screen.name : ""
        }
        Rectangle {   // véu na cor de fundo: calmo, sem desfoque pesado
            anchors.fill: parent
            color: efeito.corFundo
            opacity: 0
            Component.onCompleted: opacity = 0.82
            Behavior on opacity { NumberAnimation { duration: efeito.dur } }
        }
        MouseArea { anchors.fill: parent; onClicked: efeito.sair() }   // clique fora: sai

        Keys.onEscapePressed: efeito.perguntando ? (efeito.perguntando = false) : efeito.sair()
        Keys.onLeftPressed: carrossel.incrementCurrentIndex()          // esquerda = mais antigo
        Keys.onRightPressed: carrossel.decrementCurrentIndex()
        Keys.onTabPressed: carrossel.incrementCurrentIndex()
        Keys.onReturnPressed: efeito.irPara(efeito.janelas[carrossel.currentIndex])
        Keys.onEnterPressed: efeito.irPara(efeito.janelas[carrossel.currentIndex])
        Keys.onDeletePressed: efeito.fechar(efeito.janelas[carrossel.currentIndex])

        // Título
        Text {
            visible: tela.principal
            anchors { top: parent.top; topMargin: parent.height * 0.08; horizontalCenter: parent.horizontalCenter }
            text: efeito.janelas.length === 0 ? "Nenhum app aberto"
                  : (efeito.janelas.length === 1 ? "1 app aberto" : efeito.janelas.length + " apps abertos")
            color: efeito.corTexto2
            font.pixelSize: 15; font.weight: Font.DemiBold; font.letterSpacing: 0.4
        }

        // ---- o carrossel ----
        ListView {
            id: carrossel
            visible: tela.principal
            enabled: !efeito.perguntando
            anchors.centerIn: parent
            width: parent.width
            height: parent.height * 0.62
            orientation: ListView.Horizontal
            layoutDirection: Qt.RightToLeft      // o mais recente à direita, como no celular
            spacing: Math.round(parent.width * 0.025)
            model: efeito.janelas
            currentIndex: efeito.janelas.length > 1 ? 1 : 0   // começa no app anterior (troca rápida)
            readonly property real larguraCartao: Math.round(parent.width * 0.42)
            preferredHighlightBegin: (width - larguraCartao) / 2
            preferredHighlightEnd: (width + larguraCartao) / 2
            highlightRangeMode: ListView.StrictlyEnforceRange
            highlightMoveDuration: efeito.dur                 // 200 ms entre cartões
            highlightMoveVelocity: -1
            snapMode: ListView.SnapOneItem
            boundsBehavior: Flickable.StopAtBounds
            cacheBuffer: width

            // Rodinha do mouse: um app por "clique" da rodinha
            WheelHandler {
                property real acumulado: 0
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                onWheel: (ev) => {
                    acumulado += (ev.angleDelta.y !== 0 ? ev.angleDelta.y : ev.angleDelta.x)
                    while (acumulado >= 120) { carrossel.decrementCurrentIndex(); acumulado -= 120 }
                    while (acumulado <= -120) { carrossel.incrementCurrentIndex(); acumulado += 120 }
                }
            }

            delegate: Item {
                id: item
                required property var modelData
                required property int index
                readonly property bool atual: ListView.isCurrentItem
                readonly property bool naoSalvo: efeito.pareceNaoSalvo(modelData)
                width: carrossel.larguraCartao
                height: carrossel.height

                scale: atual ? 1 : 0.86
                opacity: atual ? 1 : 0.6
                Behavior on scale { NumberAnimation { duration: efeito.dur; easing.type: Easing.BezierSpline; easing.bezierCurve: efeito.curva } }
                Behavior on opacity { NumberAnimation { duration: efeito.dur } }

                // Cabeçalho: ícone + nome da janela (+ aviso de "não salvo")
                Row {
                    id: cabecalho
                    anchors { left: cartao.left; right: cartao.right; bottom: cartao.top; bottomMargin: 10 }
                    spacing: 8
                    Kirigami.Icon {
                        source: item.modelData.icon
                        width: 22; height: 22
                    }
                    Rectangle {
                        visible: item.naoSalvo
                        anchors.verticalCenter: parent.verticalCenter
                        width: 8; height: 8; radius: 4
                        color: efeito.corDestaque
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        width: cabecalho.width - 40
                        text: (item.naoSalvo ? "não salvo  ·  " : "") + item.modelData.caption
                        color: efeito.corTexto
                        font.pixelSize: 13; font.weight: Font.DemiBold
                        elide: Text.ElideRight
                    }
                }

                // O cartão: miniatura viva da janela, cantos arredondados
                Item {
                    id: cartao
                    readonly property real proporcao: item.modelData.height > 0 ? item.modelData.width / item.modelData.height : 16 / 9
                    width: Math.min(parent.width, (parent.height - 40) * proporcao)
                    height: width / proporcao
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 40 + arrastar.translation.y * (arrastar.translation.y < 0 ? 1 : 0.15)
                    opacity: 1 + Math.min(0, arrastar.translation.y) / (height * 1.2)

                    Rectangle {   // moldura (aparece se a miniatura não carregar, ex.: minimizada)
                        id: moldura
                        anchors.fill: parent
                        radius: 18
                        color: Qt.rgba(efeito.corTexto.r, efeito.corTexto.g, efeito.corTexto.b, 0.06)
                        border.width: 1
                        border.color: Qt.rgba(efeito.corTexto.r, efeito.corTexto.g, efeito.corTexto.b, 0.12)
                        Kirigami.Icon {
                            anchors.centerIn: parent
                            width: 64; height: 64
                            source: item.modelData.icon
                            visible: item.modelData.minimized
                        }
                    }
                    WindowThumbnail {
                        id: miniatura
                        anchors.fill: parent
                        client: item.modelData
                        visible: false            // desenhada pelo MultiEffect abaixo (cantos redondos)
                    }
                    MultiEffect {
                        anchors.fill: parent
                        source: miniatura
                        maskEnabled: true
                        maskSource: mascara
                        visible: !item.modelData.minimized
                    }
                    Rectangle { id: mascara; anchors.fill: parent; radius: 18; visible: false; layer.enabled: true }

                    // Botão × (aparece com o mouse em cima ou no cartão atual)
                    Rectangle {
                        anchors { top: parent.top; right: parent.right; margins: 10 }
                        width: 30; height: 30; radius: 15
                        visible: item.atual || hoverCartao.hovered
                        color: Qt.rgba(efeito.corFundo.r, efeito.corFundo.g, efeito.corFundo.b, 0.85)
                        Text { anchors.centerIn: parent; text: "×"; color: efeito.corTexto; font.pixelSize: 18 }
                        TapHandler { onTapped: efeito.fechar(item.modelData) }
                    }

                    HoverHandler { id: hoverCartao }
                    TapHandler {
                        onTapped: item.atual ? efeito.irPara(item.modelData) : (carrossel.currentIndex = item.index)
                    }
                    // Arrastar para cima fecha o app (como no celular)
                    DragHandler {
                        id: arrastar
                        target: null
                        xAxis.enabled: false
                        onActiveChanged: if (!active && translation.y < -cartao.height * 0.3) efeito.fechar(item.modelData)
                    }
                }
            }
        }

        // ---- botão "Fechar tudo" ----
        Rectangle {
            id: botaoFecharTudo
            visible: tela.principal && efeito.janelas.length > 0
            anchors { bottom: parent.bottom; bottomMargin: parent.height * 0.07; horizontalCenter: parent.horizontalCenter }
            width: rotulo.implicitWidth + 40; height: 40; radius: 20
            color: hoverBotao.hovered ? Qt.rgba(efeito.corTexto.r, efeito.corTexto.g, efeito.corTexto.b, 0.14)
                                      : Qt.rgba(efeito.corTexto.r, efeito.corTexto.g, efeito.corTexto.b, 0.08)
            Behavior on color { ColorAnimation { duration: efeito.dur / 2 } }
            Text { id: rotulo; anchors.centerIn: parent; text: "Fechar tudo"; color: efeito.corTexto; font.pixelSize: 14; font.weight: Font.DemiBold }
            HoverHandler { id: hoverBotao }
            TapHandler { onTapped: efeito.fecharTudo(false) }
        }

        // ---- caixinha "Fechar tudo?" (só se algum app parece ter arquivo não salvo) ----
        Rectangle {
            visible: tela.principal && efeito.perguntando
            anchors.fill: parent
            color: Qt.rgba(0, 0, 0, 0.35)
            MouseArea { anchors.fill: parent; onClicked: efeito.perguntando = false }

            Rectangle {
                anchors.centerIn: parent
                width: Math.min(460, parent.width * 0.8)
                height: coluna.implicitHeight + 48
                radius: 20
                color: efeito.corFundo
                border.width: 1
                border.color: Qt.rgba(efeito.corTexto.r, efeito.corTexto.g, efeito.corTexto.b, 0.12)
                MouseArea { anchors.fill: parent }   // clique dentro não fecha

                Column {
                    id: coluna
                    anchors { left: parent.left; right: parent.right; top: parent.top; margins: 24 }
                    spacing: 12
                    Text { text: "Fechar tudo?"; color: efeito.corTexto; font.pixelSize: 18; font.weight: Font.DemiBold }
                    Text {
                        width: parent.width; wrapMode: Text.WordWrap
                        color: efeito.corTexto2; font.pixelSize: 13
                        text: (efeito.suspeitas.length === 1 ? "Este app parece ter arquivo não salvo:" : "Estes apps parecem ter arquivo não salvo:")
                    }
                    Repeater {
                        model: efeito.suspeitas
                        delegate: Row {
                            required property var modelData
                            spacing: 8
                            Rectangle { width: 8; height: 8; radius: 4; color: efeito.corDestaque; anchors.verticalCenter: parent.verticalCenter }
                            Text { text: modelData.caption; color: efeito.corTexto; font.pixelSize: 13; elide: Text.ElideRight; width: coluna.width - 16 }
                        }
                    }
                    Text {
                        width: parent.width; wrapMode: Text.WordWrap
                        color: efeito.corTexto2; font.pixelSize: 13
                        text: "Cada um vai perguntar se você quer salvar antes de fechar."
                    }
                    Row {
                        anchors.right: parent.right
                        spacing: 10
                        Rectangle {
                            width: t1.implicitWidth + 32; height: 38; radius: 19
                            color: Qt.rgba(efeito.corTexto.r, efeito.corTexto.g, efeito.corTexto.b, 0.08)
                            Text { id: t1; anchors.centerIn: parent; text: "Cancelar"; color: efeito.corTexto; font.pixelSize: 14 }
                            TapHandler { onTapped: efeito.perguntando = false }
                        }
                        Rectangle {   // botão principal: amarelo ipê com texto escuro (regra do design)
                            width: t2.implicitWidth + 32; height: 38; radius: 19
                            color: efeito.corDestaque
                            Text { id: t2; anchors.centerIn: parent; text: "Fechar tudo"; color: "#292824"; font.pixelSize: 14; font.weight: Font.DemiBold }
                            TapHandler { onTapped: efeito.fecharTudo(true) }
                        }
                    }
                }
            }
        }
    }
}
