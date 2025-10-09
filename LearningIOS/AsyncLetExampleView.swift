import SwiftUI

// PASO 1: DOCUMENTACIÓN - ¿QUÉ ES ASYNC LET?
// 'async let' es una sintaxis que nos permite declarar una variable cuyo valor se
// computará de forma asíncrona. Es una forma de iniciar una o más tareas en paralelo
// y continuar con la ejecución del código mientras esas tareas se completan en segundo plano.
//
// El flujo es:
// 1. Usas 'async let nombre = funcionAsincrona()' para iniciar la tarea. El código no se detiene aquí.
// 2. Puedes iniciar varias tareas de esta manera, y todas se ejecutarán concurrentemente.
// 3. Más tarde, cuando necesites el resultado, usas 'await nombre'. Si la tarea aún no ha
//    terminado, la ejecución se pausará en este punto hasta que el resultado esté disponible.

struct AsyncLetExampleView: View {
    @State private var finalMessage: String = "Pulsa el botón para iniciar las tareas."
    @State private var isLoading: Bool = false

    // PASO 2: CREAR LAS FUNCIONES ASÍNCRONAS
    // Simulamos la obtención de dos datos diferentes. Cada uno con su propio retardo.
    func fetchWeather() async -> String {
        try? await Task.sleep(nanoseconds: 2 * 1_000_000_000)
        return "☀️ Soleado"
    }
    
    func fetchUsername() async -> String {
        try? await Task.sleep(nanoseconds: 3 * 1_000_000_000)
        return "Ana"
    }
    
    // PASO 3: ORQUESTAR LAS TAREAS CON ASYNC LET
    func fetchWeatherAndUsername() async {
        isLoading = true
        finalMessage = ""
        
        let startTime = Date()
        
        // INICIO DE TAREAS EN PARALELO
        // Al usar 'async let', ambas funciones (fetchWeather y fetchUsername)
        // se inician INMEDIATAMENTE y se ejecutan en paralelo.
        // El programa no se detiene a esperar que terminen.
        async let weather = fetchWeather()
        async let username = fetchUsername()
        
        // Mientras las tareas de arriba se ejecutan, podríamos hacer otro trabajo aquí.
        print("Tareas iniciadas, esperando resultados...")
        
        // ESPERA Y COMBINACIÓN DE RESULTADOS
        // Ahora, cuando necesitamos los valores, usamos 'await'.
        // Swift esperará aquí hasta que AMBAS tareas 'weather' y 'username' hayan finalizado.
        // El tiempo total de espera será el de la tarea más larga (3 segundos), no la suma (5 segundos).
        let combinedMessage = await "Hola, \(username). El tiempo hoy es \(weather)."
        
        let duration = Date().timeIntervalSince(startTime)
        
        // PASO 4: ACTUALIZAR LA UI
        isLoading = false
        finalMessage = "\(combinedMessage)\n(Duración total: \(String(format: "%.2f", duration)) segundos)"
    }

    var body: some View {
        VStack(spacing: 20) {
            Text("Async Let (Moderno)")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Lanzamos 2 tareas en paralelo (una de 2s y otra de 3s). El tiempo total de espera será el de la más larga, no la suma de ambas.")
                .font(.body)
                .multilineTextAlignment(.center)

            Divider() 
            
            if isLoading {
                ProgressView()
                Text("Obteniendo datos...")
            } else {
                Text(finalMessage)
                    .font(.headline)
                    .multilineTextAlignment(.center)
            }
            
            Button("Obtener Datos") {
                Task {
                    await fetchWeatherAndUsername()
                }
            }
            .font(.headline)
            .padding()
            .background(Color.accentColor)
            .foregroundColor(.white)
            .cornerRadius(10)
            .disabled(isLoading)
            
            Spacer()
        }
        .padding()
        .navigationTitle("Ejemplo de Async Let")
    }
}

#Preview {
    NavigationView {
        AsyncLetExampleView()
    }
}
