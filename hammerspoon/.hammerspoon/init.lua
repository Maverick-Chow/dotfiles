require("hs.ipc")
hs.ipc.cliInstall()

hs.loadSpoon("AeroHUD")
spoon.AeroHUD:configure({
  position = "center",
  duration = 0.8,
  showAppIcons = true,
  theme = "auto",
  peekKey = "alt",
  peekDelay = 0.1,
}):start()
