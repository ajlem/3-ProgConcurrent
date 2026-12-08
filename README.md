# Programación Concurrente

Repositorio con los ejercicios de la asignatura **Programación Concurrente** del Grado en Ingeniería Informática.

La asignatura trabaja distintos mecanismos de sincronización y comunicación entre procesos/hilos en varios lenguajes:

- **Java** - semáforos y memoria compartida.
- **Ada** - objetos protegidos (*protected types*), equivalentes a monitores.
- **Go** - paso de mensajes mediante colas (RabbitMQ / AMQP).

Cada ejercicio está en su propia carpeta e incluye, junto al código, un fichero de texto con varias ejecuciones de ejemplo para ilustrar el comportamiento concurrente.

## Estructura del repositorio

```text
.
├── exercici1-Santa Claus/
│   ├── PapaNoelDefinitivo.java
│   └── 3 execucions.txt
├── exercici2-REFRESCS/
│   ├── def_monitor.ads
│   ├── def_monitor.adb
│   ├── simulacio_maquinarefrescs.adb
│   └── 3 EXECUCIONS.txt
├── exercici3-Estanquer/
│   ├── delator.go
│   ├── estanquer.go
│   ├── fumadorTabac.go
│   ├── fumadorMistos.go
│   └── EXECUCIO EXEMPLE.txt
└── README.md
```

## Ejercicio 1 - Santa Claus (Java, semáforos)

Implementación en **Java** del problema de *Santa Claus*, con **9 renos** y **6 elfos** usando exclusivamente **semáforos** (`java.util.concurrent.Semaphore`).

Reglas del problema:

- El **Pare Noel** (Santa) duerme hasta que ocurre una de estas dos cosas:
  - todos los **renos** han vuelto de pastar (9 en total), o
  - **3 elfos** tienen dudas al mismo tiempo.
- Los elfos trabajan por su cuenta construyendo juguetes; cuando tienen dudas, acuden a una "sala de espera" común. Cuando hay 3 esperando, despiertan a Santa.
- Los renos pastan y, cuando han vuelto todos, despiertan a Santa para partir con el trineo.
- La simulación termina cuando Santa ha enganchado a los renos, ha cargado las juguetes y se marcha.

Semáforos usados:

| Semáforo  | Función |
|-----------|---------|
| `santaSem` | Despierta a Santa cuando 3 elfos o los 9 renos lo requieren |
| `renoSem`  | Se libera desde Santa cuando los renos deben engancharse al trineo |
| `elfTex`   | Mutex de la "sala de espera" de los elfos (limita a 3 simultáneos) |
| `mutex`    | Protección general de las variables compartidas |

## Ejercicio 2 - Máquina de refrescos (Ada, monitores)

Implementación en **Ada** de una máquina de refrescos concurrente mediante un **objeto protegido** (`protected type`), que es el mecanismo del lenguaje equivalente a un **monitor**.

Modelo:

- La máquina tiene una **capacidad de 10 refrescos**.
- Hay varios **clientes**, cada uno con un número aleatorio de consumiciones, que van cogiendo refrescos uno a uno.
- Hay varios **reposadores** que, cuando detectan que la máquina no está llena, la rellenan hasta la capacidad máxima.
- La simulación termina cuando no quedan clientes activos; entonces los reposadores se retiran.

Archivos:

- `def_monitor.ads` - especificación del paquete (`protected type`).
- `def_monitor.adb` - implementación del `protected body`.
- `simulacio_maquinarefrescs.adb` - programa principal que crea las tareas.

Ejemplo de ejecución: `3 EXECUCIONS.txt` (incluye casos con 0, 2 y 4 clientes).

## Ejercicio 3 - El estanco ilegal (Go, RabbitMQ)

Implementación en **Go** de un sistema de **paso de mensajes** usando **RabbitMQ** (protocolo AMQP) como bus de comunicación. El sistema modela el problema del **estanquero** con un añadido: un **delator** que avisa cuando llega la policía.

Componentes:

- **Estanquero** (`estanquer.go`): va colocando *tabaco* y *mistos* sobre la mesa, alternando según las peticiones. Cuando recibe la alerta del delator, vacía las colas y se marcha.
- **Fumadores de tabaco** (`fumadorTabac.go`): tienen mistos pero no tabaco. Piden tabaco continuamente, reciben la entrega y fuman.
- **Fumadores de mistos** (`fumadorMistos.go`): tienen tabaco pero no mistos (cerillas). Análogo al anterior.
- **Delator** (`delator.go`): tras un tiempo, publica un mensaje `"ALERTA! Que ve la policia"` en un *exchange* de tipo **fanout**.

Colas e intercambios usados:

| Recurso | Tipo | Uso |
|---|---|---|
| `demanar_tabac` | cola | Peticiones de tabaco. |
| `demanar_mistos` | cola | Peticiones de mistos. |
| `donar_tabac` | cola | Entregas de tabaco a los fumadores. |
| `donar_mistos` | cola | Entregas de mistos a los fumadores. |
| `delator` | exchange *fanout* | Difusión del aviso de la policía a todos los procesos suscritos. |

Cada proceso abre una **cola anónima** y la vincula al *exchange* `delator` para recibir la alerta. La parada se propaga con un `chan bool` interno (`senyalAturada`).

Archivos:

- `estanquer.go` - proceso estanquero
- `fumadorTabac.go` - fumador que necesita tabaco
- `fumadorMistos.go` - fumador que necesita mistos
- `delator.go` - informante que dispara la alerta