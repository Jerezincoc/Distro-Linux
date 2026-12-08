// IpeOS: a mesma bolinha numa janela comum, para testar fora do Plasma
// (ipeos-bolinha --janela-comum). Não fica presa no canto.
import QtQuick
import QtQuick.Window

Window {
    width: 380
    height: 320
    visible: false
    color: "#5A5751"        // fundo cinza só para enxergar a bolinha no teste
    title: "IpeOS bolinha (teste)"
    Bolinha {}
}
