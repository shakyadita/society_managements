const { DataTypes } = require('sequelize');
const sequelize = require('../config/db');
const Admin = require('./Admin');

const Notice = sequelize.define('Notice', {
  id: {
    type: DataTypes.INTEGER,
    autoIncrement: true,
    primaryKey: true,
  },
  title: {
    type: DataTypes.STRING,
    defaultValue: 'Society Notice',
  },
  message: {
    type: DataTypes.TEXT,
    allowNull: false,
  },
  createdBy: {
    type: DataTypes.INTEGER,
    allowNull: true,
    references: {
      model: Admin,
      key: 'id',
    },
  },
}, {
  tableName: 'notices',
  timestamps: true,
});

// Define relation with Admin
Admin.hasMany(Notice, { foreignKey: 'createdBy', onDelete: 'SET NULL' });
Notice.belongsTo(Admin, { foreignKey: 'createdBy' });

module.exports = Notice;