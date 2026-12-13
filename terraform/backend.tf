# Backend configuration is in versions.tf
# This file documents the required backend resources
# 
# The following resources must exist before running terraform init:
# 
# 1. S3 bucket for state storage:
#    aws s3api create-bucket \
#      --bucket linux-ii-terraform-state \
#      --region eu-west-1 \
#      --create-bucket-configuration LocationConstraint=eu-west-1
#    aws s3api put-bucket-versioning \
#      --bucket linux-ii-terraform-state \
#      --versioning-configuration Status=Enabled
#    aws s3api put-bucket-encryption \
#      --bucket linux-ii-terraform-state \
#      --server-side-encryption-configuration '{
#        "Rules": [{"ApplyServerSideEncryptionByDefault": {"SSEAlgorithm": "AES256"}}]
#      }'
#    aws s3api put-public-access-block \
#      --bucket linux-ii-terraform-state \
#      --public-access-block-configuration \
#      "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true"
#
# 2. DynamoDB table for state locking:
#    aws dynamodb create-table \
#      --table-name terraform-state-lock \
#      --attribute-definitions AttributeName=LockID,AttributeType=S \
#      --key-schema AttributeName=LockID,KeyType=HASH \
#      --billing-mode PAY_PER_REQUEST \
#      --region eu-west-1
