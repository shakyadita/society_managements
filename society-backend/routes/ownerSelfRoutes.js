const express = require('express');
const router = express.Router();
const { getMe } = require('../controllers/authController');
const { getMyBills } = require('../controllers/billController');
const { getMyPayments } = require('../controllers/paymentController');
const { getNotices } = require('../controllers/noticeController');
const { getComplaints, addComplaint } = require('../controllers/complaintController');
const { protect, ownerOnly } = require('../middleware/authMiddleware');

// Everything here is scoped to the logged-in owner (Owner Dashboard drawer items)
router.use(protect, ownerOnly);

router.get('/profile', getMe); // "My Profile"
router.get('/bills', getMyBills); // "My Bills" / "Download Bill"
router.get('/payments', getMyPayments); // "Payment History"
router.get('/notices', getNotices); // "Society Notices"
router.route('/complaints').get(getComplaints).post(addComplaint); // "Complaints"

module.exports = router;
