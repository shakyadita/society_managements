const asyncHandler = require('express-async-handler');
const Notice = require('../models/Notice');

const getNotices = asyncHandler(async (req, res) => {
  const notices = await Notice.findAll({ order: [['createdAt', 'DESC']] });
  res.status(200).json({ success: true, count: notices.length, data: notices });
});

const addNotice = asyncHandler(async (req, res) => {
  const { title, message } = req.body;

  if (!message) {
    res.status(400);
    throw new Error('Notice message is required');
  }

  const notice = await Notice.create({
    title: title || 'Society Notice',
    message,
    createdBy: req.user?.id || null,
  });

  res.status(201).json({ success: true, message: 'Notice published successfully', data: notice });
});

const deleteNotice = asyncHandler(async (req, res) => {
  const notice = await Notice.findByPk(req.params.id);
  if (!notice) {
    res.status(404);
    throw new Error('Notice not found');
  }
  await notice.destroy();
  res.status(200).json({ success: true, message: 'Notice removed' });
});

module.exports = { getNotices, addNotice, deleteNotice };