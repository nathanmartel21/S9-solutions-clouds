output "urls" {
  description = "URL de chaque conteneur"
  value = { for c in docker_container.conteneur : c.name => "http://localhost:${c.ports[0].external}" }
}