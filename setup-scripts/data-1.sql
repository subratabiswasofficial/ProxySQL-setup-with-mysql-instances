-- Create the user and allow them to connect from any IP (%) on the Docker network
CREATE USER 'app_user'@'%' IDENTIFIED BY 'app_password';

-- Give them access to the ziphealth database
GRANT ALL PRIVILEGES ON ziphealth.* TO 'app_user'@'%';

-- Apply the changes
FLUSH PRIVILEGES;