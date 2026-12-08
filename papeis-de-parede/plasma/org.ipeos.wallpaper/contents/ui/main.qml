// IpeOS: papel de parede animado para o KDE Plasma 6.
// Carrega a página web (../../web/index.html) dentro de um QtWebEngine e
// pausa quando: (1) uma janela maximizada/tela cheia cobre este monitor,
// (2) o modo Jogo ou Standby está ativo (arquivo escrito pelo ipeos-modo em ~/.local/state/ipeos/modo).
// STATUS: escrito sem poder testar num Plasma real. Ver README.
import QtQuick
import Qt.labs.platform 1.1 as Labs
import QtWebEngine
import org.kde.plasma.plasmoid
import org.kde.taskmanager as TaskManager
import org.kde.plasma.plasma5support as P5Support

WallpaperItem {
    id: root

    property bool janelaCobrindo: false
    property bool modoPausa: false
    readonly property bool pausar: janelaCobrindo || modoPausa

    // ---- janelas que cobrem este monitor ----
    TaskManager.TasksModel {
        id: tarefas
        filterByScreen: true
        filterByVirtualDesktop: true
        filterByActivity: true
        filterMinimized: true
        groupMode: TaskManager.TasksModel.GroupDisabled
        screenGeometry: root.parent ? root.parent.screenGeometry : Qt.rect(0, 0, 0, 0)
        onDataChanged: reavaliar()
        onCountChanged: reavaliar()
    }
    function reavaliar() {
        let cobre = false
        for (let i = 0; i < tarefas.count; i++) {
            const idx = tarefas.index(i, 0)
            if (tarefas.data(idx, TaskManager.AbstractTasksModel.IsMaximized) ||
                tarefas.data(idx, TaskManager.AbstractTasksModel.IsFullScreen)) { cobre = true; break }
        }
        janelaCobrindo = cobre
    }

    // ---- modo Jogo / Standby (arquivo-bandeira escrito pelos atalhos de modo) ----
    P5Support.DataSource {
        id: sh
        engine: "executable"
        connectedSources: []
        onNewData: (src, data) => {
            const m = (data.stdout || "").trim()
            root.modoPausa = (m === "jogo" || m === "standby")
            disconnectSource(src)
        }
    }
    Timer {
        interval: 3000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: sh.connectSource("cat \"${XDG_STATE_HOME:-$HOME/.local/state}/ipeos/modo\" 2>/dev/null || true")
    }

    // ---- a página ----
    WebEngineView {
        id: web
        anchors.fill: parent
        backgroundColor: "#201F1D"
        // A página é um arquivo só: não precisa ler outros arquivos nem acessar a internet.
        settings.localContentCanAccessFileUrls: false
        settings.localContentCanAccessRemoteUrls: false
        settings.showScrollBars: false
        url: "file://" + root.configuration.PastaWeb.replace("%HOME%", Labs.StandardPaths.writableLocation(Labs.StandardPaths.HomeLocation).toString().replace("file://", "")) + "?ui=0"
                + "&w=" + root.configuration.Papel
                + "&accent=" + root.configuration.Destaque
                + "&season=" + root.configuration.Estacao
                + "&reduce=" + (root.configuration.ReduzirMovimento ? 1 : 0)
        onLoadingChanged: (req) => { if (req.status === WebEngineView.LoadSucceededStatus) aplicarPausa() }
    }
    // Mantém o mouse chegando na página mesmo com o desktop por baixo.
    function aplicarPausa() {
        web.runJavaScript("window.ipeos && window.ipeos.setPaused(" + root.pausar + ")")
    }
    onPausarChanged: aplicarPausa()
}
