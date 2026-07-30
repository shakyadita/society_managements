const { DataTypes } = require('sequelize');
const sequelize = require('../config/db');
const Owner = require('./Owner');

const Complaint = sequelize.define('Complaint', {
  id: {
    type: DataTypes.INTEGER,
    autoIncrement: true,
    primaryKey: true,
  },
  title: {
    type: DataTypes.STRING,
    allowNull: false,
    validate: {
      notEmpty: true,
    },
  },
  description: {
    type: DataTypes.TEXT,
    allowNull: false,
  },
  flat_no: {
    type: DataTypes.STRING,
    allowNull: false,
  },
  ownerId: {
    type: DataTypes.INTEGER,
    allowNull: true,
    references: {
      model: Owner,
      key: 'id',
    },
  },
  status: {
    type: DataTypes.ENUM('Pending', 'In Progress', 'Resolved'),
    defaultValue: 'Pending',
  },
}, {
  tableName: 'complaints',
  timestamps: true,
});

// Define relation with Owner
Owner.hasMany(Complaint, { foreignKey: 'ownerId', onDelete: 'CASCADE' });
Complaint.belongsTo(Owner, { foreignKey: 'ownerId' });

module.exports = Complaint;