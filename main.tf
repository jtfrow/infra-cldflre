terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "3.6.2"
    }
  }
}

provider "docker" {
  # Configure the Docker provider if needed (e.g., for remote Docker hosts)
  host = "unix:///var/run/docker.sock"
}

resource "docker_image" "cloudflared" {
  name         = var.image_name
  keep_locally = false
}

resource "docker_container" "cloudflared" {
  image        = docker_image.cloudflared.image_id
  name         = var.container_name
  command      = ["tunnel", "--no-autoupdate", "run", "--token", var.tunnel_token]
  restart      = "unless-stopped"
  network_mode = "host"

  # Optional: Add volumes, ports, or other configurations as needed
  # volumes {
  #   host_path      = "/path/on/host"
  #   container_path = "/path/in/container"
  # }
}
