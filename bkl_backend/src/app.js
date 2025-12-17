// src/app.js
const express = require("express");
const cors = require("cors");

// === Import Routes ===
const authRoutes = require("./routes/authRoutes");
const thaiAddressRoutes = require("./routes/thaiAddressRoutes")
const driverRoutes = require("./routes/driverRoutes");
const chatRoutes = require("./routes/chatRoutes");
const orderRoutes = require("./routes/orderRoutes");

const app = express();

// === Middleware Setup ===
BigInt.prototype.toJSON = function () {
  return this.toString();
}; // Fix BigInt

app.use(cors());
app.use(express.json());
app.use("/uploads", express.static("uploads")); // ให้เข้าถึงรูปภาพได้

// === Use Routes ===
app.use("/auth", authRoutes);
app.use("/thai", thaiAddressRoutes);
app.use("/driver", driverRoutes);
app.use("/chat", chatRoutes);
app.use("/orders", orderRoutes)

// === Test Route ===
app.get("/", (req, res) => res.json({ message: "BKL Backend API Running" }));

module.exports = app;
