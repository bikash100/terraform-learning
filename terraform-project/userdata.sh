#!/bin/bash

# Update packages
yum update -y

# Install Apache
yum install -y httpd

# Start and enable Apache
systemctl start httpd
systemctl enable httpd

# Create index.html
cat <<EOF > /var/www/html/index.html
<!DOCTYPE html>
<html>
<head>
    <title>My Terraform Web Server</title>
</head>
<body>
    <h1>Hello from AWS EC2!</h1>
    <p>Apache web server successfully deployed using Terraform.</p>
</body>
</html>
EOF
