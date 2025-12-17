// src/routes/authRoutes.js
const express = require('express');
const router = express.Router();
const authController = require('../controllers/authController');
const upload = require('../middlewares/upload');

router.post('/login', authController.login);

router.post('/register', upload.any(), authController.register);


module.exports = router;