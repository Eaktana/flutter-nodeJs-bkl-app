// src/ws.js
const { Server } = require("socket.io");

function initWebSocket(httpServer) {
  const io = new Server(httpServer, {
    cors: { origin: "*" }, 
  });

  io.on("connection", (socket) => {
    console.log("🔌 socket connected:", socket.id);

    socket.on("disconnect", () => {
      console.log("❌ socket disconnected:", socket.id);
    });
  });

  return io;
}

module.exports = initWebSocket;
