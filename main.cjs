const { app, BrowserWindow, Menu, shell, net, ipcMain, dialog } = require("electron");
const path = require("node:path");

const ONLINE_URL = "https://playswiper.com/?desktop=1";
const APP_NAME = "Swiper";
let mainWindow;
let loadingOffline = false;

function isSafeExternal(url) {
  try { return new URL(url).protocol === "https:"; }
  catch { return false; }
}

function isTrustedAppUrl(url) {
  try {
    const host = new URL(url).hostname.toLowerCase();
    return host === "playswiper.com" ||
      host === "www.playswiper.com" ||
      host.endsWith(".playswiper.com") ||
      host === "upghyzhawctughyojwpo.supabase.co" ||
      ["accounts.google.com", "appleid.apple.com", "github.com", "www.facebook.com"].includes(host);
  } catch { return false; }
}

async function loadLauncher() {
  if (!mainWindow || mainWindow.isDestroyed()) return;
  loadingOffline = false;
  await mainWindow.loadFile(path.join(__dirname, "launcher.html"));
}

async function loadOffline(reason = "connection-unavailable") {
  if (!mainWindow || mainWindow.isDestroyed() || loadingOffline) return;
  loadingOffline = true;
  try {
    await mainWindow.loadFile(path.join(__dirname, "offline.html"), { query: { reason } });
  } finally {
    loadingOffline = false;
  }
}

async function loadOnline() {
  if (!mainWindow || mainWindow.isDestroyed()) return;
  if (!net.isOnline()) return loadOffline("offline");
  loadingOffline = false;
  try {
    await mainWindow.loadURL(ONLINE_URL);
  } catch {
    await loadOffline("connection-unavailable");
  }
}

function createWindow() {
  mainWindow = new BrowserWindow({
    width: 1440,
    height: 900,
    minWidth: 1040,
    minHeight: 680,
    center: true,
    show: false,
    backgroundColor: "#07090d",
    title: "Swiper",
    autoHideMenuBar: true,
    webPreferences: {
      preload: path.join(__dirname, "preload.cjs"),
      contextIsolation: true,
      nodeIntegration: false,
      sandbox: true,
      spellcheck: false
    }
  });

  mainWindow.once("ready-to-show", () => {
    mainWindow.show();
    mainWindow.focus();
  });
  mainWindow.on("closed", () => { mainWindow = null; });
  mainWindow.webContents.setWindowOpenHandler(({ url }) => {
    try {
      if (isTrustedAppUrl(url)) mainWindow.loadURL(url);
      else if (isSafeExternal(url)) shell.openExternal(url);
    } catch {}
    return { action: "deny" };
  });
  mainWindow.webContents.on("will-navigate", (event, url) => {
    if (url.startsWith("file:")) return;
    try { if (isTrustedAppUrl(url)) return; } catch {}
    event.preventDefault();
    if (isSafeExternal(url)) shell.openExternal(url);
  });
  mainWindow.webContents.on("did-fail-load", (_event, code, _description, _url, isMainFrame) => {
    if (isMainFrame && code !== -3 && !mainWindow.webContents.getURL().startsWith("file:")) {
      loadOffline("connection-unavailable");
    }
  });

  const menu = Menu.buildFromTemplate([
    {
      label: APP_NAME,
      submenu: [
        { label: "Launcher / Home", accelerator: "CmdOrCtrl+Shift+H", click: () => loadLauncher() },
        { label: "Play online Swiper", accelerator: "CmdOrCtrl+Shift+O", click: () => loadOnline() },
        { label: "Offline Practice", accelerator: "CmdOrCtrl+Shift+P", click: () => loadOffline("manual") },
        { type: "separator" },
        { label: "Reload current view", accelerator: "CmdOrCtrl+R", click: () => {
          if (mainWindow && !mainWindow.isDestroyed()) mainWindow.webContents.reload();
        }},
        { type: "separator" },
        { role: "togglefullscreen", accelerator: "F11" },
        { role: "quit", accelerator: "CmdOrCtrl+Q" }
      ]
    },
    {
      label: "Controls",
      submenu: [
        { label: "Upper lane — ↑ / W / D-pad up", enabled: false },
        { label: "Lower lane — ↓ / S / D-pad down", enabled: false },
        { label: "Pause — Space / controller Start", enabled: false },
        { label: "Restart — R", enabled: false },
        { type: "separator" },
        { label: "Zoom in", role: "zoomIn", accelerator: "CmdOrCtrl+=" },
        { label: "Zoom out", role: "zoomOut", accelerator: "CmdOrCtrl+-" },
        { label: "Reset zoom", role: "resetZoom", accelerator: "CmdOrCtrl+0" }
      ]
    },
    {
      label: "Help",
      submenu: [
        { label: "Open Swiper website", click: () => shell.openExternal("https://playswiper.com") },
        { label: "Desktop support and issues", click: () => shell.openExternal("https://github.com/playswiper/Download/issues") },
        { label: "About Swiper Desktop", click: () => {
          if (mainWindow && !mainWindow.isDestroyed()) {
            dialog.showMessageBox(mainWindow, {
              type: "info",
              title: "About Swiper Desktop",
              message: "Swiper Desktop",
              detail: "Version " + app.getVersion() + "\\nOnline arcade game with built-in offline Practice.\\n\\nOfficial site: https://playswiper.com",
              buttons: ["OK"]
            });
          }
        }}
      ]
    }
  ]);
  Menu.setApplicationMenu(menu);
  loadLauncher();
}

ipcMain.on("swiper:open-launcher", () => loadLauncher());
ipcMain.on("swiper:open-online", () => loadOnline());
ipcMain.on("swiper:open-offline", () => loadOffline("manual"));

app.whenReady().then(() => {
  createWindow();
  app.on("activate", () => { if (BrowserWindow.getAllWindows().length === 0) createWindow(); });
});
app.on("window-all-closed", () => { if (process.platform !== "darwin") app.quit(); });
app.on("second-instance", () => { if (mainWindow) { if (mainWindow.isMinimized()) mainWindow.restore(); mainWindow.focus(); } });
