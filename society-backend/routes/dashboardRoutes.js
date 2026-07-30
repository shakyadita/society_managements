const express = require('express');
const router = express.Router();
const { getDashboardStats } = require('../controllers/dashboardController');
const { protect, adminOnly } = require('../middleware/authMiddleware');

// GET /api/dashboard-stats -> matches ApiService.getDashboardStats() exactly
router.get('/dashboard-stats', protect, adminOnly, getDashboardStats);

module.exports = router;
