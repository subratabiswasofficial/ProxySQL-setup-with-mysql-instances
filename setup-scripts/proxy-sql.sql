-- bash: mysql -u admin -padmin -h 127.0.0.1 -P 6032 --prompt='ProxySQL Admin> '

-- Delete any old configuration if you are reusing the previous container
DELETE FROM mysql_servers;


-- Step A: Assign Servers to Different Hostgroups

-- Add ziphealth server to Hostgroup 10
INSERT INTO mysql_servers(hostgroup_id, hostname, port) 
VALUES (10, 'mysql-ziphealth', 3306);

-- Add logger server to Hostgroup 20
INSERT INTO mysql_servers(hostgroup_id, hostname, port) 
VALUES (20, 'mysql-logger', 3306);

LOAD MYSQL SERVERS TO RUNTIME;
SAVE MYSQL SERVERS TO DISK;

-- Step B: Add the Application User

INSERT INTO mysql_users(username, password, default_hostgroup) 
VALUES ('app_user', 'app_password', 10);

LOAD MYSQL USERS TO RUNTIME;
SAVE MYSQL USERS TO DISK;

-- Step C: Create the Query Rules (The "Split")

-- Rule 1: Route queries for 'ziphealth' to Hostgroup 10
INSERT INTO mysql_query_rules (rule_id, active, schemaname, destination_hostgroup, apply) 
VALUES (1, 1, 'ziphealth', 10, 1);

-- Rule 2: Route queries for 'logger-db' to Hostgroup 20
INSERT INTO mysql_query_rules (rule_id, active, schemaname, destination_hostgroup, apply) 
VALUES (2, 1, 'logger-db', 20, 1);

LOAD MYSQL QUERY RULES TO RUNTIME;
SAVE MYSQL QUERY RULES TO DISK;

-- bash: mysql -u app_user -papp_password -h 127.0.0.1 -P 6033