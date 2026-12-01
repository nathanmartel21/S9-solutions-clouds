# Lab 4 : Remote State et Workspaces

Les commandes se lancent depuis `lab4-test`.

## Clés AWS pour le backend S3

```bash
read -rp  "Access key: " AWS_ACCESS_KEY_ID
read -rsp "Secret key: " AWS_SECRET_ACCESS_KEY; echo
export AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY
```

## Déployer avec un state local (sans `backend.tf`)

```bash
terraform init
terraform plan -var-file=fr.tfvars
terraform apply -var-file=fr.tfvars
```

## Migrer le state vers S3 (après avoir créé `backend.tf`)

```bash
terraform init -migrate-state
terraform state list
terraform plan -var-file=fr.tfvars
```

## Workspace france

Sauvegarder le state de `default` :

```bash
terraform workspace select default
terraform state pull > default.tfstate
```

Si le workspace n'existe pas :

```bash
terraform workspace new -state=default.tfstate france
```

S'il existe déjà et qu'il est vide :

```bash
terraform workspace select france
terraform state list
terraform state push default.tfstate
```

Vérifier et appliquer :

```bash
terraform workspace show
terraform state list
terraform plan -var-file=fr.tfvars
terraform apply -var-file=fr.tfvars
```

Retirer les ressources du state de `default` (ne supprime rien sur AWS) :

```bash
terraform workspace select default
terraform workspace show
terraform state rm module.asg
terraform state list
```

## Workspace germany

```bash
terraform workspace new germany # ou : terraform workspace select germany
terraform workspace show
terraform plan -var-file=de.tfvars
terraform apply -var-file=de.tfvars
```

## Vérifier

```bash
terraform workspace list
terraform workspace select france && terraform output
terraform workspace select germany && terraform output
```

## Supprimer

```bash
terraform workspace select germany && terraform destroy -var-file=de.tfvars
terraform workspace select france && terraform destroy -var-file=fr.tfvars
```
