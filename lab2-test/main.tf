terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.7"
    }
  }
}

provider "docker" {
  host = "unix:///var/run/docker.sock"
}

module "nginx" {
  source = "../lab2"

  nombre_de_conteneur = 3
  port_depart = 3000
  memoire_conteneur = 128
}

output "urls" {
  value = module.nginx.urls
}

output "container_name" {
  value = module.nginx.container_name
}

output "container_ports" {
  value = module.nginx.container_ports
}
