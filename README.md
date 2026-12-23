# INF008 — Trabalho prático 2026.2

O [enunciado](INF008-trabalho-pratico.pdf) contém os requisitos, as regras de negócio, os entregáveis e a rubrica. Este guia prepara o ambiente e reúne cenários reproduzíveis para desenvolvimento e correção.

## Banco MariaDB

Pré-requisitos: Docker Engine em execução e Docker Compose v2. Execute os comandos na pasta que contém este guia.

```bash
docker compose up -d --wait
docker compose ps
docker compose exec mariadb mariadb -u inf008 -p lab_reservations
```

O cliente SQL solicita a senha local da aplicação.

| Configuração | Valor padrão |
| --- | --- |
| URL JDBC | `jdbc:mariadb://127.0.0.1:3310/lab_reservations` |
| Usuário | `inf008` |
| Senha local | `inf008_local` |
| Porta publicada | `3310`, vinculada a `127.0.0.1` |

Se necessário, configure `INF008_DB_PORT`, `INF008_DB_PASSWORD` e `INF008_DB_ROOT_PASSWORD` em um arquivo `.env` ao lado do Compose. Ao alterar a porta ou a senha, ajuste também a configuração de conexão da aplicação. As credenciais do banco são criadas na inicialização de um volume vazio.

O Compose aplica `db/init/01_schema.sql` e `db/init/02_seed.sql` na criação do volume. `docker compose down` encerra o ambiente e preserva o volume. Para voltar aos dados iniciais, use os comandos abaixo. **A opção `--volumes` apaga os dados do banco deste projeto.**

```bash
docker compose down --volumes
docker compose up -d --wait
```

Quem usou uma versão anterior do trabalho pode preservar o volume antigo criando um projeto Compose separado. Use `docker compose -p inf008-lab-revisado` em todos os comandos e escolha outra `INF008_DB_PORT` se o ambiente anterior ainda estiver ativo.

O enunciado inclui o diagrama entidade-relacionamento do esquema inicial. A fonte está em [`db/diagrama-er.puml`](db/diagrama-er.puml). Para gerar o SVG com PlantUML, execute `plantuml -tsvg db/diagrama-er.puml` na pasta deste guia.

## Dados fictícios

O banco vem com 12 solicitantes, 5 tipos de equipamento e 20 unidades, quatro de cada tipo. As 24 reservas incluem 16 confirmadas e 8 canceladas. Os 8 bloqueios incluem 6 futuros e 2 já encerrados no momento da inicialização. Todos os 12 solicitantes têm ao menos uma reserva. Por exemplo, Ana Ribeiro tem as reservas 1 e 13, ambas confirmadas. Bruno Lima tem as reservas 2 e 18, ambas canceladas.

O cenário das câmeras ocorre 14 dias após a primeira inicialização do volume, das 10h às 12h em Salvador. O banco usa UTC nas colunas `DATETIME(6)`, e a interface usa `America/Bahia` para a entrada e a exibição de horários. Consulte a data do cenário na reserva inicial da CAM-01:

```sql
SELECT r.id, u.asset_tag, r.start_at - INTERVAL 3 HOUR AS start_in_bahia,
       r.end_at - INTERVAL 3 HOUR AS end_in_bahia
FROM reservations AS r
JOIN equipment_units AS u ON u.id = r.equipment_unit_id
WHERE r.id = 1;
```

| Unidade | Situação inicial das 10h às 12h | Disponível? |
| --- | --- | --- |
| CAM-01 | Reserva 1 de Ana Ribeiro confirmada | Não |
| CAM-02 | Bloqueio 1 para calibração | Não |
| CAM-03 | Reserva 2 de Bruno Lima cancelada | Sim |
| CAM-04 | Intervalo livre | Sim |

## Microkernel Java

A base usa JDK 21, Maven 3.9 e JavaFX 17. Execute a partir da pasta `microkernel/`:

```bash
cd microkernel
java -version
mvn install
mvn exec:java -pl app
```

A base abre uma janela JavaFX com uma aba do plugin de exemplo. O [guia do microkernel](microkernel/README.md) descreve como declarar os módulos de plugins. Cada JAR instalado diretamente em `microkernel/plugins/` deve ter o nome da classe de entrada, que implementa `IPlugin` no pacote `br.edu.ifba.inf008.plugins`.

No trabalho, as telas devem ser registradas com o `IUIController`. Tanto JDBC direto quanto JPA com Hibernate podem ser usados nas consultas e gravações dos requisitos funcionais. As duas abordagens usam a URL e as credenciais do MariaDB indicadas acima.

Inclua o MariaDB Connector/J e, ao usar JPA, o Hibernate no classpath da aplicação executada pelo Maven. Um caminho é declarar essas dependências no módulo `app`. Coloque as bibliotecas compartilhadas no classpath do aplicativo, pois o carregador tenta inicializar como plugin cada JAR diretamente na pasta `plugins/`. Registre no README da dupla qual abordagem foi usada, como configurar a conexão e como executar a aplicação.

## Roteiro de verificação do trabalho

Use o intervalo das 10h às 12h do cenário das câmeras. As linhas da tabela partem dos dados iniciais. Execute primeiro as consultas e as tentativas recusadas. Rode os cenários que gravam dados de forma independente ou em intervalos equivalentes com o mesmo estado inicial.

| Cenário | Ação | Resultado esperado |
| --- | --- | --- |
| Disponibilidade (RF1) | Consulte as câmeras. | A lista oferece CAM-03 e CAM-04. |
| Reserva e conflitos (RF2) | Tente reservar CAM-01 e CAM-02. Depois reserve CAM-03 para Ana Ribeiro. | As duas primeiras unidades ficam indisponíveis. A reserva da CAM-03 é confirmada. |
| Intervalos adjacentes (RF1 e RF2) | Consulte e reserve a CAM-01 das 12h às 13h do mesmo dia. Consulte também a CAM-02 nesse intervalo. | A reserva da CAM-01 é confirmada. A CAM-02 está livre após o fim do bloqueio. |
| Listagem (RF3) | Consulte as reservas de Ana Ribeiro e, em seguida, de Bruno Lima. | A listagem de Ana inclui a reserva 1 confirmada e a de Bruno inclui a reserva 2 cancelada. |
| Cancelamento (RF4) | Cancele a reserva 1 antes do início e refaça a consulta das 10h às 12h. | A reserva 1 permanece na listagem como cancelada. A CAM-01 volta a ficar disponível. |
| Manutenção (RF5) | Tente bloquear a CAM-01 e a CAM-02. Depois registre um bloqueio para a CAM-04. | As duas primeiras tentativas são recusadas. A CAM-04 deixa de estar disponível durante o bloqueio. |
| Persistência | Após criar uma reserva, cancelar outra e cadastrar um bloqueio, reinicie a aplicação. Pare e suba o Compose com o mesmo volume. | A listagem, os estados e a disponibilidade continuam refletindo as operações efetuadas. |

## Entrega

Envie o trabalho e o link do vídeo de especificação no mesmo e-mail para **sandroandrade@ifba.edu.br**, até **12/01/2027 às 23h59**, no horário de Salvador. Confira os itens da entrega no enunciado.

A versão editável do enunciado está em `INF008-trabalho-pratico.odt`. Para exportá-la em PDF com o LibreOffice Writer, use as fontes Titillium Web e Roboto Mono.
