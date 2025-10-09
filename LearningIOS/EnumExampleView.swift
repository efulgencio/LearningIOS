import SwiftUI

// PASO 1: DOCUMENTACIÓN - ¿QUÉ SON LOS ENUMS?
// Una enumeración define un tipo común para un grupo de valores relacionados.
// En Swift, los enums son de "primera clase", lo que significa que pueden tener:
// - Valores Brutos (Raw Values): Valores pre-poblados de un tipo específico (String, Int, etc.).
// - Valores Asociados (Associated Values): Permiten adjuntar datos personalizados a cada caso del enum.
// - Propiedades Computadas y Métodos: Pueden tener su propia lógica y comportamiento.

// --- EJEMPLO 1: ENUM BÁSICO CON VALOR BRUTO (RAW VALUE) ---
// Cada caso tiene un valor de tipo String asociado implícita o explícitamente.
enum FormatoDescarga: String {
    case video = "Video MP4"
    case audio = "Audio MP3"
    case imagen = "Imagen JPG"
}

// --- EJEMPLO 2: ENUM CON VALORES ASOCIADOS ---
// Este es el superpoder de los enums de Swift. Cada caso puede llevar consigo
// datos diferentes y personalizados.
enum EstadoDescarga {
    case preparando
    case descargando(progreso: Double) // Lleva un valor 'Double' para el progreso.
    case completado(archivo: String)   // Lleva un 'String' con el nombre del archivo.
    case fallido(error: String)        // Lleva un 'String' con el mensaje de error.
    
    // PASO 3: PROPIEDADES COMPUTADAS EN UN ENUM
    // Podemos añadir lógica a nuestro enum para que se comporte de forma inteligente.
    
    // Devuelve un color dependiendo del estado actual.
    var colorAsociado: Color {
        switch self {
        case .preparando:
            return .gray
        case .descargando:
            return .blue
        case .completado:
            return .green
        case .fallido:
            return .red
        }
    }
    
    // Devuelve un mensaje para mostrar en la UI.
    var mensajeDeEstado: String {
        switch self {
        case .preparando:
            return "Listo para iniciar..."
        case .descargando(let progreso):
            // Usamos 'let' para extraer el valor asociado.
            return "Descargando... \(Int(progreso * 100))%"
        case .completado(let archivo):
            return "¡Éxito! Archivo guardado como '\(archivo)'."
        case .fallido(let error):
            return "Error: \(error)"
        }
    }
}

struct EnumExampleView: View {
    // PASO 4: USAR EL ENUM COMO ESTADO DE LA VISTA
    @State private var estadoActual = EstadoDescarga.preparando
    @State private var formatoSeleccionado = FormatoDescarga.video

    func iniciarSimulacionDescarga() {
        // Reiniciamos el estado
        estadoActual = .descargando(progreso: 0.0)
        
        // Usamos un Timer para simular el progreso de la descarga
        Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { timer in
            // Extraemos el progreso actual si el estado es 'descargando'
            guard case .descargando(let progresoActual) = estadoActual else {
                timer.invalidate()
                return
            }
            
            if progresoActual < 1.0 {
                // Actualizamos el estado con el nuevo progreso
                estadoActual = .descargando(progreso: progresoActual + 0.2)
            } else {
                timer.invalidate()
                // Simulamos un resultado final aleatorio
                if Bool.random() {
                    // Usamos el rawValue del enum de formato
                    estadoActual = .completado(archivo: "mi_archivo.\(formatoSeleccionado.rawValue.split(separator: " ").last!.lowercased())")
                } else {
                    estadoActual = .fallido(error: "Conexión perdida.")
                }
            }
        }
    }

    var body: some View {
        VStack(spacing: 20) {
            Text("Enums en Swift")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Usamos un enum `EstadoDescarga` con valores asociados para gestionar el estado de una simulación de descarga.")
                .font(.body)
                .multilineTextAlignment(.center)

            Divider()
            
            // Vista que cambia según el estado del enum
            VStack {
                // Usamos la propiedad computada 'mensajeDeEstado'
                Text(estadoActual.mensajeDeEstado)
                    .font(.headline)
                
                // Mostramos una barra de progreso si estamos descargando
                if case .descargando(let progreso) = estadoActual {
                    ProgressView(value: progreso)
                        .padding(.horizontal)
                }
            }
            .padding()
            .frame(maxWidth: .infinity)
            // Usamos la propiedad computada 'colorAsociado'
            .background(estadoActual.colorAsociado.opacity(0.2))
            .cornerRadius(10)
            
            Button("Iniciar Descarga") {
                iniciarSimulacionDescarga()
            }
            .font(.headline)
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.accentColor)
            .foregroundColor(.white)
            .cornerRadius(10)
            
            Spacer()
        }
        .padding()
        .navigationTitle("Ejemplo de Enums")
    }
}

#Preview {
    NavigationView {
        EnumExampleView()
    }
}
