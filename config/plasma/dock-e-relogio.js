// IpeOS: monta o dock (um por monitor) e o relógio da área de trabalho.
// Executado por scripts/usuario/10-desktop.sh via D-Bus (plasmashell evaluateScript).
// NÃO CONFIRMADO: as propriedades "lengthMode", "floating" e "hiding" da API de scripts
// do Plasma 6 devem ser testadas na VM (docs/testes-vm.md).

// 1) Remove os painéis atuais (o IpeOS usa só o dock). Rodar de novo recria tudo igual.
var antigos = panels();
for (var i = 0; i < antigos.length; i++) { antigos[i].remove(); }

var apps = [
  "applications:org.kde.dolphin.desktop",
  "applications:brave-browser.desktop",
  "applications:org.kde.konsole.desktop",
  "applications:codium.desktop",
  "applications:org.blender.Blender.desktop",
  "applications:com.valvesoftware.Steam.desktop",
  "applications:md.obsidian.Obsidian.desktop",
  "applications:org.onlyoffice.desktopeditors.desktop",
  "applications:ipeos-whatsapp.desktop",
  "applications:ipeos-modo-jogo.desktop",
  "applications:ipeos-modo-estudo.desktop",
  "applications:ipeos-modo-standby.desktop"
];

// 2) Um dock por monitor, embaixo (posição é mudável depois: botão direito > Editar painel).
for (var s = 0; s < screenCount; s++) {
  var p = new Panel;
  p.screen = s;
  p.location = "bottom";
  p.height = 56;
  p.hiding = "autohide";      // some e aparece quando o mouse chega na borda
  p.floating = true;          // solto da borda, estilo Mac
  p.lengthMode = "fit";       // largura cresce conforme entram apps
  p.alignment = "center";

  p.addWidget("org.kde.plasma.kickoff");              // botão Iniciar
  p.addWidget("org.kde.plasma.marginsseparator");
  var t = p.addWidget("org.kde.plasma.icontasks");    // apps (só ícones)
  t.currentConfigGroup = ["General"];
  t.writeConfig("launchers", apps);
  t.writeConfig("showOnlyCurrentDesktop", "false");
}

// 3) Área de trabalho: só um relógio (sem ícones; a pasta fica vazia, ver 10-desktop.sh).
var areas = desktops();
for (var d = 0; d < areas.length; d++) {
  if (areas[d].widgetIds.length === 0) {
    areas[d].addWidget("org.kde.plasma.digitalclock");
  }
}
