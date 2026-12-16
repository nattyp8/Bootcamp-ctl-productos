\# Bootcamp - API de Productos



Proyecto final del curso de desarrollo de APIs con .NET, Docker y Kubernetes.



Consiste en una API REST para la gestión de productos, desarrollada

aplicando Clean Architecture y CQRS, con persistencia en PostgreSQL,

logging estructurado mediante Serilog y Seq, y despliegue automatizado

mediante GitHub Actions, Docker, Kubernetes y Helm.



\## Tecnologías utilizadas



\- .NET 10 / ASP.NET Core

\- Clean Architecture

\- CQRS

\- Entity Framework Core

\- FluentValidation

\- PostgreSQL

\- OpenAPI / Scalar

\- Docker y Docker Hub

\- Kubernetes / Minikube

\- Helm

\- Serilog

\- Seq

\- GitHub Actions



\## Arquitectura del proyecto



El proyecto está organizado en cuatro capas.



| Capa | Responsabilidad |

|------|-----------------|

| Api | Endpoints, configuración, middleware y manejo de excepciones |

| Application | Casos de uso, comandos, consultas y validaciones |

| Domain | Entidades, reglas de negocio y contratos del dominio |

| Infrastructure | Persistencia, repositorios y acceso a PostgreSQL |



Se aplica CQRS para separar las operaciones de lectura y escritura.



Los comandos y consultas se procesan mediante handlers, incorporando

behaviors para la validación y el registro de operaciones.



\## Estructura del repositorio



| Directorio | Contenido |

|------------|-----------|

| src/ | Código fuente de la aplicación |

| database/ | Scripts SQL para PostgreSQL |

| k8s/ | Manifiestos de Kubernetes |

| k8s/seq/ | Configuración de Seq |

| helm/bootcamp-api/ | Chart de Helm |

| .github/workflows/ | Pipeline de CI/CD |



\## Requisitos previos



\- .NET SDK 10

\- PostgreSQL

\- Docker Desktop

\- Minikube

\- kubectl

\- Helm 4

\- Git



\## 1. Clonar el repositorio



```powershell

git clone https://github.com/nattyp8/Bootcamp-ctl-productos.git

Set-Location Bootcamp-ctl-productos

```



\## 2. Configuración de la base de datos



Crear una base de datos PostgreSQL denominada bootcamp\_db y un

usuario con permisos sobre ella.



Conectarse a la base de datos con el usuario propietario y ejecutar

los siguientes scripts en orden desde DBeaver, pgAdmin o psql.



| Script | Descripción |

|--------|-------------|

| 01\_create\_tables.sql | Creación de la tabla, restricciones e índices |

| 02\_insert\_products.sql | Inserción de datos de ejemplo |

| 03\_select\_products.sql | Consultas de verificación |



\## 3. Ejecución local



Configurar la cadena de conexión mediante User Secrets.

Reemplazar los valores de usuario y contraseña por los correspondientes

al entorno local.



```powershell

dotnet user-secrets set "ConnectionStrings:BootcampDb" "Host=localhost;Port=5432;Database=bootcamp\_db;Username=TU\_USUARIO;Password=TU\_PASSWORD" --project .\\src\\BootcampCLTNoviembre.Api

```



Restaurar las dependencias y compilar la solución.



```powershell

dotnet restore

dotnet build

```



Ejecutar la API.



```powershell

dotnet run --project .\\src\\BootcampCLTNoviembre.Api --launch-profile https

```



Accesos locales:



\- Scalar: https://localhost:7276/scalar

\- OpenAPI: https://localhost:7276/openapi/v1.json

\- API: https://localhost:7276/v1/api/products



La documentación interactiva se encuentra habilitada en el ambiente

Development.



\## 4. Endpoints disponibles



| Método | Endpoint | Descripción | Respuesta exitosa |

|--------|----------|-------------|-------------------|

| GET | /v1/api/products | Listar productos | 200 |

| GET | /v1/api/products/{id} | Obtener producto por ID | 200 |

| POST | /v1/api/products | Crear producto | 201 |

| PUT | /v1/api/products/{id} | Actualizar producto | 200 |

| PATCH | /v1/api/products/{id} | Actualizar parcialmente | 200 |

| DELETE | /v1/api/products/{id} | Eliminar producto | 204 |



Búsqueda por nombre:



```http

GET /v1/api/products?search=notebook

```



Ejemplo de creación de producto:



```json

{

&#x20; "name": "Mouse inalámbrico USB",

&#x20; "description": "Mouse inalámbrico de oficina",

&#x20; "price": 35.50,

&#x20; "stock": 15

}

```



\## 5. Validaciones y manejo de errores



La aplicación incorpora validaciones mediante FluentValidation

y un manejador global de excepciones utilizando ProblemDetails.



Principales validaciones:



\- Nombre obligatorio.

\- Nombre único sin distinguir mayúsculas y minúsculas.

\- Precio mayor o igual a cero.

\- Stock mínimo configurable.

\- Validación de los campos enviados en actualizaciones parciales.



| Código HTTP | Descripción |

|-------------|-------------|

| 400 | Solicitud inválida o error de validación |

| 404 | Producto inexistente |

| 500 | Error interno del servidor |

| 503 | Servicio de base de datos no disponible |



\## 6. Ejecución con Docker



Construir la imagen desde la raíz del proyecto.



```powershell

docker build -t bootcamp-clt-api:local .

```



Configurar la conexión a PostgreSQL en una variable de entorno

de PowerShell.



```powershell

$env:ConnectionStrings\_\_BootcampDb = "Host=host.docker.internal;Port=5432;Database=bootcamp\_db;Username=TU\_USUARIO;Password=TU\_PASSWORD"

```



Ejecutar el contenedor.



```powershell

docker run --rm -d `

&#x20; --name bootcamp-api-local `

&#x20; -p 9090:9090 `

&#x20; -e ASPNETCORE\_ENVIRONMENT=Development `

&#x20; -e ConnectionStrings\_\_BootcampDb `

&#x20; -e Seq\_\_ServerUrl=http://host.docker.internal:5341 `

&#x20; bootcamp-clt-api:local

```



Consultar los logs del contenedor.



```powershell

docker logs -f bootcamp-api-local

```



Acceder a la API:



http://localhost:9090/v1/api/products



Detener el contenedor:



```powershell

docker stop bootcamp-api-local

```



\## 7. Despliegue en Kubernetes con Helm



Iniciar Docker Desktop y Minikube.



```powershell

minikube start

minikube status

kubectl config current-context

```



Verificar que el contexto activo sea minikube.



\### Desplegar Seq



```powershell

kubectl apply -f k8s/seq/00-namespace.yaml

kubectl apply -f k8s/seq

kubectl rollout status deployment/seq -n logging

```



\### Configurar el Secret de PostgreSQL



Para una instalación nueva, crear el namespace de la aplicación.



```powershell

kubectl create namespace bootcamp

```



Si el namespace ya existe, omitir este comando.



Copiar el archivo de ejemplo.



```powershell

Copy-Item k8s/secret.example.yaml k8s/secret.yaml

```



Editar k8s/secret.yaml con las credenciales locales de PostgreSQL

y utilizar host.minikube.internal como servidor.



Aplicar el Secret.



```powershell

kubectl apply -f k8s/secret.yaml -n bootcamp

```



El archivo con las credenciales locales debe mantenerse fuera

del control de versiones.



\### Validar el chart



```powershell

helm lint ./helm/bootcamp-api

helm template bootcamp-api ./helm/bootcamp-api

```



\### Desplegar la API



```powershell

helm upgrade --install bootcamp-api ./helm/bootcamp-api `

&#x20; --namespace bootcamp `

&#x20; --create-namespace `

&#x20; --set secret.create=false `

&#x20; --set-string configMap.minimumStock=5

```



Este procedimiento utiliza un Secret creado previamente.

El pipeline de CI/CD utiliza la alternativa de creación del

Secret mediante Helm. Para una instalación determinada se debe

mantener un único método de administración del Secret.



\### Verificar el despliegue



```powershell

kubectl get pods -n bootcamp

kubectl get services -n bootcamp

kubectl rollout status deployment/bootcamp-api -n bootcamp

helm list -n bootcamp

```



\### Acceder a la API



```powershell

kubectl port-forward -n bootcamp service/bootcamp-api 9091:80

```



Mantener la terminal abierta.



\- API: http://localhost:9091/v1/api/products

\- Scalar: http://localhost:9091/scalar



\## 8. Parametrización del stock mínimo



El stock mínimo se configura mediante ProductSettings y se aplica

en las operaciones POST, PUT y PATCH cuando corresponde.



En Kubernetes se permite modificar el valor mediante Helm.



```powershell

helm upgrade bootcamp-api ./helm/bootcamp-api `

&#x20; --namespace bootcamp `

&#x20; --reuse-values `

&#x20; --set-string configMap.minimumStock=10

```



Reiniciar el Deployment para cargar las nuevas variables de entorno.



```powershell

kubectl rollout restart deployment/bootcamp-api -n bootcamp

kubectl rollout status deployment/bootcamp-api -n bootcamp

```



\## 9. Observabilidad con Serilog y Seq



La aplicación implementa logging estructurado y centralizado.



Se registran las siguientes propiedades:



\- Application

\- Environment

\- Version

\- CorrelationId

\- RequestMethod

\- RequestPath

\- StatusCode

\- ElapsedMs

\- PodName

\- PodNamespace

\- PodIp

\- NodeName



Los niveles de logging se utilizan según el tipo de evento.



| Nivel | Uso |

|-------|-----|

| Debug | Inicio de solicitudes y eventos técnicos |

| Information | Operaciones exitosas |

| Warning | Errores controlados de solicitudes |

| Error | Errores internos |

| Fatal | Fallos críticos de arranque |



\### Acceder a Seq



```powershell

kubectl port-forward -n logging service/seq-ui 8081:80

```



Abrir http://localhost:8081



Para enviar logs desde la API ejecutada localmente, habilitar

también el puerto de ingesta en otra terminal.



```powershell

kubectl port-forward -n logging service/seq 5341:5341

```



La API desplegada en Kubernetes utiliza el servicio interno:



```text

http://seq.logging.svc.cluster.local:5341

```



\### Filtros de ejemplo en Seq



Eventos del namespace bootcamp:



```sql

PodNamespace = 'bootcamp'

```



Errores:



```sql

@Level = 'Error'

```



Advertencias:



```sql

@Level = 'Warning'

```



Consultar logs directamente desde Kubernetes:



```powershell

kubectl logs -n bootcamp -l app.kubernetes.io/instance=bootcamp-api --prefix --tail=20

```



\## 10. Integración y despliegue continuo



El proyecto utiliza GitHub Actions para automatizar la integración

y el despliegue de la aplicación.



Archivo de configuración:



.github/workflows/ci-cd.yml



\### Integración continua (CI)



\- Descarga del código fuente.

\- Configuración del SDK de .NET.

\- Restauración de dependencias.

\- Compilación en Release.

\- Ejecución de dotnet test.

\- Validación del chart de Helm.

\- Construcción de la imagen Docker.

\- Publicación en Docker Hub.



Las imágenes se versionan utilizando los primeros siete caracteres

del identificador del commit y la etiqueta latest.



\### Despliegue continuo (CD)



\- Verificación del entorno Minikube.

\- Despliegue de Seq.

\- Despliegue de la API mediante Helm.

\- Verificación de la imagen desplegada.

\- Verificación del stock mínimo.

\- Prueba HTTP del endpoint de productos.



El despliegue utiliza un runner autohospedado en Windows con acceso

a Minikube y Helm.



\### Configuración de GitHub Secrets



| Secret | Descripción |

|--------|-------------|

| DOCKERHUB\_USERNAME | Usuario de Docker Hub |

| DOCKERHUB\_TOKEN | Token de acceso a Docker Hub |

| DB\_CONNECTION\_STRING | Cadena de conexión a PostgreSQL |



El pipeline está configurado para ejecutarse mediante push a la

rama main o mediante ejecución manual con workflow\_dispatch.



Para ejecutar el CD se requiere un runner disponible en un entorno

de confianza. Se recomienda aislar el runner y evitar conectarlo

directamente a repositorios públicos.



\## Autora



Natalia Vallejos



Proyecto final del curso de APIs con .NET, Docker y Kubernetes.

