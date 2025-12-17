// src/routes/driverRoutes.js
const express = require("express");
const router = express.Router();
const authMiddleware = require("../middlewares/authMiddleware");
const driverController = require("../controllers/driverController");

router.get("/profile", authMiddleware, driverController.getProfile);

module.exports = router;
