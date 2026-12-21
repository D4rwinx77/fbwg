"use strict";

const { app, BrowserWindow } = require("electron");
const server = require("./server");

let mainWindow;

function createWindow() {
  server.listen(0, "127.0.0.1", () => {
    const address = server.address();

    mainWindow = new BrowserWindow({
      width: 1280,
      height: 800,
      minWidth: 900,
      minHeight: 600,
      autoHideMenuBar: true,
      backgroundColor: "#111111",
      webPreferences: {
        contextIsolation: true,
        nodeIntegration: false
      }
    });

    mainWindow.loadURL("http://127.0.0.1:" + address.port);
    mainWindow.on("closed", () => {
      mainWindow = null;
    });
  });
}

app.whenReady().then(createWindow);

app.on("window-all-closed", () => {
  if (server.listening) server.close();
  if (process.platform !== "darwin") app.quit();
});

app.on("before-quit", () => {
  if (server.listening) server.close();
});
