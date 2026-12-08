// IpeOS: o miolo do cartão (marcador na cor de destaque, tipo, hora, título, texto, fechar).
import QtQuick

Item {
    id: c
    property var dados: null
    property var tema: null
    signal fechar()
    signal abrir()

    readonly property bool temDados: dados !== null && dados !== undefined

    // A bolinha continua viva dentro do cartão: é o marcador à esquerda.
    Rectangle {
        id: marca
        x: 16; y: 18
        width: 10; height: 10; radius: 5
        color: c.temDados && c.dados.erro ? c.tema.v.erro : c.tema.corDestaque
    }

    Column {
        anchors { left: marca.right; leftMargin: 12; right: fechar.left; rightMargin: 8; top: parent.top; topMargin: 12 }
        spacing: 2
        Text {
            text: c.temDados ? (c.dados.rotulo.toUpperCase() + "  ·  " + c.dados.hora) : ""
            color: c.tema.corTexto2
            font.pixelSize: 10; font.letterSpacing: 0.8; font.weight: Font.DemiBold
        }
        Text {
            width: parent.width
            text: c.temDados ? c.dados.titulo : ""
            color: c.tema.corTexto
            font.pixelSize: 14; font.weight: Font.DemiBold
            elide: Text.ElideRight
        }
        Text {
            width: parent.width
            text: c.temDados ? c.dados.texto : ""
            color: c.tema.corTexto2
            font.pixelSize: 12
            elide: Text.ElideRight
            visible: text.length > 0
        }
    }

    // Botão fechar (×): pequeno, só ganha cor quando o mouse passa.
    Rectangle {
        id: fechar
        anchors { right: parent.right; top: parent.top; margins: 10 }
        width: 22; height: 22; radius: 11
        color: area.containsMouse ? Qt.rgba(c.tema.corTexto.r, c.tema.corTexto.g, c.tema.corTexto.b, 0.10) : "transparent"
        Text { anchors.centerIn: parent; text: "×"; color: c.tema.corTexto2; font.pixelSize: 15 }
        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: c.fechar() }
    }

    // Clique no resto do cartão (usado nos cartões extras da lista)
    MouseArea { anchors.fill: parent; z: -1; onClicked: c.abrir() }
}
