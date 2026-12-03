# XuperDestruClear

Repositorio de actualizaciones automáticas de XuperDestruClear (`com.xuper.destruclear`).

La app consulta al arrancar:

```
https://raw.githubusercontent.com/jrodriguez2218/XuperDestruClear/main/ota/apkv5.json
```

Si `versionCode` es mayor que el instalado, descarga la APK indicada en `url`, comprueba
tamaño, SHA-256, paquete, que la URL esté dentro de este repo y que la firma coincida con
la app instalada, y abre el instalador.

## Estructura

```
ota/apkv5.json                                  manifiesto que lee la app
releases/apkv5/<versionCode>/XuperDestruClear.apk
publicar.ps1                                    genera el manifiesto y hace push
```

## Publicar una versión nueva

1. Sube `versionCode` en `apktool.yml`, recompila y firma **con la misma clave**.
2. Ejecuta:
   ```powershell
   .\publicar.ps1 -Apk "C:\ruta\XuperDestruClear.apk" -VersionCode 43824 -VersionName "4.35.42" -Notas "Qué cambió"
   ```

El repo tiene que ser **público** (raw.githubusercontent.com no sirve repos privados).
