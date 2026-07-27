import pkg from 'pg';
import { env } from '$env/dynamic/private';

const { Pool } = pkg;

console.log('DATABASE_URL:', env.DATABASE_URL);

const pool = new Pool({
	connectionString: env.DATABASE_URL,
	ssl: {
		rejectUnauthorized: false
	}
});

export default pool;