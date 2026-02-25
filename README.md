# EC2 Hello World App

A minimal "Hello World" Node.js app and scripts to run it on Amazon EC2.

## What we can do with EC2 from here

| Capacity | Description |
|----------|-------------|
| **App code** | Write and edit the app (this repo: Node server + static HTML). |
| **Launch scripts** | Provide AWS CLI / PowerShell scripts to launch instances, security groups, user data. |
| **User data** | Scripts that run on first boot (e.g. install Node, create dirs). |
| **Deploy scripts** | Scripts you run locally to copy files (e.g. `scp`) and run commands over SSH. |
| **Infra as code** | Draft Terraform or CloudFormation for EC2 + networking if you want. |

**We do not have:** Direct access to your AWS account. You run `aws`, `ssh`, and `scp` (or use the AWS Console) yourself.

---

## Quick start

### 1. Prerequisites

- **AWS CLI** installed and configured (`aws configure`), with a key pair in your target region.
- **OpenSSH** (e.g. `scp`, `ssh`) — usually available on Windows 10/11 or via Git Bash.

### 2. Launch an EC2 instance

Edit `scripts/launch-ec2.ps1`: set `$KeyName` to your EC2 key pair name (e.g. the name for `fwkbec2.pem` in AWS). Then run:

```powershell
cd c:\Users\Mark\ec2-hello-world\scripts
.\launch-ec2.ps1
```

Note the instance ID. After the instance is running (about 2 minutes), get its public IP:

```powershell
aws ec2 describe-instances --region us-east-1 --instance-ids INSTANCE_ID --query "Reservations[0].Instances[0].PublicIpAddress" --output text
```

### 3. Deploy the app

User data installs Node and creates `/var/www/hello-world`. Deploy the app files and start the server:

```powershell
.\deploy.ps1 -Host "PUBLIC_IP" -KeyPath "C:\Users\Mark\fwkbec2.pem"
```

Use your instance’s public IP (or public DNS) and the path to your `.pem` key.

### 4. Open in browser

Visit **http://PUBLIC_IP:3000** (and ensure the security group allows port 3000; the launch script does this).

---

## Project layout

- `server.js` — Node HTTP server, serves “Hello World” and current time.
- `public/index.html` — Static page (server can be extended to serve this).
- `scripts/launch-ec2.ps1` — Launches a t3.micro with a security group and user data.
- `scripts/ec2-user-data.sh` — First-boot script (Node, directory).
- `scripts/deploy.ps1` — Copies app to EC2 and runs `node server.js`.

---

## Security note

Avoid storing AWS credentials in scripts or batch files. Prefer `aws configure` or environment variables so keys are not committed or logged.
