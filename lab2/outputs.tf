output "urls" {
  description = "URL de chaque conteneur"
  value = { for c in docker_container.conteneur : c.name => "http://localhost:${c.ports[0].external}" }
}

output "container_name" {
  description = "Nom de chaque conteneur"
  value = docker_container.conteneur[*].name
}

output "container_ports" {
  description = "Ports de chaque conteneur"
  value = docker_container.conteneur[*].ports
}