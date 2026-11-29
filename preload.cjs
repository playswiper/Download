const { contextBridge, ipcRenderer } = require("electron");

contextBridge.exposeInMainWorld("swiperDesktop", Object.freeze({
  platform: process.platform,
  version: process.versions.electron,
  openOnline: () => ipcRenderer.send("swiper:open-online"),
  openOffline: () => ipcRenderer.send("swiper:open-offline")
}));
