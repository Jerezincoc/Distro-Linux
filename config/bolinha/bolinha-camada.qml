// IpeOS: janela da bolinha no Wayland do Plasma.
// "layer-shell" é o jeito do Wayland de prender algo num canto da tela, por cima das
// janelas comuns, sem aparecer no dock nem roubar o teclado. Vem no pacote layer-shell-qt.
import QtQuick
import QtQuick.Window
import org.kde.layershell 1.0 as LayerShell

Window {
    id: janela
    readonly property string canto: ponte.visual.canto
    readonly property int margem: 14

    width: 380
    height: 320
    visible: false          // o Python escolhe o monitor e só depois mostra
    color: "transparent"
    title: "IpeOS bolinha"

    LayerShell.Window.scope: "ipeos-bolinha"
    LayerShell.Window.layer: LayerShell.Window.LayerTop
    LayerShell.Window.keyboardInteractivity: LayerShell.Window.KeyboardInteractivityNone
    LayerShell.Window.exclusionZone: -1     // não empurra janelas nem o dock
    LayerShell.Window.anchors: (canto.indexOf("superior") === 0 ? LayerShell.Window.AnchorTop : LayerShell.Window.AnchorBottom)
                             | (canto.indexOf("direito") > 0 ? LayerShell.Window.AnchorRight : LayerShell.Window.AnchorLeft)
    LayerShell.Window.margins.top: margem
    LayerShell.Window.margins.bottom: margem
    LayerShell.Window.margins.left: margem
    LayerShell.Window.margins.right: margem

    Bolinha {}
}
