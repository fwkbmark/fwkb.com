# Launch a minimal EC2 instance for the Hello World app.
# Prereqs: AWS CLI installed and configured (aws configure).
# Replace MY_KEY_NAME with your key pair name in the target region.

$KeyName   = "MY_KEY_NAME"   # Your .pem key pair name in AWS
$Region    = "us-east-1"
$AmiId     = ""             # Leave empty to use default Amazon Linux 2023 (see README)
$SgName    = "hello-world-sg"
$TagName   = "ec2-hello-world"

# Default Amazon Linux 2023 AMI in us-east-1 (x86). Update if needed.
if (-not $AmiId) {
    $AmiId = (aws ec2 describe-images --region $Region --owners amazon `
        --filters "Name=name,Values=al2023-ami-*-kernel-*-x86_64" "Name=state,Values=available" `
        --query "sort_by(Images, &CreationDate)[-1].ImageId" --output text)
}

# Create security group (allow SSH + HTTP for testing)
$VpcId = aws ec2 describe-vpcs --region $Region --filters "Name=isDefault,Values=true" --query "Vpcs[0].VpcId" --output text
$SgId = aws ec2 create-security-group --region $Region --group-name $SgName --description "Hello World app" --vpc-id $VpcId --output text 2>$null
if (-not $SgId) {
    $SgId = aws ec2 describe-security-groups --region $Region --filters "Name=group-name,Values=$SgName" --query "SecurityGroups[0].GroupId" --output text
}
aws ec2 authorize-security-group-ingress --region $Region --group-id $SgId --protocol tcp --port 22 --cidr 0.0.0.0/0 2>$null
aws ec2 authorize-security-group-ingress --region $Region --group-id $SgId --protocol tcp --port 3000 --cidr 0.0.0.0/0 2>$null

# Optional: use file user data (install Node on first boot)
$UserDataPath = Join-Path $PSScriptRoot "ec2-user-data.sh"
$UserData = [Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes((Get-Content $UserDataPath -Raw)))

$InstanceId = aws ec2 run-instances --region $Region `
    --image-id $AmiId `
    --instance-type t3.micro `
    --key-name $KeyName `
    --security-group-ids $SgId `
    --user-data $UserData `
    --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=$TagName}]" `
    --query "Instances[0].InstanceId" --output text

Write-Host "Launched instance: $InstanceId"
Write-Host "Wait ~2 min for status running, then get public IP:"
Write-Host "  aws ec2 describe-instances --region $Region --instance-ids $InstanceId --query 'Reservations[0].Instances[0].PublicIpAddress' --output text"
