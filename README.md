# Cloudflare Zero Trust Terraform Configuration

This Terraform configuration manages Cloudflare Zero Trust resources including tunnels, access applications, policies, and gateway rules.

## Prerequisites

1. **Cloudflare Account**: You need a Cloudflare account with Zero Trust enabled
2. **Cloudflare API Token**: With the following permissions:
   - Account: Cloudflare Tunnel:Edit
   - Account: Access: Apps and Policies:Edit
   - Account: Zero Trust:Edit
   - Zone: Zone Settings:Read, Zone:Read, DNS:Edit (if managing DNS records)

## Setup

### 1. Configure Variables

Copy the example variables file and customize it:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with your actual values

### 2. Initialize and Apply

```bash
# Initialize Terraform with Azure backend
terraform init

# Plan the deployment
terraform plan

# Apply the configuration
terraform apply
```

## Resources Created

### Core Resources

- **Cloudflare Tunnel**: Secure connection between your infrastructure and Cloudflare
- **Tunnel Configuration**: Rules for routing traffic through the tunnel
- **DNS Records**: CNAME records pointing to the tunnel (optional)

### Zero Trust Access

- **Access Applications**: Protected applications behind Cloudflare Access
- **Access Policies**: Rules defining who can access what resources
- **Device Settings Policy**: WARP client configuration for managed devices

### Gateway Security

- **Teams Rules**: Gateway policies for filtering and controlling traffic
- **Security Policies**: Rules for blocking/allowing specific traffic patterns

## Key Features

### Security

- All sensitive values are marked as sensitive in Terraform
- API tokens and tunnel secrets are not exposed in state or outputs
- Comprehensive access policies with email domain restrictions

### Flexibility

- Variable-driven configuration for easy customization
- Support for multiple access applications and policies
- Configurable gateway rules and device settings

### Best Practices

- Proper resource tagging
- Modular variable structure
- Comprehensive outputs for integration with other systems

## Common Use Cases

### 1. Internal Application Access

Configure access applications for internal dashboards, admin panels, and development environments.

### 2. Remote Work Security

Set up WARP device policies and gateway rules to secure remote worker traffic.

### 3. Zero Trust Network Access

Replace VPN with Zero Trust access using Cloudflare tunnels and access policies.

## Troubleshooting

### Common Issues

1. **API Token Permissions**: Ensure your API token has all required permissions
2. **Account ID**: Verify you're using the correct Cloudflare account ID
3. **Zone ID**: Required only if you want to automatically create DNS records
4. **Tunnel Secret**: Must be base64 encoded (use `openssl rand -base64 32`)

### Useful Commands

```bash
# Validate configuration
terraform validate

# Format code
terraform fmt

# Show planned changes
terraform plan

# Apply specific resources
terraform apply -target=cloudflare_tunnel.main

# Import existing resources
terraform import cloudflare_tunnel.main <account_id>/<tunnel_id>
```

## Security Considerations

1. **Store secrets securely**: Use environment variables or Azure Key Vault for sensitive values
2. **Least privilege**: Configure API tokens with minimal required permissions
3. **Regular rotation**: Rotate API tokens and tunnel secrets regularly
4. **Audit access**: Monitor access logs and policy matches in Cloudflare dashboard

## Next Steps

After deployment:

1. Configure your applications to connect through the tunnel
2. Test access policies with different user accounts
3. Monitor gateway logs for blocked/allowed traffic
4. Set up alerting for security events

## Support

- [Cloudflare Zero Trust Documentation](https://developers.cloudflare.com/cloudflare-one/)
- [Terraform Cloudflare Provider](https://registry.terraform.io/providers/cloudflare/cloudflare/latest/docs)
- [Cloudflare Community](https://community.cloudflare.com/)
