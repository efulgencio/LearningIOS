import SwiftUI
import Combine

// PASO 1: DOCUMENTACIÓN - STRONG, WEAK Y CICLOS DE RETENCIÓN

// STRONG (fuerte):
// - Es el tipo de referencia por defecto.
// - Mientras una referencia 'strong' a un objeto de una clase exista, ese objeto NO será eliminado de la memoria.
// - Piensa en ello como "agarrar" firmemente un objeto.

// CICLO DE RETENCIÓN (RETAIN CYCLE):
// - Ocurre cuando dos objetos de clase se referencian mutuamente con referencias 'strong'.
// - Objeto A tiene una referencia 'strong' al Objeto B.
// - Objeto B tiene una referencia 'strong' al Objeto A.
// - Ambos se "agarran" mutuamente y nunca pueden ser liberados de la memoria, incluso si nada más en la app los está usando. Esto es una FUGA DE MEMORIA (MEMORY LEAK).
// - El caso más común es cuando una clase (self) es capturada fuertemente por un closure que es una propiedad de otra clase, a la que la primera clase también referencia.

// WEAK (débil):
// - Es una referencia que NO impide que un objeto sea eliminado de la memoria.
// - Si el objeto al que apunta es liberado, la referencia 'weak' se convierte automáticamente en 'nil'.
// - Por esta razón, las referencias 'weak' SIEMPRE deben ser de tipo Opcional (ej: `weak var delegate: MyDelegate?`).
// - Se usa para romper los ciclos de retención. Se declara en la lista de captura del closure: `[weak self]`.

// --- EL ESCENARIO ---
// 1. ViewModel tiene una referencia 'strong' a DataFetcher. (ViewModel -> DataFetcher)
// 2. DataFetcher tiene un closure, 'onDataFetched'.
// 3. El ViewModel asigna un bloque de código a 'onDataFetched'. Si ese bloque captura 'self' fuertemente,
//    se crea una referencia 'strong' desde el closure (que pertenece a DataFetcher) de vuelta al ViewModel.
//    (DataFetcher -> Closure -> ViewModel)
// 4. ¡CICLO CREADO! ViewModel -> DataFetcher -> ViewModel

// La clase "trabajador" que simula una operación asíncrona.
class DataFetcher {
    var onDataFetched: (() -> Void)?
    
    init() {
        print("✅ DataFetcher inicializado.")
    }
    
    func fetchData() {
        // Simula una tarea de red que completa después de 2 segundos.
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            // Cuando la tarea termina, llama al closure.
            self.onDataFetched?()
        }
    }
    
    // El 'deinit' es un método especial que se llama JUSTO ANTES de que un objeto sea liberado de la memoria.
    // Si vemos este mensaje, significa que no hay fuga de memoria para este objeto.
    deinit {
        print("🗑️ DataFetcher desinicializado. ¡Memoria liberada!")
    }
}

// El ViewModel para nuestra vista de detalle.
class StrongWeakViewModel: ObservableObject {
    @Published var message: String = "Cargando datos..."
    var fetcher: DataFetcher? = DataFetcher()
    
    init() {
        print("✅ ViewModel inicializado.")
    }
    
    // CASO 1: Captura FUERTE de 'self' (¡MAL!)
    func setupStrongCycle() {
        fetcher?.onDataFetched = {
            // Por defecto, 'self' aquí es capturado fuertemente.
            // Esto crea el ciclo de retención.
            self.message = "Datos cargados (con ciclo de retención)"
        }
        fetcher?.fetchData()
    }
    
    // CASO 2: Captura DÉBIL de 'self' (¡BIEN!)
    func setupWeakReference() {
        fetcher?.onDataFetched = { [weak self] in
            // Usamos [weak self] para capturar 'self' débilmente y romper el ciclo.
            // 'self' ahora es un opcional dentro de este closure.
            guard let self = self else {
                print("El ViewModel ya no existe. No se puede actualizar.")
                return
            }
            self.message = "Datos cargados (sin fuga de memoria)"
        }
        fetcher?.fetchData()
    }
    
    deinit {
        print("🗑️ ViewModel desinicializado. ¡Memoria liberada!")
    }
}

// La vista de detalle que usará el ViewModel.
struct DetailView: View {
    @StateObject var viewModel = StrongWeakViewModel()
    let useWeakReference: Bool
    
    var body: some View {
        Text(viewModel.message)
            .navigationTitle(useWeakReference ? "Ejemplo Weak" : "Ejemplo Strong")
            .onAppear {
                if useWeakReference {
                    viewModel.setupWeakReference()
                } else {
                    viewModel.setupStrongCycle()
                }
            }
    }
}

// La vista principal que nos permite elegir qué caso probar.
struct StrongWeakSelfExampleView: View {
    var body: some View {
        VStack(spacing: 20) {
            Text("Strong vs Weak `self`")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Este ejemplo demuestra cómo una captura `strong` de `self` en un closure puede causar una fuga de memoria.")
                .font(.body)
                .multilineTextAlignment(.center)
            
            Divider()
            
            VStack(alignment: .leading, spacing: 10) {
                Text("Instrucciones:")
                    .font(.headline)
                Text("1. Abre tu consola para ver los mensajes de 'init' y 'deinit'.")
                Text("2. Pulsa uno de los botones para navegar a la pantalla de detalle.")
                Text("3. Espera 2 segundos a que los 'datos' carguen.")
                Text("4. Vuelve atrás a esta pantalla.")
                Text("5. Observa la consola. Si ves 'desinicializado', ¡la memoria se liberó correctamente!")
            }
            .padding()
            .background(Color.gray.opacity(0.15))
            .cornerRadius(8)

            // NavigationLink para el caso MALO (strong)
            NavigationLink("Prueba con Ciclo de Retención (`strong self`)") {
                DetailView(useWeakReference: false)
            }
            .padding()
            .background(Color.red)
            .foregroundColor(.white)
            .cornerRadius(10)
            
            // NavigationLink para el caso BUENO (weak)
            NavigationLink("Prueba sin Fuga de Memoria (`[weak self]`)") {
                DetailView(useWeakReference: true)
            }
            .padding()
            .background(Color.green)
            .foregroundColor(.white)
            .cornerRadius(10)
            
            Spacer()
        }
        .padding()
        .navigationTitle("Gestión de Memoria")
    }
}

#Preview {
    NavigationView {
        StrongWeakSelfExampleView()
    }
}
