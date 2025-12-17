// src/server.js
require("dotenv").config();
const http = require("http");
const app = require("./app");
const initWebSocket = require("./ws");

const PORT = process.env.PORT || 3000;

const server = http.createServer(app);
initWebSocket(server);                 

server.listen(PORT, "0.0.0.0", () => {
  console.log(`🚀 Server running at http://localhost:${PORT}`);
});
