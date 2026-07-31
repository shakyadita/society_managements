const express = require('express');
const router = express.Router();
const { getOwners, createOwner, deleteOwner } = require('../controllers/ownerController');
const { protect, adminOnly } = require('../middleware/authMiddleware');

router.use(protect, adminOnly);

// GET /api/owners -
// POST /api/owners -
router.route('/')
  .get(getOwners)
  .post(createOwner);

// DELETE /api/owners/:id
router.route('/:id').delete(deleteOwner);

module.exports = router;