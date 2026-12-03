# Governança de releases

1. Criar branch `release/X.Y.Z` a partir de `master`.
2. Promover branches de trabalho para a release por PR, com guardrail e CI obrigatórios.
3. Promover a release para `master` por PR, com os mesmos checks e revisão exigida.
4. Após o merge, criar a tag `vX.Y.Z` exclusivamente no commit resultante de `master`.
5. Publicar a release a partir da tag imutável, com notas derivadas do histórico revisado.

## Regras de segurança

- Nenhuma credencial ou token deve ser gravado no repositório ou no Trello.
- O workflow de validação usa `contents: read`; escrita só deve existir em um job de publicação isolado.
- Tags históricas não devem ser recriadas, movidas ou apagadas.
- O job de publicação deve rejeitar tag existente, versão inválida e divergência entre `master` e o merge commit.
- O job publicado no workflow é acionado somente por merge de `release/X.Y.Z` em `master`; uma PR para `release/*` não possui permissão de escrita nem executa publicação.

## Política SemVer e Conventional Commits

- A versão é global para o repositório; branches usam `release/X.Y.Z` e tags usam `vX.Y.Z`.
- O título de cada PR deve seguir Conventional Commits, conforme check no workflow GitFlow.
- A versão da release é decidida considerando o conjunto de mudanças acumuladas desde a última release: `fix`, documentação, manutenção e mudanças compatíveis normalmente recebem PATCH; nova funcionalidade compatível recebe MINOR; mudança incompatível recebe MAJOR e deve ser identificada com `!` ou `BREAKING CHANGE:` nos metadados da mudança.
- O workflow valida que o nome da branch de release contém SemVer estável estrito (sem zeros à esquerda, sufixos ou versão incompleta) e que a versão é maior que a última tag SemVer publicada.
- A validação impede repetição ou retrocesso. A seleção entre PATCH, MINOR e MAJOR é uma decisão de release baseada no conjunto de mudanças e deve ser revisada na PR de promoção; o check não tenta inferi-la a partir de uma única PR, pois uma release pode acumular várias PRs.
