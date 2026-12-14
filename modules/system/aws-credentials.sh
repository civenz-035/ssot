#!/bin/bash
# ============================================================
# AWS Credentials & Profile Management Module
# ============================================================
# SSOT-based AWS credentials management
# Provides safe credential handling without hardcoding
# ============================================================

# ── AWS Profile Setup ──
export AWS_CONFIG_FILE="${AWS_CONFIG_FILE:-$HOME/.aws/config}"
export AWS_SHARED_CREDENTIALS_FILE="${AWS_SHARED_CREDENTIALS_FILE:-$HOME/.aws/credentials}"
export AWS_DEFAULT_REGION="${AWS_DEFAULT_REGION:-ap-southeast-2}"
export AWS_REGION="${AWS_REGION:-$AWS_DEFAULT_REGION}"

# ── AWS Profile Management Functions ──

aws_profile_cleanup() {
    # Remove static credentials and enforce aws login usage
    echo "🔄 Cleaning up AWS static credentials..."
    
    # Backup existing credentials
    local backup_dir="$HOME/.aws/backup-$(date +%Y%m%d-%H%M%S)"
    mkdir -p "$backup_dir"
    
    if [[ -f "$AWS_SHARED_CREDENTIALS_FILE" ]]; then
        cp "$AWS_SHARED_CREDENTIALS_FILE" "$backup_dir/credentials.backup"
        echo "⚠️  Backed up credentials to: $backup_dir/credentials.backup"
        
        # Create minimal credentials file
        cat > "$AWS_SHARED_CREDENTIALS_FILE" << 'EOF'
# AWS Credentials File
# Use `aws login` instead of hardcoded credentials
# SSOT managed: ~/ssot/modules/system/aws-credentials.sh

[default]
# Remove hardcoded credentials and use `aws login`

[civenz]
# Remove hardcoded credentials and use `aws login`
EOF
        echo "✅ Credentials file reset to SSOT template"
    fi
    
    # Update config file
    cat > "$AWS_CONFIG_FILE" << EOF
[default]
region = ap-southeast-2
output = json

[civenz]
region = ap-southeast-2
output = json
EOF
    echo "✅ Config file updated"
}

aws_profile_check() {
    # Check current AWS profile status
    echo "🔍 Checking AWS profile status..."
    
    if command -v aws >/dev/null 2>&1; then
        echo "✅ AWS CLI installed"
        
        # Check active profile
        local current_profile
        current_profile="$(aws configure list 2>/dev/null | grep 'profile' | awk '{print $2}')"
        if [[ -n "$current_profile" ]]; then
            echo "📋 Current profile: $current_profile"
        else
            echo "⚠️  No active AWS profile configured"
            echo "💡 Run: aws login"
        fi
    else
        echo "❌ AWS CLI not installed"
        echo "💡 Install with: pip install awscli"
    fi
    
    # Check for hardcoded credentials
    if grep -q "AKIA" "$AWS_SHARED_CREDENTIALS_FILE" 2>/dev/null; then
        echo "⚠️  WARNING: Hardcoded AWS access keys found in credentials file"
        echo "💡 Recommended: Remove static keys and use 'aws login'"
    fi
}

aws_profile_setup() {
    # Setup AWS profile using SSOT approach
    echo "🚀 Setting up AWS profile using SSOT..."
    
    # 1. Clean existing static credentials
    aws_profile_cleanup
    
    # 2. Guide user through aws login
    echo ""
    echo "📋 Next steps:"
    echo "1. Run: aws login"
    echo "2. Follow browser authentication"
    echo "3. Select profile: 'civenz' or 'default'"
    echo ""
    echo "🔒 Benefits of aws login:"
    echo "   - Auto token refresh"
    echo "   - No hardcoded credentials"
    echo "   - Better security"
    echo "   - Managed by AWS"
}

aws_resource_check() {
    # Quick check of AWS resources
    echo "🔍 Checking AWS resources..."
    
    if [[ -z "$(which aws)" ]]; then
        echo "❌ AWS CLI not available"
        return 1
    fi
    
    # Check EC2 instances
    echo "📊 EC2 Instances:"
    aws ec2 describe-instances --query "Reservations[*].Instances[*].[InstanceId,State.Name,InstanceType,LaunchTime]" --output table 2>/dev/null || echo "   ⚠️  Unable to check (permissions/not logged in)"
    
    # Check DynamoDB tables
    echo "📊 DynamoDB Tables:"
    aws dynamodb list-tables --query "TableNames" --output table 2>/dev/null || echo "   ⚠️  Unable to check (permissions/not logged in)"
    
    # Check RDS instances
    echo "📊 RDS Databases:"
    aws rds describe-db-instances --query "DBInstances[*].[DBInstanceIdentifier,DBInstanceStatus,Engine,Endpoint.Address]" --output table 2>/dev/null || echo "   ⚠️  Unable to check (permissions/not logged in)"
}

# ── Alias ──
alias aws-clean='aws_profile_cleanup'
alias aws-check='aws_profile_check'
alias aws-setup='aws_profile_setup'
alias aws-resources='aws_resource_check'

# ── Vault Shortcuts ──
vault() {
    bash "${SSOT:-$HOME/projects/ssot}/bootstrap/vault/ssot-vault.sh" "$@"
}

# Auto-check on load if in interactive shell
if [[ $- == *i* ]] && [[ -z "${_AWS_CHECKED:-}" ]]; then
    export _AWS_CHECKED=1
    # aws_profile_check
fi