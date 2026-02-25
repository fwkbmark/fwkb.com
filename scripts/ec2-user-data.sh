#!/bin/bash
# EC2 User Data: runs once at first boot (Amazon Linux 2023 / Amazon Linux 2)
set -e
yum update -y
yum install -y nodejs npm
mkdir -p /var/www/hello-world
# App files will be deployed here via deploy script or you can copy in a second step
