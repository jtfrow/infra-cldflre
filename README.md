# Cloudflare Tunnel with Terraform

This repository contains Terraform configuration to deploy a Cloudflare Tunnel using Docker. The tunnel will automatically start on system boot via a systemd service.

## Prerequisites

- Docker installed and running
- Terraform installed (version compatible with provider version 3.6.2)
- A Cloudflare account with a configured tunnel
- Cloudflare Tunnel token

## Project Structure

```
.
├── main.tf                          # Main Terraform configuration
├── variables.tf                     # Variable definitions
├── terraform.tfvars.example         # Example variables file (copy to terraform.tfvars)
├── start-tunnel.sh.example          # Example startup script (copy to start-tunnel.sh)
├── cloudflared-tunnel.service.example # Example systemd service (copy to cloudflared-tunnel.service)
└── README.md                        # This file
```

## Setup Instructions

### 1. Clone the Repository

```bash
git clone <your-repo-url>
cd <repo-directory>
```

### 2. Configure Variables

Copy the example variables file and add your Cloudflare tunnel token:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` and replace the placeholder with your actual tunnel token:

```hcl
tunnel_token   = "your-actual-cloudflare-tunnel-token"
container_name = "cloudflared-tunnel"
```

### 3. Initialize and Deploy

Initialize Terraform and apply the configuration:

```bash
terraform init
terraform apply
```

Review the plan and type `yes` to confirm.

### 4. Verify the Tunnel

Check that the Docker container is running:

```bash
docker ps | grep cloudflared
```

Check the container logs:

```bash
docker logs cloudflared-tunnel
```

You should see messages indicating successful tunnel connections to Cloudflare's edge servers.

## Setting Up Automatic Startup (Optional)

To have the tunnel automatically start on system boot, set up a systemd service:

### 1. Prepare the Startup Script

Copy and customize the startup script:

```bash
cp start-tunnel.sh.example start-tunnel.sh
```

Edit `start-tunnel.sh` and update the `TERRAFORM_DIR` variable to point to your terraform directory:

```bash
TERRAFORM_DIR="/home/yourusername/path/to/terraform/directory"
```

Make the script executable:

```bash
chmod +x start-tunnel.sh
```

### 2. Prepare the Systemd Service

Copy and customize the service file:

```bash
cp cloudflared-tunnel.service.example cloudflared-tunnel.service
```

Edit `cloudflared-tunnel.service` and update the following fields:
- `WorkingDirectory`: Path to your terraform directory
- `ExecStart`: Path to your start-tunnel.sh script
- `User`: Your system username

### 3. Install the Service

Copy the service file to systemd:

```bash
sudo cp cloudflared-tunnel.service /etc/systemd/system/
```

Reload systemd and enable the service:

```bash
sudo systemctl daemon-reload
sudo systemctl enable cloudflared-tunnel.service
sudo systemctl start cloudflared-tunnel.service
```

### 4. Verify the Service

Check the service status:

```bash
sudo systemctl status cloudflared-tunnel.service
```

View service logs:

```bash
sudo journalctl -u cloudflared-tunnel -f
```

## Managing the Service

Once the service is set up, you can manage it with these commands:

```bash
# Start the tunnel
sudo systemctl start cloudflared-tunnel

# Stop the tunnel
sudo systemctl stop cloudflared-tunnel

# Restart the tunnel
sudo systemctl restart cloudflared-tunnel

# Check status
sudo systemctl status cloudflared-tunnel

# View logs
sudo journalctl -u cloudflared-tunnel -f

# Disable autostart
sudo systemctl disable cloudflared-tunnel
```

## Configuration Details

### Variables

- `tunnel_token` (required, sensitive): Your Cloudflare Tunnel token
- `container_name` (optional): Name for the Docker container (default: "cloudflared-tunnel")
- `image_name` (optional): Docker image to use (default: "cloudflare/cloudflared:latest")

### Network Mode

The container runs in `host` network mode, allowing it to access services on your local network. This is necessary if your tunnel routes traffic to local services (e.g., `192.168.x.x` addresses).

### Restart Policy

The container is configured with `restart = "unless-stopped"`, meaning it will automatically restart if it crashes, but won't restart if you manually stop it.

## Getting Your Cloudflare Tunnel Token

1. Log in to the [Cloudflare Dashboard](https://dash.cloudflare.com/)
2. Go to **Zero Trust** > **Networks** > **Tunnels**
3. Create a new tunnel or select an existing one
4. Copy the tunnel token from the installation command

The token is the long base64-encoded string in the command:
```bash
cloudflared tunnel run --token <YOUR_TOKEN_HERE>
```

## Troubleshooting

### Tunnel shows as "Down" in Cloudflare Dashboard

1. Check container logs: `docker logs cloudflared-tunnel`
2. Verify the tunnel token is correct in `terraform.tfvars`
3. Ensure the container can reach your backend services (check network mode)
4. Verify Docker is running: `sudo systemctl status docker`

### Container won't start

1. Check Docker is running: `sudo systemctl status docker`
2. Verify the image pulled successfully: `docker images | grep cloudflared`
3. Check for port conflicts or resource issues
4. Review Terraform output for errors: `terraform apply`

### Service won't start on boot

1. Check service status: `sudo systemctl status cloudflared-tunnel`
2. View service logs: `sudo journalctl -u cloudflared-tunnel -xe`
3. Verify paths in the service file are correct
4. Ensure the user in the service file has permissions
5. Check that Docker service starts before this service

### Can't access local services through tunnel

1. Verify network mode is set to `host` in main.tf
2. Test connectivity from container to local services
3. Check Cloudflare tunnel configuration for correct routes
4. Verify firewall rules allow local connections

## Security Notes

- **Never commit** `terraform.tfvars` to version control (it contains your tunnel token)
- The `.gitignore` file is configured to exclude sensitive files
- Keep your tunnel token secure and rotate it if compromised
- Review Cloudflare tunnel access policies regularly

## Cleaning Up

To remove the tunnel and all resources:

```bash
terraform destroy
```

To also remove the systemd service:

```bash
sudo systemctl stop cloudflared-tunnel
sudo systemctl disable cloudflared-tunnel
sudo rm /etc/systemd/system/cloudflared-tunnel.service
sudo systemctl daemon-reload
```

## License

[Add your license here]

## Contributing

[Add contribution guidelines here]
