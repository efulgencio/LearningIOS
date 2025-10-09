import SwiftUI

// PASO 1: DOCUMENTACIÓN - ¿QUÉ SON ASYNC/AWAIT?
// Async (asíncrono) y Await (esperar) son características de Swift que simplifican la escritura de código asíncrono.
// El código asíncrono es aquel que no se ejecuta de inmediato, como una descarga de red,
// una lectura de un archivo grande o un cálculo complejo.
//
// - 'async': Se añade a una función para indicar que puede realizar un trabajo asíncrono.
//   Esto permite que la función "pause" su ejecución y la reanude más tarde sin bloquear el hilo principal.
// - 'await': Se usa para llamar a una función 'async'. Le dice al sistema: "pausa la ejecución aquí
//   hasta que la función asíncrona termine y devuelva un resultado". Mientras espera, el hilo
//   principal queda libre para que la UI siga respondiendo.

// PASO 2: CREACIÓN DE UNA FUNCIÓN ASÍNCRONA
// Simularemos la descarga de un mensaje desde un servidor.
// La función se marca con 'async' y 'throws' (porque la "red" podría fallar).
// Devuelve un String una vez que la tarea se completa.
func descargarMensajeDelServidor() async throws -> String {
    // Simulamos un retraso de red de 2 segundos.
    // Task.sleep necesita ser "esperado" (awaited) porque es una operación asíncrona.
    // El argumento está en nanosegundos, por eso multiplicamos por 1_000_000_000.
    try await Task.sleep(nanoseconds: 2 * 1_000_000_000)
    
    // Simulamos una posible respuesta exitosa o un error.
    // En un caso real, aquí iría el código de red (URLSession, etc.).
    let tuvoExito = Bool.random()
    
    if tuvoExito {
        return "¡Hola desde el servidor! 👋"
    } else {
        // Creamos un error personalizado para simular un fallo de red.
        enum NetworkError: Error {
            case falloDeConexion
        }
        throw NetworkError.falloDeConexion
    }
}

struct AsyncAwaitExampleView: View {
    // PASO 3: GESTIÓN DEL ESTADO EN LA VISTA
    // Usamos propiedades con @State para que la vista se actualice automáticamente
    // cuando sus valores cambien.
    @State private var mensaje: String = "Pulsa el botón para descargar el mensaje."
    @State private var estaCargando: Bool = false

    var body: some View {
        VStack(spacing: 20) {
            Text("Async / Await en Swift")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Simulamos una llamada de red que tarda 2 segundos en responder. La UI permanece activa mientras se espera la respuesta.")
                .font(.body)
                .multilineTextAlignment(.center)

            Divider()
            
            // Mostramos un indicador de progreso si estamos cargando.
            if estaCargando {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle())
                Text("Descargando...")
            } else {
                // Mostramos el mensaje descargado.
                Text(mensaje)
                    .font(.title2)
                    .padding()
                    .background(Color.blue.opacity(0.2))
                    .cornerRadius(8)
                    .multilineTextAlignment(.center)
            }

            // PASO 4: LLAMADA A LA FUNCIÓN ASÍNCRONA
            Button("Descargar Mensaje") {
                // Creamos una 'Task' para ejecutar nuestro código asíncrono.
                // Las vistas de SwiftUI no son un contexto 'async' por defecto,
                // por lo que necesitamos envolver la llamada en una Task.
                Task {
                    // Actualizamos la UI para mostrar el estado de carga.
                    estaCargando = true
                    
                    // Usamos un bloque do-catch para manejar posibles errores.
                    do {
                        // Usamos 'await' para esperar el resultado de la función asíncrona.
                        // La ejecución se pausa aquí hasta que 'descargarMensajeDelServidor' termina.
                        let mensajeDescargado = try await descargarMensajeDelServidor()
                        self.mensaje = mensajeDescargado
                    } catch {
                        // Si la función lanza un error, lo capturamos aquí.
                        self.mensaje = "Error: No se pudo conectar al servidor."
                    }
                    
                    // Una vez terminado (con éxito o error), ocultamos el indicador de carga.
                    estaCargando = false
                }
            }
            .font(.headline)
            .padding()
            .background(Color.accentColor)
            .foregroundColor(.white)
            .cornerRadius(10)
            // Deshabilitamos el botón mientras se está realizando una descarga.
            .disabled(estaCargando)
            
            Spacer()
        }
        .padding()
        .navigationTitle("Ejemplo de Async/Await")
    }
}

#Preview {
    NavigationView {
        AsyncAwaitExampleView()
    }
}
