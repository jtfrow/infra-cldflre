variable "tunnel_token" {
  description = "Cloudflare Tunnel token"
  type        = string
  sensitive   = true
}

variable "container_name" {
  description = "Name of the Docker container"
  type        = string
  default     = "cloudflared-tunnel"
}

variable "image_name" {
  description = "Docker image name for cloudflared"
  type        = string
  default     = "cloudflare/cloudflared:latest"
}
