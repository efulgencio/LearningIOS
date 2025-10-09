import SwiftUI

// PASO 1: DOCUMENTACIÓN - ¿QUÉ SON TASK Y TASKGROUP?
// 'Task' es la unidad fundamental de trabajo en el nuevo modelo de concurrencia de Swift.
// Representa una tarea que se puede ejecutar de forma asíncrona.
//
// 'TaskGroup' nos permite crear un grupo dinámico de tareas que se ejecutan en paralelo.
// Es ideal cuando no sabemos de antemano cuántas tareas necesitamos ejecutar.
// El grupo se encarga de esperar a que todas las tareas que le hemos añadido finalicen.
// Es una forma estructurada y segura de manejar la concurrencia paralela.

struct TaskGroupExampleView: View {
    @State private var apiResponse: String = "Pulsa el botón para obtener los datos."
    @State private var isLoading: Bool = false

    // PASO 2: CREAR FUNCIONES ASÍNCRONAS INDIVIDUALES
    // Simulamos la obtención de diferentes piezas de datos desde una API.
    // Cada función tiene un retardo diferente.
    func fetchUsername() async -> String {
        try? await Task.sleep(nanoseconds: 1 * 1_000_000_000)
        return "Usuario: SwiftLearner"
    }
    
    func fetchUserScore() async -> String {
        try? await Task.sleep(nanoseconds: 2 * 1_000_000_000)
        return "Puntuación: 1000"
    }
    
    func fetchUserFriends() async -> String {
        try? await Task.sleep(nanoseconds: 3 * 1_000_000_000)
        return "Amigos: 42"
    }
    
    // PASO 3: ORQUESTAR LAS TAREAS CON UN TASKGROUP
    func fetchAllUserData() async {
        isLoading = true
        apiResponse = ""
        
        // 'withTaskGroup' crea un ámbito para ejecutar tareas en paralelo.
        // 'of: String.self' especifica que cada tarea del grupo devolverá un String.
        let finalMessage = await withTaskGroup(of: String.self, returning: String.self) {
            group in
            
            // PASO 4: AÑADIR TAREAS AL GRUPO
            // 'group.addTask' inicia una nueva tarea en paralelo dentro del grupo.
            // El código dentro del closure se ejecuta inmediatamente en un hilo secundario.
            group.addTask { await fetchUsername() }
            group.addTask { await fetchUserScore() }
            group.addTask { await fetchUserFriends() }
            
            // PASO 5: RECOGER LOS RESULTADOS
            // Podemos iterar sobre el grupo con 'for await'.
            // Esto espera a que cada tarea finalice y nos da su resultado,
            // sin un orden garantizado (será en el orden en que terminen).
            var collectedResults: [String] = []
            for await result in group {
                collectedResults.append(result)
            }
            
            // El valor que retornamos aquí será el resultado final de 'withTaskGroup'.
            return "Datos recibidos:\n" + collectedResults.joined(separator: "\n")
        }
        
        // PASO 6: ACTUALIZAR LA UI
        // Una vez que el TaskGroup ha finalizado y tenemos el mensaje, actualizamos la UI.
        isLoading = false
        apiResponse = finalMessage
    }

    var body: some View {
        VStack(spacing: 20) {
            Text("TaskGroup (Moderno)")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Lanzamos 3 tareas en paralelo para obtener datos. El grupo espera a que todas terminen y luego combina los resultados.")
                .font(.body)
                .multilineTextAlignment(.center)

            Divider() 
            
            if isLoading {
                ProgressView()
                Text("Obteniendo datos...")
            } else {
                Text(apiResponse)
                    .font(.headline)
                    .multilineTextAlignment(.center)
            }
            
            Button("Obtener Datos del Usuario") {
                // Creamos una Task para iniciar el proceso asíncrono.
                Task {
                    await fetchAllUserData()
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
        .navigationTitle("Ejemplo de TaskGroup")
    }
}

#Preview {
    NavigationView {
        TaskGroupExampleView()
    }
}
