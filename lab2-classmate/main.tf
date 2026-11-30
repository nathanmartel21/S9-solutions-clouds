terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.7.0"
    }
  }
}

provider "docker" {
  host = "unix:///var/run/docker.sock"
}

module "nginx_camarade" {
  source = "git::https://github.com/Warsgo/Solutions-Cloud.git//Lab_2?ref=eb78084"

  image_name = "nginx:alpine"
  container_memory = 128
  privileged = false
  container_count = 2
  container_name_prefix = "nginx-classmate"
  start_port = 4000
}