const { app, BrowserWindow, Menu, shell, net, ipcMain, dialog } = require("electron");
const path = require("node:path");
const ONLINE_URL = "https://playswiper.com/?desktop=1";
const APP_NAME = "Swiper";
let mainWindow, loadingOffline = false;
function isSafeExternal(url){try{return new URL(url).protocol==="https:";}catch{return false;}}
function isTrustedAppUrl(url){try{const host=new URL(url).hostname.toLowerCase();return host==="playswiper.com"||host==="www.playswiper.com"||host.endsWith(".playswiper.com")||host==="upghyzhawctughyojwpo.supabase.co"||["accounts.google.com","appleid.apple.com","github.com","www.facebook.com"].includes(host);}catch{return false;}}
async function loadOffline(reason="connection-unavailable"){if(!mainWindow||mainWindow.isDestroyed()||loadingOffline)return;loadingOffline=true;try{await mainWindow.loadFile(path.join(__dirname,"offline.html"),{query:{reason}});}finally{loadingOffline=false;}}
async function loadOnline(){if(!mainWindow||mainWindow.isDestroyed())return;if(!net.isOnline())return loadOffline("offline");loadingOffline=false;try{await mainWindow.loadURL(ONLINE_URL);}catch{await loadOffline("connection-unavailable");}}
function installBottomBar(){
 if(!mainWindow||mainWindow.isDestroyed())return;
 const script = `(()=>{if(document.getElementById("swiper-desktop-dock"))return;
 const style=document.createElement("style");style.textContent="#swiper-desktop-dock{position:fixed;z-index:2147483647;left:50%;bottom:12px;transform:translateX(-50%);display:flex;align-items:center;gap:8px;padding:7px;border:1px solid rgba(125,151,181,.24);border-radius:16px;background:rgba(3,6,11,.9);backdrop-filter:blur(18px);box-shadow:0 12px 40px #0009;color:#f4f7fb;font:600 13px system-ui}#swiper-desktop-dock button{border:1px solid #29384b;border-radius:11px;background:#121c2a;color:#edf5ff;padding:10px 15px;font:inherit;cursor:pointer}#swiper-desktop-dock button:hover{background:#1b2b40;border-color:#6b9fd4}#swiper-desktop-dock .danger{background:#241a1d;border-color:#503039;color:#ffdce1}";document.head.appendChild(style);
 const dock=document.createElement("div");dock.id="swiper-desktop-dock";dock.innerHTML='<button id="swiper-dock-full">Full screen</button><button class="danger" id="swiper-dock-exit">Exit</button>';document.body.appendChild(dock);
 dock.querySelector("#swiper-dock-full").onclick=()=>window.swiperDesktop?.toggleFullscreen();dock.querySelector("#swiper-dock-exit").onclick=()=>window.swiperDesktop?.exit();})();`;
 mainWindow.webContents.executeJavaScript(script).catch(()=>{});
}
function createWindow(){
 mainWindow=new BrowserWindow({width:1440,height:900,minWidth:900,minHeight:620,center:true,show:false,backgroundColor:"#07090d",title:"Swiper",icon:path.join(__dirname,"build","app.ico"),autoHideMenuBar:true,webPreferences:{preload:path.join(__dirname,"preload.cjs"),contextIsolation:true,nodeIntegration:false,sandbox:true,spellcheck:false}});
 mainWindow.once("ready-to-show",()=>{mainWindow.show();mainWindow.focus();});
 mainWindow.webContents.on("did-finish-load",installBottomBar);
 mainWindow.on("closed",()=>{mainWindow=null;});
 mainWindow.webContents.setWindowOpenHandler(({url})=>{try{if(isTrustedAppUrl(url))mainWindow.loadURL(url);else if(isSafeExternal(url))shell.openExternal(url);}catch{}return{action:"deny"};});
 mainWindow.webContents.on("will-navigate",(event,url)=>{if(url.startsWith("file:"))return;try{if(isTrustedAppUrl(url))return;}catch{}event.preventDefault();if(isSafeExternal(url))shell.openExternal(url);});
 mainWindow.webContents.on("did-fail-load",(_event,code,_description,_url,isMainFrame)=>{if(isMainFrame&&code!==-3&&!mainWindow.webContents.getURL().startsWith("file:"))loadOffline("connection-unavailable");});
 const menu=Menu.buildFromTemplate([{label:APP_NAME,submenu:[{label:"Play online Swiper",accelerator:"CmdOrCtrl+Shift+O",click:()=>loadOnline()},{label:"Offline Practice",accelerator:"CmdOrCtrl+Shift+P",click:()=>loadOffline("manual")},{type:"separator"},{label:"Reload current view",accelerator:"CmdOrCtrl+R",click:()=>{if(mainWindow&&!mainWindow.isDestroyed())mainWindow.webContents.reload();}},{type:"separator"},{role:"togglefullscreen",accelerator:"F11"},{role:"quit",accelerator:"CmdOrCtrl+Q"}]},{label:"Controls",submenu:[{label:"Upper lane — ↑ / W / D-pad up",enabled:false},{label:"Lower lane — ↓ / S / D-pad down",enabled:false},{label:"Pause — Space / controller Start",enabled:false},{label:"Restart — R",enabled:false},{type:"separator"},{label:"Zoom in",role:"zoomIn",accelerator:"CmdOrCtrl+="},{label:"Zoom out",role:"zoomOut",accelerator:"CmdOrCtrl+-"},{label:"Reset zoom",role:"resetZoom",accelerator:"CmdOrCtrl+0"}]},{label:"Help",submenu:[{label:"Open Swiper website",click:()=>shell.openExternal("https://playswiper.com")},{label:"Desktop support and issues",click:()=>shell.openExternal("https://github.com/playswiper/Download/issues")},{label:"About Swiper Desktop",click:()=>{if(mainWindow&&!mainWindow.isDestroyed())dialog.showMessageBox(mainWindow,{type:"info",title:"About Swiper Desktop",message:"Swiper Desktop",detail:"Version "+app.getVersion()+"\\nOnline arcade game with built-in offline Practice.\\n\\nOfficial site: https://playswiper.com",buttons:["OK"]});}}]}]);
 Menu.setApplicationMenu(menu);loadOnline();
}
ipcMain.on("swiper:open-online",()=>loadOnline());ipcMain.on("swiper:open-offline",()=>loadOffline("manual"));
ipcMain.on("swiper:toggle-fullscreen",()=>{if(mainWindow&&!mainWindow.isDestroyed())mainWindow.setFullScreen(!mainWindow.isFullScreen());});
ipcMain.on("swiper:exit",()=>app.quit());
app.whenReady().then(()=>{createWindow();app.on("activate",()=>{if(BrowserWindow.getAllWindows().length===0)createWindow();});});
app.on("window-all-closed",()=>{if(process.platform!=="darwin")app.quit();});
app.on("second-instance",()=>{if(mainWindow){if(mainWindow.isMinimized())mainWindow.restore();mainWindow.focus();}});
