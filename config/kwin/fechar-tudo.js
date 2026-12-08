// IpeOS: fecha todas as janelas "normais" (não mexe no painel nem na área de trabalho).
// Cada programa ainda pergunta se há arquivo não salvo.
// API do KWin 6 (Plasma 6). Se mudar em versões futuras, ajustar aqui.
var janelas = workspace.windowList();
for (var i = 0; i < janelas.length; i++) {
    var j = janelas[i];
    if (j.normalWindow && !j.desktopWindow && !j.dock) {
        j.closeWindow();
    }
}
