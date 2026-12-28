# Primeros pasos

El repositorio contiene una implementación en desarrollo; no se necesita un paquete NuGet publicado.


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


[Diccionario (English)](../../en/dictionary/dictionary.md) · [Proveedores SQL (English)](../../en/providers/sql.md)
