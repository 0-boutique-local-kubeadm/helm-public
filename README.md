# helm-public

Charts Helm e definições do Argo CD do cluster Kubernetes local do projeto de estudo **Online Boutique** (demo de microsserviços do Google), montado com kubeadm em 3 VMs. O Argo CD lê este repositório e aplica o conteúdo no cluster (GitOps: o git é a fonte da verdade; o cluster converge para ele).

O repositório é público para que o Argo CD o leia por HTTPS, sem credenciais. Não guarda segredos.

## Estrutura

| Pasta | Conteúdo |
|---|---|
| `argocd/platform/` | Uma `Application` do Argo CD por ferramenta de plataforma: de onde vem o chart, em qual namespace instalar e a política de sincronização. Usam o `AppProject` `platform` |
| `argocd/apps/` | Idem, para as aplicações da loja: uma `Application` por serviço, no `AppProject` `apps` (só este repositório, só o namespace `prod`, sem recursos de cluster) |
| `platform/<ferramenta>/` | Configuração de cada ferramenta. Com recursos próprios além do chart oficial (MetalLB), é um chart "embrulho": `Chart.yaml` com o chart oficial como dependência (versão fixada), `values.yaml` e `templates/`. Sem recursos extras (Traefik), é só o `values.yaml`, lido pela Application junto com o chart oficial (várias fontes) |
| `apps/boutique-common/` | Chart de biblioteca (`type: library`): templates de Deployment, Service e Ingress, com contextos de segurança (não root, sistema de arquivos só de leitura, sem capabilities) e sondas gRPC/HTTP/TCP |
| `apps/<serviço>/` | Um chart por serviço (11), com `Chart.yaml` (dependência `file://../boutique-common`), `templates/manifests.yaml` (uma linha que chama a biblioteca) e `values/prod.yaml` (imagem, porta, variáveis de ambiente, sondas, recursos). A tag de imagem (`image.tag`) é o único campo que a CI altera |

## Plataforma

| Ferramenta | Namespace | Função |
|---|---|---|
| MetalLB 0.16.2 | `metallb-system` | Entrega IPs externos (pool `10.10.10.200-220`, modo L2) a Services do tipo LoadBalancer. O pool e o anúncio L2 ficam em `templates/` e entram numa *sync wave* posterior à do controlador |
| Traefik 43.4.0 (v3.8.3) | `traefik` | Controlador de Ingress, com o IP fixo `10.10.10.200` |
| Redis 8.10 | `prod` | Redis do carrinho: instância única, sem persistência (`emptyDir`), exposta como `redis-cart:6379` para o `cartservice`. Manifestos simples em `platform/redis/`, sem chart |
| Ingress do Argo CD | `argocd` | `argocd.local` → `argocd-server`, atendido pelo Traefik. Manifesto simples em `platform/argocd/`, sem chart. O Argo CD em si é instalado na preparação do cluster, sem Ingress |

Os namespaces das ferramentas são criados pelo Argo CD (`CreateNamespace`). Os de ambiente das aplicações (`prod`) são criados na preparação do cluster, fora deste repositório.

## Aplicações

Os serviços usam as imagens `docker.io/mlcbalmant/boutique:prod-svc-<serviço>-<commit>`, publicadas pela pipeline do repositório das aplicações. O frontend atende em `loja.local` (Ingress do Traefik) e o Redis do carrinho é `redis-cart:6379`, da plataforma.
