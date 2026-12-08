import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: page
    property string cfg_Papel: "sol"
    property alias cfg_Destaque: destaque.text
    property alias cfg_ReduzirMovimento: reduzir.checked
    property string cfg_Estacao

    QQC2.ComboBox {
        id: papel
        Kirigami.FormData.label: "Papel de parede:"
        textRole: "text"; valueRole: "value"
        onActivated: page.cfg_Papel = currentValue
        model: [
            { text: "Sol do dia", value: "sol" }, { text: "Areia", value: "areia" },
            { text: "Aurora", value: "aurora" }, { text: "Água", value: "agua" },
            { text: "Constelações", value: "const" }, { text: "Estações", value: "estacoes" }
        ]
        Component.onCompleted: currentIndex = Math.max(0, indexOfValue(page.cfg_Papel))
    }
    QQC2.TextField {
        id: destaque
        Kirigami.FormData.label: "Cor de destaque (hex):"
        placeholderText: "E8B931"
    }
    QQC2.CheckBox { id: reduzir; text: "Reduzir movimento" }
}
