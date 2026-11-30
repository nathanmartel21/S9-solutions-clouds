variable "image_docker" {
  description = "Image docker qui est utilisée"
  type = string
  default = "nginx:latest"
  validation {
    condition = can(regex("^nginx", var.image_docker))
    error_message = "L'image doit être une image nginx"
  }
}

variable "memoire_conteneur" {
  description = "Mémoire du conteneur en Mo"
  type = number
  default = 256
  validation {
    condition = var.memoire_conteneur > 0 && var.memoire_conteneur < 2048
    error_message = "La mémoire doit être supérieur à 0 et inférieur à 2048"
  }
}

variable "conteneur_privilegie" {
  description = "Variable pour conteneur privilégié ou non"
  type = bool
  default = false
#  validation {
#    condition = var.container_privileged == true || var.container_privileged == false
#    error_message = "La valeur doit être true ou false"
#  }
}

variable "prefixe_nom" {
  description = "Préfixe des noms générés (prefixe-1, prefixe-2...)"
  type = string
  default = "image-nginx-lab2"
}

variable "nombre_de_conteneur" {
  description = "Nombre de conteneurs créés"
  type = number
  default = 1

  validation {
    condition = var.nombre_de_conteneur >= 1 && var.nombre_de_conteneur <= 20
    error_message = "Le nombre de conteneurs doit être un entier entre 1 et 20"
  }
}

variable "port_depart" {
  description = "Port du premier conteneur, les suivants sont incrémentés de 1"
  type = number
  default = 3000
  
  validation {
    condition = var.port_depart >= 1024
    error_message = "Le port de départ doit être un entier supérieur ou égal à 1024"
  }
  validation {
    condition = var.port_depart + var.nombre_de_conteneur - 1 <= 65535
    error_message = "Le port du dernier conteneur dépasse 65535."
  }
}
