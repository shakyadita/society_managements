const express = require('express');
const router = express.Router();
const { getBills, generateBills, markBillPaid } = require('../controllers/billController');
const { protect, adminOnly } = require('../middleware/authMiddleware');

router.use(protect, adminOnly);

router.get('/', getBills);
router.post('/generate', generateBills);
router.put('/:id/mark-paid', markBillPaid);

module.exports = router;
