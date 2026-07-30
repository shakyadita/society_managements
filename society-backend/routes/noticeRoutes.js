const express = require('express');
const router = express.Router();
const { getNotices, addNotice, deleteNotice } = require('../controllers/noticeController');
const { protect, adminOnly } = require('../middleware/authMiddleware');

// Anyone logged in (admin or owner) can read notices
router.get('/', protect, getNotices);

// Only admin can publish/delete notices
router.post('/', protect, adminOnly, addNotice);
router.delete('/:id', protect, adminOnly, deleteNotice);

module.exports = router;
