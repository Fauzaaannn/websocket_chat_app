// server.js
const express = require("express");
const cors = require("cors");
const { WebSocketServer } = require("ws");
const {
  addUser,
  authenticate,
  getUserCount,
  getAllUsers,
  sockets,
} = require("./utils/memoryStore");

const app = express();
app.use(cors());
app.use(express.json());

const PORT = 3000;
const WS_PORT = 3001;

// ---- REST API ----

// Register
app.post("/register", (req, res) => {
  const { username, password } = req.body;
  if (!username || !password)
    return res.status(400).json({ message: "Missing fields" });

  const success = addUser(username, password);
  if (!success)
    return res.status(409).json({ message: "Username already exists" });

  res.json({ message: "User registered" });
});

// Login
app.post("/login", (req, res) => {
  const { username, password } = req.body;
  const user = authenticate(username, password);
  if (!user) return res.status(401).json({ message: "Invalid credentials" });

  res.json({ message: "Login success", username });
});

// User count
app.get("/users/count", (req, res) => {
  res.json({ count: getUserCount() });
});

// User list
app.get("/users", (req, res) => {
  res.json(getAllUsers());
});

// Start HTTP server
app.listen(PORT, () => {
  console.log(`REST API running on http://localhost:${PORT}`);
});

// ---- WebSocket Server ----

const wss = new WebSocketServer({ port: WS_PORT });

wss.on("connection", (ws) => {
  let currentUsername = null;

  ws.on("message", (data) => {
    try {
      const msg = JSON.parse(data);

      if (msg.type === "init") {
        // Inisialisasi user setelah login
        currentUsername = msg.username;
        sockets[currentUsername] = ws;
        console.log(`${currentUsername} connected`);
      } else if (msg.type === "chat") {
        const { to, text } = msg;

        const receiver = sockets[to];
        if (receiver && receiver.readyState === 1) {
          receiver.send(
            JSON.stringify({
              from: currentUsername,
              text,
              timestamp: new Date().toISOString(),
            })
          );
        }
      }
    } catch (e) {
      console.error("Invalid message:", e);
    }
  });

  ws.on("close", () => {
    if (currentUsername && sockets[currentUsername]) {
      delete sockets[currentUsername];
      console.log(`${currentUsername} disconnected`);
    }
  });
});

console.log(`WebSocket server running on ws://localhost:${WS_PORT}`);
