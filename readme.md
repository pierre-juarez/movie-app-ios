# MovieApp 🎬

Aplicación iOS de películas desarrollada con **SwiftUI** para aprender los patrones de arquitectura modernos en el desarrollo iOS.

---

## 📱 Capturas de Pantalla

_Próximamente_

---

## 🏗️ Arquitectura

Este proyecto implementa tres patrones fundamentales:

### 1. MVVM (Model-View-ViewModel)

Separa la lógica de negocio de la interfaz de usuario.

```
Model      →  Datos puros (Movie, MovieResponse)
View       →  UI declarativa (SwiftUI Views)
ViewModel  →  Lógica y estado (@Published properties)
```

**Flujo de datos:**

```
┌─────────┐    observa    ┌───────────┐    llama    ┌─────────┐
│  View   │ ◄──────────── │ ViewModel │ ──────────► │ Service │
└─────────┘               └───────────┘             └─────────┘
     │                          ▲                        │
     │      acciones            │       datos            │
     └──────────────────────────┴────────────────────────┘
```

**Ejemplo:**

```swift
// View observa el ViewModel
struct MovieListView: View {
    @StateObject private var viewModel = MovieListViewModel()

    var body: some View {
        ForEach(viewModel.filteredMovies) { movie in
            MovieRowView(movie: movie)
        }
        .onAppear {
            viewModel.loadMovies()
        }
    }
}

// ViewModel expone datos reactivos
class MovieListViewModel: ObservableObject {
    @Published var movies: [Movie] = []
    @Published var isLoading = false

    func loadMovies() {
        // Lógica de negocio
    }
}
```

---

### 2. Combine Framework

Framework de programación reactiva de Apple para manejar eventos asíncronos.

**Conceptos utilizados:**

| Concepto              | Uso en el proyecto                 |
| --------------------- | ---------------------------------- |
| `@Published`          | Notificar cambios a la View        |
| `sink`                | Suscribirse a Publishers           |
| `store(in:)`          | Gestionar memoria de suscripciones |
| `debounce`            | Esperar antes de buscar            |
| `removeDuplicates`    | Evitar búsquedas repetidas         |
| `CurrentValueSubject` | Estado compartido (Favoritos)      |
| `PassthroughSubject`  | Eventos sin valor inicial          |
| `AnyPublisher`        | Tipo genérico de Publisher         |

**Ejemplo - Networking reactivo:**

```swift
func fetchPopularMovies() -> AnyPublisher<[Movie], NetworkError> {
    return URLSession.shared.dataTaskPublisher(for: url)
        .map(\.data)
        .decode(type: MovieResponse.self, decoder: JSONDecoder())
        .map(\.results)
        .receive(on: DispatchQueue.main)
        .eraseToAnyPublisher()
}
```

**Ejemplo - Búsqueda con debounce:**

```swift
$searchText
    .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
    .removeDuplicates()
    .sink { [weak self] query in
        self?.filterMovies(query: query)
    }
    .store(in: &cancellables)
```

---

### 3. Coordinator Pattern

Centraliza la navegación de la aplicación, desacoplando las Views entre sí.

**Estructura:**

```swift
// Define todas las rutas posibles
enum Route: Hashable {
    case movieList
    case movieDetail(Movie)
    case favorites
    case search
}

// Router maneja la navegación
class AppRouter: ObservableObject {
    @Published var navigationPath = NavigationPath()

    func showMovieDetail(_ movie: Movie) {
        navigationPath.append(.movieDetail(movie))
    }

    func goBack() {
        navigationPath.removeLast()
    }
}
```

**Beneficios:**

- Views no se conocen entre sí
- Navegación centralizada y fácil de modificar
- Flujo de navegación claro y testeable

---

## 📁 Estructura del Proyecto

```
📁 MovieApp
├── 📁 App
│   └── MovieAppApp.swift
├── 📁 Coordinators
│   ├── AppRouter.swift
│   └── CoordinatorView.swift
├── 📁 Models
│   ├── Movie.swift
│   └── MovieResponse.swift
├── 📁 Services
│   ├── MovieService.swift
│   ├── FavoritesService.swift
│   └── NetworkError.swift
├── 📁 ViewModels
│   ├── MovieListViewModel.swift
│   ├── MovieDetailViewModel.swift
│   └── FavoritesViewModel.swift
├── 📁 Views
│   ├── 📁 Components
│   │   ├── MovieRowView.swift
│   │   └── ErrorView.swift
│   ├── 📁 MovieList
│   │   └── MovieListView.swift
│   ├── 📁 MovieDetail
│   │   └── MovieDetailView.swift
│   └── 📁 Favorites
│       └── FavoritesView.swift
└── 📁 Utilities
    └── Constants.swift
```

---

## 🔧 Configuración

### API de Películas

El proyecto está diseñado para usar [The Movie Database (TMDB)](https://www.themoviedb.org/documentation/api).

**Configuración en `Constants.swift`:**

```swift
enum Constants {
    enum API {
        static let baseURL = "https://api.themoviedb.org/3"
        static let apiKey = "TU_API_KEY_AQUI"
        static let imageBaseURL = "https://image.tmdb.org/t/p/w500"
    }
}
```

---

## 🧪 Datos de Prueba (Mockoon)

Actualmente el proyecto utiliza **Mockoon** para simular las respuestas de la API durante el desarrollo.

### ¿Qué es Mockoon?

[Mockoon](https://mockoon.com/) es una herramienta gratuita para crear servidores mock de APIs REST de forma local.

### Configuración de Mockoon

1. **Descarga e instala** Mockoon desde https://mockoon.com/
2. **Importa** el archivo de configuración adjunto (ver sección de archivos)
3. **Inicia** el servidor mock
4. **Actualiza** `Constants.swift` con la URL local:

```swift
enum Constants {
    enum API {
        static let baseURL = "http://localhost:3000"  // Puerto de Mockoon
        static let apiKey = ""  // No necesario con mock
        static let imageBaseURL = "https://image.tmdb.org/t/p/w500"
    }
}
```

### Endpoints Mockeados

| Método | Endpoint               | Descripción                  |
| ------ | ---------------------- | ---------------------------- |
| GET    | `/movie/popular`       | Lista de películas populares |
| GET    | `/search/movie?query=` | Búsqueda de películas        |
| GET    | `/movie/:id`           | Detalle de película          |

### Archivos de Datos Temporales

📎 **Archivo JSON adjunto:** `mockoon-data.json`

Este archivo contiene los datos de prueba para Mockoon. Importarlo en Mockoon para tener datos de ejemplo funcionando.

---

## 🚀 Cómo Ejecutar

### Requisitos

- macOS 13.0+
- Xcode 15.0+
- iOS 17.0+ (dispositivo o simulador)

### Pasos

1. **Clona** el repositorio
2. **Abre** `MovieApp.xcodeproj` en Xcode
3. **Configura** tu API key en `Constants.swift` (o usa Mockoon)
4. **Selecciona** un simulador o dispositivo
5. **Ejecuta** con `Cmd + R`

### Usando Mockoon (Recomendado para desarrollo)

1. Inicia Mockoon con los datos importados
2. Actualiza `baseURL` a `http://localhost:3000`
3. Ejecuta la app

### Usando TMDB (Producción)

1. Obtén tu API Key en https://www.themoviedb.org/settings/api
2. Usa el **API Key (v3 auth)**, no el Access Token
3. Actualiza `Constants.swift` con tu key

---

## 📚 Conceptos Aprendidos

- [x] SwiftUI declarativo
- [x] MVVM con `@StateObject` y `@Published`
- [x] Combine para networking y reactividad
- [x] Coordinator pattern con `NavigationStack`
- [x] Async/Await con Combine publishers
- [x] Persistencia con UserDefaults
- [x] Manejo de errores tipado
- [x] Inyección de dependencias (protocolos)

---

## 🔜 Próximas Mejoras

- [ ] Paginación infinita
- [ ] Caché de imágenes
- [ ] Unit Tests
- [ ] UI Tests
- [ ] Dark Mode optimizado
- [ ] Filtros por género
- [ ] Animaciones y transiciones

---

## 📝 Notas

### Target Membership

Si aparece "Cannot find X in scope", verifica que el archivo tenga marcado el target en **File Inspector → Target Membership**.

## 📄 Licencia

Este proyecto está bajo la Licencia MIT. Consulta el archivo [LICENSE](LICENSE) para más detalles.

---

## 👨‍💻 Autor

Desarrollado con ♥️ por [Pierre Juarez](https://www.linkedin.com/in/pierre-juarez/) 😊

---

## 📞 Contacto

¿Tienes preguntas o sugerencias? ¡Contáctame!

- **LinkedIn**: [Pierre Juarez](https://www.linkedin.com/in/pierre-juarez/)
- **GitHub**: [@pierre-juarez](https://github.com/pierre-juarez)

---

## ⭐ ¿Te gustó el proyecto?

Si este proyecto te fue útil, no olvides darle una ⭐ en GitHub. ¡Tu apoyo motiva a seguir creando!
