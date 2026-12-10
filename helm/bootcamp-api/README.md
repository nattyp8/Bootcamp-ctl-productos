# Chart Helm de Bootcamp API

Este chart convierte los manifiestos estaticos de `k8s/` en plantillas reutilizables. La imagen permanece igual entre entornos y la configuracion se inyecta al iniciar el Pod:

- `ConfigMap`: ambiente, puerto, niveles de log y stock minimo permitido.
- `Secret`: cadena de conexion u otras credenciales.
- `envFrom`: carga todas las claves de ambos recursos como variables de entorno.

Las claves de las variables estan escritas explicitamente en `configmap.yaml` y `secret.yaml`. `values.yaml` contiene solamente los valores que se pueden cambiar.

Las plantillas son autocontenidas y no usan `_helpers.tpl`, para que durante la clase se pueda seguir cada nombre y label directamente desde el archivo que genera el recurso.

## Validar sin desplegar

```bash
helm lint helm/bootcamp-api
helm template bootcamp-api helm/bootcamp-api
```

## Desplegar con un Secret existente (recomendado)

Crear el Secret fuera del repositorio. El comando no debe guardarse en el historial compartido ni en archivos versionados:

```bash
kubectl create secret generic bootcamp-api-secret \
  --from-literal='ConnectionStrings__BootcampDb=Host=host.minikube.internal;Port=5432;Database=bootcamp_db;Username=bootcamp_user;Password=CAMBIAR'

helm upgrade --install bootcamp-api helm/bootcamp-api \
  --wait
```

El chart mantiene un unico `values.yaml`. Si un entorno necesita cambiar un valor, el pipeline puede sobrescribir solamente esa clave. Por ejemplo, para produccion:

```bash
helm upgrade --install bootcamp-api helm/bootcamp-api \
  --set configMap.aspnetcoreEnvironment=Production \
  --wait
```

## Alternativa: Secret administrado por Helm

Solo para una demostracion local se puede suministrar el dato al instalar. No escribir el valor real en `values.yaml`:

```bash
helm upgrade --install bootcamp-api helm/bootcamp-api \
  --set secret.create=true \
  --set-string 'secret.connectionString=Host=host.minikube.internal;Port=5432;Database=bootcamp_db;Username=bootcamp_user;Password=CAMBIAR'
```

## Comprobar el despliegue

```bash
kubectl get deployments,pods,services,configmaps,secrets
kubectl logs deployment/bootcamp-api
kubectl port-forward service/bootcamp-api 8080:80
```

En Development, Scalar queda disponible en `http://localhost:8080/scalar/v1`.

