import pkg from 'pg';

const { Pool } = pkg;

const pool = new Pool({
    user: 'postgres',
    host: 'localhost',
    database: 'chessdb',
    password: '231223',
    port: 5432
});

export default pool;