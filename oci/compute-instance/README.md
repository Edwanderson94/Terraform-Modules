# OCI Compute Instance

Módulo reutilizável para criar uma ou mais instâncias OCI a partir de uma imagem,
em subnets existentes. O módulo não cria VCN, subnet, NSG, provider, backend ou
credenciais.

## Compatibilidade

- Terraform `>= 1.3, < 2.0`.
- Provider `oracle/oci` `~> 8.0`.
- O consumidor configura autenticação e região no provider OCI.

## Entradas

| Entrada | Obrigatória | Descrição |
| --- | --- | --- |
| `compartment_id` | Sim | OCID do compartment das instâncias. |
| `instances` | Sim | Mapa não vazio com nome, AD, shape, imagem e subnet por instância. |
| `cloud_init_by_instance` | Não | Mapa sensível de conteúdo cloud-init em texto claro, por chave de instância. |
| `preserve_boot_volume` | Não | Preserva volumes ao destruir/substituir; padrão `true`. |
| `freeform_tags` | Não | Tags livres comuns às instâncias. |
| `defined_tags` | Não | Tags definidas comuns às instâncias. |

Cada objeto em `instances` aceita `hostname_label`, `assign_public_ip`,
`private_ip`, `nsg_ids`, tamanho/performance do boot volume, `shape_config` e
`ssh_authorized_keys`. O IP público tem default explicitamente `false`; nenhum
NSG ou regra de ingresso é criado pelo módulo. Use subnet privada e bastion ou
outro acesso controlado sempre que possível. Se habilitar IP público, valide
também a política de roteamento e as regras de segurança existentes.

`cloud_init_by_instance` é separado de `instances` para que valores sensíveis
não sejam usados como chave de `for_each`. O Terraform marca o mapa como sensível
e a OCI recebe o conteúdo codificado em Base64. Não grave segredos duradouros em
cloud-init: metadata pode ser recuperada por identidades com acesso à instância.

O boot volume é preservado por padrão para reduzir perda acidental de dados. Um
volume preservado fica fora do ciclo de vida da instância e pode continuar
gerando custo; inventarie-o e remova-o manualmente após revisão quando não for
mais necessário. Mudanças em imagem, AD ou shape podem substituir a instância.
Revise sempre o plano antes de aplicar.

## Exemplo

Veja [`examples/compute-instance`](./examples/compute-instance). O exemplo usa
provider configurado pelo consumidor e valores OCID fornecidos por variáveis de
ambiente. Para state remoto, ele declara o backend OCI; passe bucket e namespace
na inicialização conforme o README do exemplo.

## Saídas

`instances` retorna, por chave de entrada, OCID, nome, AD, IP privado, IP público,
subnet e estado. O campo `public_ip` será nulo quando a OCI não atribuir endereço
público.

## State, CI e autenticação

O state é responsabilidade da configuração consumidora, não deste módulo. Use
backend remoto com locking, versionamento/recuperação e acesso IAM de menor
privilégio. Não use state local compartilhado ou versionado.

O workflow de PR do repositório valida formatação e contrato Terraform sem fazer
`apply`. O acesso OCI para `plan` e `apply` deve ser configurado separadamente
com identidade federada e ambiente GitHub protegido; nenhum segredo ou
configuração de tenancy é embutido neste módulo. `apply`, substituições e
`destroy` exigem revisão do plano e aprovação explícita.

## Importação e recuperação

Antes de adotar instância existente, verifique o state do consumidor e importe o
OCID para `module.<nome>.oci_core_instance.this["<chave>"]`. Faça backup do state
remoto e compare o plano antes de aplicar. Em caso de drift, investigue a mudança
na OCI; não corrija state manualmente nem use `-target` como procedimento normal.

O rollback consiste em reverter a alteração de configuração e avaliar o novo
plano. Isso não restaura automaticamente disco, rede ou conteúdo apagado. Para
um boot volume preservado, confirme a existência e o conteúdo antes de religar,
importar ou excluir o volume.

## Validação local

```shell
terraform -chdir=examples/compute-instance init -backend=false -input=false
terraform -chdir=examples/compute-instance validate -no-color
terraform -chdir=. test -no-color
```
