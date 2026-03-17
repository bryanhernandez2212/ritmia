# Documento de Requisitos del Producto (PRD)

## 1. Visión y Resumen del Producto
Crear una aplicación móvil innovadora, interactiva y divertida para aprender a tocar instrumentos musicales. Inspirada en la metodología de retención y gamificación de "Duolingo", la app utilizará reconocimiento de audio en tiempo real y componentes de inteligencia artificial para guiar al usuario desde sus primeros acordes hasta el dominio del instrumento. Además, integrará una comunidad activa y un marketplace geolocalizado enfocado exclusivamente en la música.

**Nombre de la Aplicación:** *Ritmia.*

## 2. Público Objetivo
*   **Principiantes:** Personas sin conocimiento previo que buscan una forma amigable y guiada de aprender a tocar desde cero.
*   **Intermedios/Avanzados:** Músicos que buscan perfeccionar su técnica, aprender nuevos instrumentos o expandir su repertorio.
*   **Vendedores/Compradores de Música:** Usuarios interesados en adquirir o vender instrumentos y accesorios a nivel local.

## 3. Instrumentos Soportados (Lanzamiento Inicial)
*   Guitarra acústica/clásica
*   Acordeón
*   Bajo eléctrico
*   Ukelele
*   Guitarra eléctrica

## 4. Características Principales (Core Features)

### 4.1. Sistema de Aprendizaje Gamificado (Estilo Duolingo)
*   **Rutas de nivel:** Cursos divididos estructuralmente en niveles (Principiante, Intermedio, Avanzado).
*   **Recompensas y Retención:** Sistema de puntajes, rachas diarias, insignias y animaciones de celebración al completar lecciones.
*   **Mascota interactiva:** Un personaje animado (mascota) que guiará al usuario, dará consejos, motivación y retroalimentación durante las lecciones.

### 4.2. Reconocimiento y Validación de Audio (IA Integrada)
*   **Escucha activa:** La aplicación reproducirá el sonido del acorde o nota correcta. Luego, solicitará acceso al micrófono del dispositivo.
*   **Feedback en tiempo real:** Cuando el usuario toque su instrumento, la app procesará el audio entrante y le indicará visualmente si el acorde o nota son correctos o si debe afinar/corregir su postura.
*   **Reconocimiento de Emociones y Tolerancia a la Frustración:** Mediante el análisis de los intentos fallidos, el ritmo y (opcionalmente) patrones de voz, la IA detectará si el usuario se está frustrando. La mascota interactiva intervendrá para ofrecer palabras de aliento, sugerir una pausa, o cambiar temporalmente el ejercicio a uno más sencillo para recuperar la confianza.

### 4.3. Comunidad y Soporte
*   **Foros por secciones:** Espacios divididos por instrumento o dificultad donde los usuarios pueden interactuar, subir videos de sus dudas y recibir consejos de otros estudiantes o maestros de la comunidad.

### 4.4. Marketplace Musical Interactivo
*   **Compra y venta:** Sección exclusiva para publicar y buscar artículos musicales (instrumentos, accesorios, refacciones).
*   **Chat nativo:** Los usuarios deben poder enviarse mensajes directos dentro del marketplace de la app para negociar sin exponer sus datos personales.

### 4.5. Suscripción Premium (Monetización)
*   **Tutor con IA:** Análisis personalizado del progreso del usuario y creación de rutinas de práctica a medida generadas por Inteligencia Artificial.
*   **Certificación:** Al concluir los módulos avanzados, el usuario podrá obtener un diploma/certificado digital oficializado por la plataforma.
*   *Posibles ventajas adicionales:* Cero anuncios, acceso a masterclasses exclusivas, respuestas de IA ilimitadas.

### 4.6. Herramientas Integradas
*   **Afinador Inteligente:** Herramienta visual de alta precisión disponible en todo momento.
*   **Generador de Pistas de Acompañamiento (Backing Tracks IA):** Un sistema que genera ritmos (batería, bajo) que se adaptan automáticamente a la velocidad y estilo con el que el usuario está tocando, brindando la sensación de tocar con una banda real.
*   **Metrónomo:** Módulo de metrónomo siempre disponible para que el usuario pueda configurarlo a la velocidad de su práctica sin salir de la app.
*   **Geolocalización:**
    *   Filtrar artículos del marketplace por cercanía.
    *   Mapa interactivo que muestre tiendas de música cercanas físicas, locales de reparación y recomendaciones relacionadas al entorno del usuario.

## 5. Diseño y Experiencia de Usuario (UI/UX)
*   **Identidad Visual:** Paleta de colores llamativos, vibrantes y modernos que inviten a la diversión y creatividad (ej. combinaciones con naranja, morado, azul eléctrico).
*   **La Mascota Principal:** Un pequeño y carismático Mono llamado **Bap**. Tendrá animaciones muy ricas (ej. saltar al acertar, taparse las ojeras si el usuario se frustra, o tocar una guitarra invisible). Servirá de guía emocional y técnica durante todo el aprendizaje.
*   **Estructura Visual de Niveles ("El Recorrido del Concierto"):**
    *   La navegación de las lecciones será un camino temático progresivo.
    *   *Nivel Principiante:* El usuario avanza a lo largo del mapa dibujado como una "Habitación" o "Garage".
    *   *Nivel Intermedio:* El mapa evoluciona hacia un "Bar Local" o un estudio pequeño.
    *   *Nivel Avanzado:* Se convierte en un "Estadio" o festival lleno de luces de neón.
*   **Animaciones Clave:** Efectos "Jelly" (rebote) en los botones interactivos, explosiones de confeti musical al pasar las pruebas y palpitaciones visuales sincronizadas con el metrónomo integrado.
*   **Interfaz general:** Muy intuitiva y visual, con botones grandes y redondeados, tipografías legibles.
*   **Modo Oscuro/Claro:** Soporte para ambos temas para no fatigar la vista podczas las sesiones de práctica.

## 6. Stack Tecnológico Sugerido

### 6.1. Frontend (Aplicación Móvil)
*   **Framework:** Flutter (Dart)

### 6.2. Backend (Servidor y Lógica)
*   **Lenguaje / Entorno:** Python (FastAPI) y opcionalmente Node.js

### 6.3. Base de Datos y BaaS
*   **Servicio Principal:** Supabase (PostgreSQL)

### 6.4. Inteligencia Artificial y Procesamiento de Audio
*   **Procesamiento Local:** Bibliotecas nativas de Flutter o Kotlin/Swift vía Method Channels
*   **Procesamiento en Nube:** PyTorch, TensorFlow o APIs en la nube (OpenAI, Google Cloud) para modelos pesados

## 7. Siguientes Pasos (Roadmap sugerido)
1.  **Definir el nombre y el diseño de la mascota.**
2.  **Mapeo de UI (Wireframes):** Crear los bocetos de las pantallas principales (Home de aprendizaje, Reproductor de audio/micrófono, Marketplace).
3.  **Prototipo del motor de audio:** Realizar una Prueba de Concepto (PoC) del algoritmo de detección de notas y acordes a través del micrófono usando Flutter.
4.  **Historias de Usuario:** Redactar casos de uso específicos para tenerlo listo para el desarrollo.


fbxcGd5ndrStdX8u