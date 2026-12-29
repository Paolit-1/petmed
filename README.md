# PetMed

Historial médico de mascotas hecho con Flutter. Los datos se guardan en el dispositivo.

## Diagrama descriptivo

```mermaid
flowchart TD
  A[Inicio de la app] --> B[Mascotas]
  B --> C[Agregar mascota]
  B --> D[Historial y filtros]
  B --> E[Agregar registro]
  A --> F[Recordatorios]
  A --> G[Ajustes]
  C & E --> H[(Almacenamiento local)]
  D & F --> H
```

## Pruebas manuales

| Caso                  | Resultado esperado      | Resultado obtenido                              |
| --------------------- | ----------------------- | ----------------------------------------------- |
| Agregar mascota       | Aparece en el selector  | ![alt text](image.png) ![alt text](image-1.png) |
| Agregar vacuna futura | Se muestra como Próxima | ![alt text](image-2.png)                        |
| Marcar como hecho     | Cambia a Al día         | ![alt text](image-3.png)                        |
| Filtrar por Cita      | Solo se ven citas       | ![alt text](image-4.png)                        |
| Cerrar y abrir la app | Los datos se conservan  | ![alt text](image-5.png)                        |

## Capturas de pantalla

![alt text](image.png) ![alt text](image-1.png)
![alt text](image-2.png)
![alt text](image-3.png)
![alt text](image-4.png)
![alt text](image-5.png)

## Ejecutar

`flutter create --platforms=android .` y después `flutter run`.
