const mysql = require('mysql2/promise');

async function testProxySQLRouting() {
    console.log("Connecting to ProxySQL on port 6033...");

    try {
        // Connect directly to ProxySQL, just like a normal MySQL server
        const connection = await mysql.createConnection({
            host: '127.0.0.1',
            port: 6033,
            user: 'app_user',
            password: '12345678'
        });

        console.log("✅ Successfully connected to ProxySQL!\n");

        // --- TEST 1: Route to ziphealth ---
        console.log("➡️  Switching context to 'ziphealth' database...");
        await connection.query('USE ZipHealth;');
        
        // Ask the database for its internal Docker hostname
        const [ziphealthRows] = await connection.query('SELECT @@hostname as backend_server;');
        console.log(`🟢 The query was executed by container: ${ziphealthRows[0].backend_server}\n`);


        // --- TEST 2: Route to logger-db ---
        // Note: we use backticks because of the hyphen in the database name
        console.log("➡️  Switching context to 'logger-db' database...");
        await connection.query('USE `drupalDB`;');
        
        // Ask the database for its internal Docker hostname
        const [loggerRows] = await connection.query('SELECT @@hostname as backend_server;');
        console.log(`🔵 The query was executed by container: ${loggerRows[0].backend_server}\n`);

        // Close the connection
        await connection.end();
        console.log("Connection closed.");

    } catch (error) {
        console.error("❌ Connection or Query Error:", error.message);
    }
}

testProxySQLRouting();