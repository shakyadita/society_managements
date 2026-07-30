const { DataTypes } = require('sequelize');
const sequelize = require('../config/db');
const Owner = require('./Owner'); // Owner model import kara relationship sathi

const Bill = sequelize.define('Bill', {
  id: {
    type: DataTypes.INTEGER,
    autoIncrement: true,
    primaryKey: true,
  },
  ownerId: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: Owner,
      key: 'id',
    },
  },
  month: {
    type: DataTypes.STRING,
    allowNull: false,
  },
  year: {
    type: DataTypes.INTEGER,
    allowNull: false,
  },
  billMonthYear: {
    type: DataTypes.STRING,
    allowNull: false,
  },
  amount: {
    type: DataTypes.DECIMAL(10, 2),
    allowNull: false,
    validate: {
      min: 0,
    },
  },
  penalty: {
    type: DataTypes.DECIMAL(10, 2),
    defaultValue: 0,
    validate: {
      min: 0,
    },
  },
  dueDate: {
    type: DataTypes.DATE,
  },
  status: {
    type: DataTypes.ENUM('pending', 'paid', 'overdue'),
    defaultValue: 'pending',
  },
  paidOn: {
    type: DataTypes.DATE,
  },
  generatedBy: {
    type: DataTypes.INTEGER, // Admin ID reference (jar Admin model asel tar tachi pan key yeil)
    allowNull: true,
  },
}, {
  tableName: 'bills',
  timestamps: true,
  indexes: [
    {
      unique: true,
      fields: ['ownerId', 'month', 'year'], // Mongoose chya index(unique) sarkhe kaam kareel
    },
  ],
});

// Relationships define karu ya (Owner sobat relation)
Owner.hasMany(Bill, { foreignKey: 'ownerId', onDelete: 'CASCADE' });
Bill.belongsTo(Owner, { foreignKey: 'ownerId' });

module.exports = Bill;