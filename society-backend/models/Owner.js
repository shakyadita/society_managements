const { DataTypes } = require('sequelize');
const sequelize = require('../config/db'); // Tumcha sequelize instance path
const bcrypt = require('bcryptjs');

const Owner = sequelize.define('Owner', {
  id: {
    type: DataTypes.INTEGER,
    autoIncrement: true,
    primaryKey: true,
  },
  name: {
    type: DataTypes.STRING,
    allowNull: false,
    validate: {
      notEmpty: true,
    },
  },
  email: {
    type: DataTypes.STRING,
    allowNull: false,
    unique: true,
    validate: {
      isEmail: true,
    },
  },
  password: {
    type: DataTypes.STRING,
    allowNull: false,
  },
  phone: {
    type: DataTypes.STRING,
    allowNull: false,
    validate: {
      is: /^\d{10}$/, // Exactly 10 digits check
    },
  },
  flatNumber: {
    type: DataTypes.STRING,
    allowNull: false,
  },
  isActive: {
    type: DataTypes.BOOLEAN,
    defaultValue: true,
  },
}, {
  tableName: 'owners',
  timestamps: true,
  hooks: {
    // Password hash hook (Mongoose pre('save') sarkhe kaam karte)
    beforeSave: async (owner) => {
      if (owner.changed('password')) {
        const salt = await bcrypt.genSalt(10);
        owner.password = await bcrypt.hash(owner.password, salt);
      }
    },
  },
});

// Instance method to check password
Owner.prototype.matchPassword = async function (enteredPassword) {
  return await bcrypt.compare(enteredPassword, this.password);
};

module.exports = Owner;