# Exemplo de consumo

Este diretório é um root module operacional de exemplo, sem valores de tenancy,
OCIDs reais ou credenciais versionadas. Configure o provider por variáveis de
ambiente OCI suportadas pelo SDK e informe os valores não secretos como
`TF_VAR_*`. Não adicione arquivos `tfvars` com segredos ao Git.

## State remoto

O backend é OCI Object Storage. O bucket e o namespace precisam existir antes da
inicialização. Use o bucket dedicado `gh-pipeline-tf-state` já previsto pelo
repositório `terraform-state` e uma chave exclusiva por ambiente.

```shell
terraform init -input=false \
  -backend-config="bucket=gh-pipeline-tf-state" \
  -backend-config="namespace=$OCI_OBJECTSTORAGE_NAMESPACE" \
  -backend-config="region=$OCI_REGION" \
  -backend-config="key=oci/compute-instance/dev.tfstate"
```

Não execute a inicialização normal antes de validar acesso ao bucket e configurar
autenticação OCI. Para validar sintaxe sem conectar ao state, use `terraform init
-backend=false -input=false`.

## Entradas do exemplo

Defina `TF_VAR_region`, `TF_VAR_compartment_id`, `TF_VAR_availability_domain`,
`TF_VAR_image_id`, `TF_VAR_subnet_id` e `TF_VAR_shape`. Opcionalmente defina
`TF_VAR_ssh_authorized_keys` com chave pública e `TF_VAR_cloud_init` sem segredos.
Não habilite IP público sem decisão de segurança e regras de rede revisadas.

O exemplo não executa automaticamente `plan`, `apply` ou `destroy`; o plano de
deploy precisa ocorrer em ambiente OCI de desenvolvimento, com state remoto,
autenticação e aprovação configurados.
