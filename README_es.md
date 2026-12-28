# ARP para .NET

[English](README.md)

Implementación independiente en C# de Alxarafe Resource Platform (ARP), una plataforma de metadatos y operaciones empresariales basada en contratos. Separa las definiciones de negocio del almacenamiento y la presentación para reutilizar su semántica sin depender de una base de datos o interfaz concreta.

## Capacidades implementadas

- Diccionarios escalares inmutables con 17 tipos, validación numérica exacta y entrada JSON/YAML.
- Resolución de metadatos CDS de lectura, publicación de generaciones e invalidación explícita.
- LIST/GET independiente del almacenamiento y proveedores opcionales PostgreSQL, MySQL, MariaDB y SQL Server.
- Persistencia y recuperación opcionales de metadatos físicos.

El núcleo no requiere ASP.NET ni Entity Framework. Los proveedores SQL utilizan `DbConnection` y `DbCommand`; la aplicación aporta el controlador y conexiones nuevas cerradas. La solución ordinaria no inicia bases de datos. No se afirma soporte de escritura, transporte HTTP general ni paridad con PHP.

## Arquitectura

```text
Aplicación
    -> Núcleo de diccionario / CDS / LIST-GET
        <- Capa SQL común de lectura y metadatos
            <- Proveedores PostgreSQL / MySQL-MariaDB / SQL Server
```

La autoridad semántica es [arp-contract](https://github.com/alxarafe/arp-contract). `contract.ref` y `listget-contract.ref` fijan las revisiones independientes del contrato. Las demás implementaciones no son referencias de resultados de prueba.

## Primeros pasos

Requisitos: Git, Docker y acceso a la red para obtener inicialmente la imagen, el contrato y las dependencias NuGet bloqueadas. Como alternativa, un SDK estable de .NET 10. Ejecutar desde la raíz del repositorio:

```bash
CONTRACT=$(mktemp -d /tmp/arp-dotnet-contract.XXXXXX)
git clone https://github.com/alxarafe/arp-contract.git "$CONTRACT"
git -C "$CONTRACT" checkout --detach "$(cat contract.ref)"
docker run --rm --user "$(id -u):$(id -g)" \
    -e DOTNET_CLI_HOME=/tmp -e NUGET_PACKAGES=/tmp/nuget \
    -e ARP_CONTRACT_PATH=/contract \
    -v "$PWD:/work" -v "$CONTRACT:/contract:ro" -w /work \
    mcr.microsoft.com/dotnet/sdk:10.0 \
    sh -ec 'dotnet restore Arp.slnx --locked-mode && dotnet test Arp.slnx --no-restore -c Release'
```

## Ejemplo básico

```csharp
using Alxarafe.Arp.Dictionary;

var source = SourceSnapshot.FromUtf8("application", "dictionary:finance", SourceFormat.Json, """
    {"apiVersion":"arp.dictionary/v1","elements":[
      {"id":"finance.amount","type":"DECIMAL","constraints":{"precision":18,"scale":2}}
    ]}
    """);

BuildResult build = new CatalogBuilder().BuildCatalog([source]);
if (!build.IsValid)
{
    // build.Issues includes typed errors and trusted diagnostic provenance.
    // build.Catalog is null; no partial snapshot is exposed.
    return;
}
Catalog catalog = build.Catalog!;
ResolutionResult found = catalog.Resolve("finance.amount");
ElementDescriptor descriptor = found.Descriptor!;
ValidationResult result = catalog.Validate("finance.amount", "1.2300");
// result.IsValid == true; result.NormalizedValue is "1.23"
```

## Documentación y estado

- [Primeros pasos](docs/public/es/getting-started/getting-started.md)

- [Índice documental (English)](docs/README.md)
- [Arquitectura (English)](docs/architecture/README.md)
- [Historial de cambios (English)](CHANGELOG.md) · [Contribuciones (English)](CONTRIBUTING.md)
- [Evidencias y límites SQL (English)](docs/sql-providers-dotnet-001.md)

El repositorio contiene una implementación en desarrollo. La verificación utiliza dependencias bloqueadas y contratos fijados; los informes históricos no certifican cualquier despliegue. No se presupone la publicación de paquetes NuGet.

Licencia: [Apache 2.0](LICENSE).
