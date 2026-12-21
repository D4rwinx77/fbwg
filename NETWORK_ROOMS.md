# Online co-op rooms (stage 1)

This branch now has the first online-room milestone:
- Create a room and receive a six-character code.
- Join an existing room with that code.
- Live room player list (up to four players).
- Waiting state when the room has only its creator.
- Player disconnect/leave removes them from the room; empty rooms are deleted.

## Run locally on Windows

Install a current Node.js LTS release, then open PowerShell in the repository folder:

```powershell
npm install
npm start
```

The room server listens on port **3001**. Keep this terminal open.

In a second PowerShell window, serve the game files (the existing Python static server is fine):

```powershell
python -m http.server 8000
```

Open `http://localhost:8000` on the PC. For another device on the same Wi-Fi/LAN, open `http://PC-LAN-IP:8000` and make sure Windows Firewall allows inbound TCP ports **8000** and **3001**.

The browser client connects to `ws://<same-hostname>:3001/ws`. Both the web page and room server must be reachable from the other device.

## Internet hosting note

GitHub Pages and Python's static HTTP server cannot host the WebSocket room backend. For players outside the same LAN, deploy `server.js` to a Node.js host with WebSocket support and HTTPS/WSS, then configure the client endpoint for that hosted server. Do not expose port 3001 directly to the public internet without suitable hosting/security controls.

## Current scope

This is only the room/lobby foundation. It does not start the game, assign characters, synchronize movement, or run the countdown yet. Those are later milestones.
