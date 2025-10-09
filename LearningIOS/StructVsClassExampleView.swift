import SwiftUI
import Combine

// PASO 1: DOCUMENTACIÓN - STRUCT vs CLASS

// STRUCT (TIPO POR VALOR - VALUE TYPE)
// - Cuando asignas o pasas una struct, se crea una COPIA COMPLETA e independiente.
// - Si modificas la copia, la original NO cambia.
// - Piensa en ello como una fotocopia de un documento. Si escribes en la fotocopia,
//   el documento original permanece intacto.
// - Son más seguras en entornos multihilo porque no hay riesgo de que dos hilos
//   modifiquen el mismo dato a la vez.
// - La mayoría de los tipos de datos de Swift son structs (Int, String, Array, Dictionary, SwiftUI Views).

// CLASS (TIPO POR REFERENCIA - REFERENCE TYPE)
// - Cuando asignas o pasas una class, se crea una REFERENCIA (un "puntero")
//   que apunta a la MISMA instancia en memoria.
// - Si modificas la copia (que en realidad es solo otra referencia), el objeto ORIGINAL SÍ cambia.
// - Piensa en ello como compartir un enlace a un documento de Google Docs.
//   Cualquiera que edite a través del enlace está modificando el mismo y único documento.
// - Se usan cuando necesitas una identidad única y compartida para un objeto.

// PASO 2: DEFINIR LOS TIPOS
// Definimos una struct para un jugador.
struct PlayerStruct {
    var name: String
    var score: Int
}

// Definimos una class para otro jugador, con las mismas propiedades.
// Debe conformar a 'ObservableObject' para que la UI pueda reaccionar a sus cambios.
class PlayerClass: ObservableObject {
    // @Published notifica a las vistas de SwiftUI cuando este valor cambia.
    @Published var name: String
    @Published var score: Int
    
    init(name: String, score: Int) {
        self.name = name
        self.score = score
    }
}

struct StructVsClassExampleView: View {
    // PASO 3: CREAR LAS INSTANCIAS ORIGINALES
    // Usamos @State para la struct, porque la propia struct cambiará (será reemplazada).
    @State private var structPlayer = PlayerStruct(name: "Ana (Struct)", score: 100)
    
    // Usamos @StateObject para la class, porque la instancia de la clase en sí no se reemplaza,
    // solo cambian sus propiedades internas.
    @StateObject private var classPlayer = PlayerClass(name: "Juan (Class)", score: 100)
    
    @State private var logMessage: String = "Pulsa el botón para ver la diferencia."

    func modifyScores() {
        // --- MODIFICANDO LA STRUCT ---
        // 1. Creamos una copia de la struct. 'copyOfStructPlayer' es una entidad completamente nueva.
        var copyOfStructPlayer = structPlayer
        
        // 2. Modificamos la puntuación de la COPIA.
        copyOfStructPlayer.score += 50
        
        // 3. La original 'structPlayer' NO ha cambiado.
        let structLog = "Struct: La puntuación original de \(structPlayer.name) sigue siendo \(structPlayer.score). La copia tiene \(copyOfStructPlayer.score)."
        
        // --- MODIFICANDO LA CLASS ---
        // 1. Creamos una "copia" de la class. 'referenceToClassPlayer' NO es un objeto nuevo,
        //    es solo otra referencia que apunta al MISMO objeto que 'classPlayer'.
        let referenceToClassPlayer = classPlayer
        
        // 2. Modificamos la puntuación a través de la nueva referencia.
        referenceToClassPlayer.score += 50
        
        // 3. El objeto ORIGINAL 'classPlayer' SÍ ha cambiado, porque ambas variables apuntan al mismo sitio.
        let classLog = "Class: La puntuación original de \(classPlayer.name) AHORA es \(classPlayer.score)."
        
        logMessage = "\(structLog)\n\n\(classLog)"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Struct (Valor) vs Class (Referencia)")
                .font(.title)
                .fontWeight(.bold)
            
            Text("Observa cómo al modificar una 'copia', la instancia original de la clase cambia, pero la de la struct no.")
                .font(.body)

            Divider() 
            
            // Vista para la Struct
            VStack(alignment: .leading) {
                Text("STRUCT (Tipo por Valor)")
                    .font(.headline)
                Text("\(structPlayer.name) - Puntuación: \(structPlayer.score)")
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.green.opacity(0.2))
                    .cornerRadius(8)
            }
            
            // Vista para la Class
            VStack(alignment: .leading) {
                Text("CLASS (Tipo por Referencia)")
                    .font(.headline)
                Text("\(classPlayer.name) - Puntuación: \(classPlayer.score)")
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.blue.opacity(0.2))
                    .cornerRadius(8)
            }
            
            // Log de resultados
            Text(logMessage)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.gray.opacity(0.15))
                .cornerRadius(8)

            Button("Añadir 50 puntos a una 'copia'") {
                modifyScores()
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
        .navigationTitle("Struct vs Class")
    }
}

#Preview {
    NavigationView {
        StructVsClassExampleView()
    }
}
