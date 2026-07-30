const express = require('express');
const router = express.Router();
const { login, getMe } = require('../controllers/authController');
const { protect } = require('../middleware/authMiddleware');

// POST /api/login  -> matches ApiService.login() in the Flutter app exactly
router.post('/login', login);

// GET /api/me -> current logged-in admin or owner profile
router.get('/me', protect, getMe);

module.exports = router;
