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
| Caso | Resultado esperado | Resultado obtenido |
|---|---|---|
| Agregar mascota | Aparece en el selector | |
| Agregar vacuna futura | Se muestra como Próxima | |
| Marcar como hecho | Cambia a Al día | |
| Filtrar por Cita | Solo se ven citas | |
| Cerrar y abrir la app | Los datos se conservan | |

## Capturas de pantalla
Pendientes.

## Ejecutar
`flutter create --platforms=android .` y después `flutter run`.
