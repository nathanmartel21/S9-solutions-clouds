variable "image_docker" {
  description = "Image docker qui est utilisée"
  type = string
  default = "nginx:latest"
}

variable "memoire_conteneur" {
  description = "Mémoire du conteneur en Mo"
  type = number
  default = 256
}

variable "conteneur_privilegie" {
  description = "Variable pour conteneur privilégié ou non"
  type = bool
  default = false 
}

variable "prefixe_nom" {
  description = "Préfixe des noms générés (prefixe-1, prefixe-2...)"
  type = string
  default = "image-nginx-lab2"
}

variable "nombre_de_conteneur" {
  description = "Nombre de conteneur créés"
  type = number
  default = 1
}

variable "port_depart" {
  description = "Port du premier conteneur, les suivants sont incrémentés de 1"
  type = number
  default = 3000
}