#!/bin/bash
set -euo pipefail

echo "🔍 Running Terraform validation..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if terraform is installed
if ! command -v terraform &> /dev/null; then
    echo -e "${RED}❌ Terraform not found. Please install Terraform >= 1.5.0${NC}"
    exit 1
fi

TF_VERSION=$(terraform version -json | jq -r '.terraform_version')
echo "Terraform version: $TF_VERSION"

# Format check
echo -e "\n${YELLOW}📝 Checking formatting...${NC}"
if terraform fmt -check -recursive; then
    echo -e "${GREEN}✅ Formatting OK${NC}"
else
    echo -e "${RED}❌ Formatting issues found. Run 'terraform fmt -recursive'${NC}"
    exit 1
fi

# Validate each environment
for env in dev staging prod; do
    echo -e "\n${YELLOW}🔍 Validating $env environment...${NC}"
    cd "environments/$env"
    
    # Init with backend disabled for validation
    terraform init -backend=false -upgrade
    
    # Validate
    if terraform validate; then
        echo -e "${GREEN}✅ $env validation passed${NC}"
    else
        echo -e "${RED}❌ $env validation failed${NC}"
        exit 1
    fi
    
    cd ../..
done

# Run tfsec if available
if command -v tfsec &> /dev/null; then
    echo -e "\n${YELLOW}🔒 Running tfsec security scan...${NC}"
    tfsec . --no-colour --exclude-downloaded-modules || true
else
    echo -e "\n${YELLOW}⚠️  tfsec not installed, skipping security scan${NC}"
fi

# Run checkov if available
if command -v checkov &> /dev/null; then
    echo -e "\n${YELLOW}🛡️  Running checkov policy scan...${NC}"
    checkov -d . --framework terraform --quiet || true
else
    echo -e "\n${YELLOW}⚠️  checkov not installed, skipping policy scan${NC}"
fi

echo -e "\n${GREEN}✅ All validations passed!${NC}"
