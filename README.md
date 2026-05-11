# Desafio Ingresso — Filmes em breve

App iOS em **SwiftUI** que consome a API pública da Ingresso.com e mostra filmes que **vão entrar em cartaz em breve,** tendo grid com pôster, título, data de estreia quando existir, estados de load e erro, ordenação pela data de estreia, e extras alinhados ao enunciado (busca, puxar para atualizar, tela de detalhe, favoritos, compartilhar, filtros e pré-venda).

---

## Requisitos para compilar e rodar


| Item                     | Versão / observação                                                        |
| ------------------------ | -------------------------------------------------------------------------- |
| **Xcode**                | Última versão estável recomendada (compatível com Swift 5 e SDK do iOS 17) |
| **iOS mínimo do target** | **17.0**                                                                   |
| **Dispositivo**          | Simulador ou iPhone físico com iOS ≥ 17                                    |
| **Rede**                 | Necessária no primeiro load (HTTPS para a API)                             |


---

## Como abrir o projeto

1. Clonar ou baixar e descompactar este repositório
2. Abrir `DesafioIngresso.xcodeproj` no Xcode
3. Na primeira abertura, o Xcode resolve o pacote Swift (**Kingfisher**). Se aparecer aviso, use **File → Packages → Resolve Package Versions**.
4. Selecionar o scheme `**DesafioIngresso`** e um simulador (por exemplo **iPhone 15** ou outro com iOS ≥ 17, conforme o que você tiver instalado).
5. **Run** (⌘R) para instalar e rodar o app.

### Testes

- **Todos os testes** (unitários + UI): **Product → Test** (⌘U)
- **Só unitários**: no painel de testes, rode o target `DesafioIngressoTests`
- **Só UI**: rode o target `DesafioIngressoUITests`

---

## API utilizada

- **Método:** `GET`
- **URL:** `https://api-content.ingresso.com/v0/events/coming-soon/partnership/desafio`
- **Configuração no código:** `DesafioIngresso/Model/APIEndpoints.swift`

Não há chaves de API; o endpoint é público em HTTPS

---

## Funcionalidades do App

### Obrigatório em relação ao desafio

- Lista em **** dos filmes em breve
- **Loading** inicial
- **Pôster** com imagem remota quando disponível; **placeholder** quando não tem imagem disponível
- **Nome** do filme
- **Data de estreia** quando a API devolve dado utilizável
- **Ordenação** pela proximidade da estreia, com base em `premiereDate` (o mais próximo primeiro; sem data fica de forma consistente no fim da ordenação — ver `ComingSoonSorter`)
- **Arquitetura** organizada (MVVM + camada de modelo/serviços)

### Sugestões do Desafio

- **Busca** por título
- **Pull to refresh** para pedir a lista de novo
- **Tela de detalhe** (sinopse, gêneros, duração, classificação indicativa, estreia)
- **Favoritos** (persistência local)
- **Compartilhar** (`ShareLink` no detalhe dos filmes)
- **Filtro “Este mês”**, favoritos e pré-venda no menu da barra
- **Filtro por gêneros** (chips; combinação **E** entre os gêneros selecionados)
- Indicador visual de **pré-venda** (campo `inPreSale` no JSON, no mesmo sentido do `isPreSale` do enunciado)

---

## Arquitetura e estrutura de pastas


| Pasta / área                                   | Função                                                                                                                                                                                                                                                                              |
| ---------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `**DesafioIngresso/Model/`**                   | DTOs, mapeamento (`ComingSoonMapper`), modelo de domínio (`ComingSoonMovie`), `ComingSoonService`, ordenação, erros, HTTP (`Networking`), favoritos (`FavoritesStoring`), datas injetáveis (`DateProviding`), logging (`AppLogger`), IDs de acessibilidade / config de testes de UI |
| `**DesafioIngresso/ViewModel/`**               | `ComingSoonViewModel`: estado da lista, filtros, busca, favoritos, fase (idle/loading/loaded/failed)                                                                                                                                                                                |
| `**DesafioIngresso/View/`**                    | SwiftUI: lista, células, detalhe, estados vazio/erro/loading, barras de filtro                                                                                                                                                                                                      |
| `**DesafioIngresso/DesafioIngressoApp.swift`** | Entrada do app, dark mode, tela de launch até a primeira resposta da API.                                                                                                                                                                                                           |


Fluxo resumido: **View** chama o **ViewModel** → **Service** faz o pedido HTTP → validação → **decode** do DTO → **mapper** → lista ordenada → UI reativa (`@Observable`)

---

## Decisões de implementação

- **MVVM com uma pasta de “Model” larga.** Junto rede, DTO, domínio e persistência na mesma área lógica para não espalhar arquivo demais num app pequeno. O ViewModel fica só com estado e regra de tela; quem fala com HTTP é o serviço
- `**@Observable` no lugar de `ObservableObject`.** O target é iOS 17+, e a API nova simplifica a ligação com SwiftUI. Não compensava carregar `@Published` e boilerplate só por compatibilidade com versão antiga
- **Kingfisher nos pôsteres.** O `AsyncImage` até serve num desafio, mas com grid e scroll repetido o cache e o cancelamento de download economizam trabalho e reduzem “flicker” quando você volta para a lista. Atende o requisito de lib de terceiros sem inventar dependência à toa
- **Ordenação num** `ComingSoonSorter` **separado.** O enunciado trava a regra da estreia; isolar num enum/arquivo deixa o critério testável a parte e evita mudar a ordenação sem querer quando você mexe nos filtros
- **Debounce na busca.** O campo dispara muitas vezes; esperar alguns milissegundos antes de filtrar evita recalcular a lista a cada letra sem ganho real para o usuário
- **Pull-to-refresh e cancelamento.** O sistema pode cancelar a `Task` da rede. Tratei cancelamento como “volta para o estado anterior mantendo a lista”, não como erro vermelho, para não assustar quem só puxou para atualizar
- **Testes de UI sem rede.** Os argumentos de lançamento injetam um serviço fake no app. Assim o CI (ou você) não depende da API estar rápida ou no ar para validar loading/erro/lista
- **Favoritos no UserDefaults.** Persistimos apenas identificadores dos filmes, já públicos na própria API, sem credenciais ou dados pessoais, o que torna um armazenamento local simples suficiente para este desafio. Em um produto com login ou sincronização entre dispositivos, faria sentido revisar o modelo (por exemplo Keychain para políticas explícitas de privacidade no backend)

---

## Dependência de terceiros

- **[Kingfisher](https://github.com/onevcat/Kingfisher)** (Swift Package Manager): cache e load assíncrono das imagens dos pôsteres

Versão fixada em `DesafioIngresso.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved`.

---

## Logging

Usa `**os.Logger`** (`AppLogger`), com categorias:

- `networking` — pedidos e falhas de rede
- `decoding` — problemas de parse do JSON
- `ui` — ciclos de load da lista e erros mostrados para o usuário

No **Console** do Xcode, filtre pelo subsistema `guilherme.gomes.DesafioIngresso` ou pelo nome da categoria

---

## Testes

### Unitários (`DesafioIngressoTests`)

- Ordenação por data de estreia (`ComingSoonSorterTests`)
- Mapeamento JSON → modelo (`ComingSoonMapperTests`)
- Serviço HTTP com `URLProtocol` mock (`ComingSoonServiceTests`)
- View model: estados, filtros e busca (`ComingSoonViewModelTests`)

### UI (`DesafioIngressoUITests`)

- Cenários com **dados fixos** e **sem rede real**, via argumentos de lançamento tratados em `UITestAppConfiguration`:


| Argumento                 | Efeito                       |
| ------------------------- | ---------------------------- |
| `-ui-testing-movies`      | Lista de filmes de exemplo   |
| `-ui-testing-error`       | Simula falha (ex.: HTTP 503) |
| `-ui-testing-empty`       | Lista vazia                  |
| `-ui-testing-slow-movies` | Sucesso com atraso (loading) |


Esses argumentos são usados pelos testes de UI; no uso normal o app chama a API de verdade.

---

## Segurança e privacidade

- **Tráfego:** somente HTTPS para o domínio da API; sem credencial embutida
- **Favoritos:** salvos em **UserDefaults** pelo identificador do filme. Dado não sensível, só preferência local
- **Não** foi identificada vulnerabilidade grave no escopo deste desafio; a superfície é leitura de JSON público e armazenamento local simples. Se evoluir para login ou chaves, o caminho é **Keychain** e política de secrets fora do repositório.

---

## Referência visual do desafio

Imagens de referência do enunciado (opcional), na raiz do projeto:

- `filmes-em-breve-1.png`
- `filmes-em-breve-2.png`

---

