const express = require('express');
const router = express.Router();
const { getOwners, createOwner } = require('../controllers/ownerController');
// GET /api/owners -
// POST /api/owners -
router.route('/')
  .get(getOwners)
  .post(createOwner);

module.exports = router;