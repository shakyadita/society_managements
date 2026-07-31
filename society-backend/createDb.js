require('dotenv').config();
const { Client } = require('pg');

async function createDatabase() {
  const host = process.env.DB_HOST || 'localhost';
  const user = process.env.DB_USER || 'postgres';
  const password = process.env.DB_PASSWORD || 'postgres';
  const port = process.env.DB_PORT || 5432;
  const dbName = process.env.DB_NAME || 'society_management';

  console.log(`Connecting to PostgreSQL server at ${host}:${port} as user '${user}'...`);

  // Connect to default 'postgres' database to check/create the target database
  const client = new Client({
    host,
    user,
    password,
    port,
    database: 'postgres',
  });

  try {
    await client.connect();
    console.log('Connected to PostgreSQL server.');

    // Check if database exists
    const res = await client.query(
      `SELECT 1 FROM pg_database WHERE datname = $1;`,
      [dbName]
    );

    if (res.rowCount === 0) {
      console.log(`Database '${dbName}' does not exist. Creating now...`);
      await client.query(`CREATE DATABASE "${dbName}";`);
      console.log(`Database '${dbName}' created successfully!`);
    } else {
      console.log(`Database '${dbName}' already exists.`);
    }
  } catch (err) {
    console.error('Error creating database:', err.message);
    console.log('\n--- Quick Troubleshooting ---');
    console.log('1. Make sure PostgreSQL service is running on your machine.');
    console.log('2. Verify your DB_PASSWORD in society-backend/.env matches your local PostgreSQL password.');
  } finally {
    await client.end();
  }
}

createDatabase();
