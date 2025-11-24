# 💰 Juego de los Tesoros MIPS

Un juego de mesa de simulación para dos jugadores (Humano vs. CPU) implementado completamente en **Lenguaje Ensamblador MIPS** y diseñado para ser ejecutado en el simulador **MARS 4.5+**.

El objetivo es avanzar en un tablero lineal recolectando dinero y tesoros. El juego finaliza si un jugador encuentra **3 tesoros** o si **ambos llegan al final del tablero** (en cuyo caso, gana quien tenga más dinero acumulado, llevándose el dinero del perdedor).

---

## 🛠️ Requisitos

Para poder ejecutar este proyecto, necesitas:

* **Simulador MARS (MIPS Assembler and Runtime Simulator):** Este programa es esencial, ya que proporciona el entorno de ejecución (el procesador MIPS simulado) y la consola I/O necesaria para interactuar con el juego.
* **Java Runtime Environment (JRE):** MARS es una aplicación basada en Java, por lo que debes tener Java instalado en tu sistema.

---

## 🚀 Uso e Instrucciones

Sigue estos pasos para cargar y ejecutar el juego en el simulador MARS.

### 1. Cargar el Código

1.  Abre el simulador **MARS**.
2.  Ve a `File` > `Open...` y selecciona el archivo `Proyecto.asm`.

### 2. Ensamblar

1.  Haz clic en el botón **Ensamblar** (el icono de la llave inglesa 🔧).
2.  Asegúrate de que el mensaje en la consola sea **"Assembly successful"**.

### 3. Ejecutar el Juego

1.  Haz clic en el botón **Ejecutar** (el icono del triángulo verde ▶️).
2.  La pestaña **Run I/O (Consola)** se activará automáticamente en la parte inferior.

#### Interacción en la Consola

* **Inicio:** El juego te pedirá que ingreses el tamaño del tablero (entre 20 y 120).
* **Turnos:** En tu turno, se te pedirá que ingreses un número de movimiento (de 1 a 6, simulando un dado).
* **Fin:** El juego terminará automáticamente bajo las condiciones de victoria: 3 tesoros o llegar al final de la pista.

---

## 📝 Reglas del Juego

| Característica | Detalle |
| :--- | :--- |
| **Tablero** | Lineal, tamaño configurable (20 a 120 casillas). |
| **Casillas** | Contienen Dinero (valor $10-100$) o Tesoros (30% del tablero). |
| **Movimiento** | Se simula el lanzamiento de un dado (valor $1-6$) en cada turno. |
| **Victoria Inmediata** | El primer jugador que acumule **3 tesoros** gana inmediatamente. |
| **Victoria por Final** | Si ambos jugadores llegan al final del tablero, gana el jugador con **más dinero**. |
| **Transferencia** | El ganador por dinero se lleva todo el dinero del perdedor. |

---

## 🤝 Contribuciones

Si encuentras errores o tienes sugerencias para mejorar la lógica del juego o la implementación de MIPS, ¡las contribuciones son bienvenidas!

1.  Haz un *Fork* del repositorio.
2.  Crea una rama (`git checkout -b feature/nueva-regla`).
3.  Haz tus cambios y haz *commit* (`git commit -m 'feat: implementa desempate por tesoro'`).
4.  Empuja al *branch* (`git push origin feature/nueva-regla`).
5.  Abre un *Pull Request*.

---

## 🧑‍💻 Autoras: 
Arianna Feijoo y Fiorella Quijano
