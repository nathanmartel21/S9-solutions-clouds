terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "4.7.0"
    }
  }
}

resource "docker_image" "image" {
  name = var.image_docker
}

resource "docker_container" "conteneur" {
  count = var.nombre_de_conteneur
  image = docker_image.image.image_id
  memory = var.memoire_conteneur
  privileged = var.conteneur_privilegie
  name = "${var.prefixe_nom}-${count.index + 1}"
  hostname = "${var.prefixe_nom}-${count.index + 1}"

  ports {
    internal = 80
    external = var.port_depart + count.index
  }

  upload {
    file = "/usr/share/nginx/html/index.html"
    content = "<h1>Hostname : ${var.prefixe_nom}-${count.index + 1}</h1>"
  }
}