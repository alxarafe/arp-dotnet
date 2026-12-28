# Optional SQL providers

The ordinary solution includes provider libraries but no database integration projects. Applications supply the
ADO.NET driver and fresh closed connections. No database is started by ordinary solution tests.

| Provider | Historically tested engine |
| --- | --- |
| PostgreSQL | PostgreSQL 18.6 |
| MySQL | MySQL 8.4 |
| MariaDB | MariaDB 12.3 |
| SQL Server | SQL Server 2022 Developer |

Run from the repository root with Git, Docker, Python 3 and network access. The persistence runner requires both
pinned contract checkouts for LIST/GET evidence; the multiprovider runner requires only the LIST/GET checkout.
Reports must be under `~/Desarrollo/tmp`; the multiprovider destination must not already exist.

```bash
set -e
mkdir -p "$HOME/Desarrollo/tmp"
OUTPUT=$(mktemp -d "$HOME/Desarrollo/tmp/arp-dotnet-audit.XXXXXX")
CONTRACT=$(mktemp -d /tmp/arp-dotnet-contract.XXXXXX)
LISTGET=$(mktemp -d /tmp/arp-dotnet-listget.XXXXXX)
git clone https://github.com/alxarafe/arp-contract.git "$CONTRACT"
git clone https://github.com/alxarafe/arp-contract.git "$LISTGET"
git -C "$CONTRACT" checkout --detach "$(cat contract.ref)"
git -C "$LISTGET" checkout --detach "$(cat listget-contract.ref)"
python3 providers/integration-docker.py --contract "$CONTRACT" \
    --listget-contract "$LISTGET" --output "$OUTPUT/postgresql-persistence"
python3 providers/integration-sql-engines.py --engine all \
    --listget-contract "$LISTGET" --output "$OUTPUT/multi-engine"
```

The second runner includes PostgreSQL as well as MySQL, MariaDB and SQL Server, sequentially. SQL Server uses
Developer edition and the runner accepts its EULA. Reports and contract checkouts remain for inspection.
Avoid concurrent changes to other Docker containers during inventory checks. No host database ports are published.

Review [provider evidence and restrictions](../../../sql-providers-dotnet-001.md) before use. MySQL/MariaDB require
ordinary nonpartitioned InnoDB tables; SQL Server transaction-held table locks can block writers. Historical
results are not certification of every configuration or a new checkout.
