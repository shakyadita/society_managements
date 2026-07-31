const jwt = require('jsonwebtoken');
const asyncHandler = require('express-async-handler');
const Admin = require('../models/Admin');
const Owner = require('../models/Owner');

// Verifies the JWT sent as "Authorization: Bearer <token>" and attaches
// req.user = { id, role } plus the full profile document to req.profile
const protect = asyncHandler(async (req, res, next) => {
  let token;

  if (req.headers.authorization && req.headers.authorization.startsWith('Bearer')) {
    token = req.headers.authorization.split(' ')[1];
  }

  if (!token) {
    res.status(401);
    throw new Error('Not authorized, no token provided');
  }

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    req.user = { id: decoded.id, role: decoded.role };

    if (decoded.role === 'admin') {
      req.profile = await Admin.findByPk(decoded.id, { attributes: { exclude: ['password'] } });
    } else if (decoded.role === 'owner') {
      req.profile = await Owner.findByPk(decoded.id, { attributes: { exclude: ['password'] } });
    }

    if (!req.profile) {
      res.status(401);
      throw new Error('Not authorized, account no longer exists');
    }

    next();
  } catch (error) {
    res.status(401);
    throw new Error('Not authorized, token invalid or expired');
  }
});

// Restricts a route to admins only (use after `protect`)
const adminOnly = (req, res, next) => {
  if (req.user && req.user.role === 'admin') {
    return next();
  }
  res.status(403);
  throw new Error('Admin access required');
};

// Restricts a route to owners only (use after `protect`)
const ownerOnly = (req, res, next) => {
  if (req.user && req.user.role === 'owner') {
    return next();
  }
  res.status(403);
  throw new Error('Owner access required');
};

module.exports = { protect, adminOnly, ownerOnly };
