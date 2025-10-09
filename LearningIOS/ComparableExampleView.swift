import SwiftUI

// PASO 1: DOCUMENTACIÓN - EQUATABLE Y COMPARABLE

// EQUATABLE (Igualable)
// - Es un protocolo que permite determinar si dos instancias de un tipo son iguales (==) o no (!=).
// - Es un requisito previo para conformar a 'Comparable'. Antes de poder decir si algo es
//   "mayor que" otra cosa, primero debes poder decir si son "iguales".
// - Para conformar, solo necesitas implementar la función estática `==`.

// COMPARABLE (Comparable)
// - Es un protocolo que permite ordenar un tipo. Le da la capacidad de ser "mayor que" (>),
//   "menor que" (<), etc.
// - Una vez que un tipo conforma a 'Comparable', cualquier colección de ese tipo (como un Array)
//   puede ser ordenada automáticamente usando métodos como `.sort()` o `.sorted()`.
// - Para conformar, solo necesitas implementar la función estática `<` (menor que). Swift
//   automáticamente provee la implementación para `>`, `<=`, y `>=` basándose en tu `<`.

// PASO 2: CREAR UN TIPO PERSONALIZADO Y HACERLO COMPARABLE
struct PuntuacionJugador: Identifiable {
    let id = UUID()
    let nombre: String
    var puntuacion: Int
}

// PASO 3: CONFORMAR A EQUATABLE
extension PuntuacionJugador: Equatable {
    static func == (lhs: PuntuacionJugador, rhs: PuntuacionJugador) -> Bool {
        // Dos puntuaciones son "iguales" si pertenecen al mismo jugador.
        // (En este ejemplo simple, nos basamos solo en el nombre).
        return lhs.nombre == rhs.nombre
    }
}

// PASO 4: CONFORMAR A COMPARABLE
extension PuntuacionJugador: Comparable {
    static func < (lhs: PuntuacionJugador, rhs: PuntuacionJugador) -> Bool {
        // Aquí definimos la lógica de ordenación.
        // Una puntuación es "menor que" otra si su valor numérico es menor.
        return lhs.puntuacion < rhs.puntuacion
    }
}

struct ComparableExampleView: View {
    // PASO 5: CREAR DATOS PARA ORDENAR
    @State private var puntuaciones: [PuntuacionJugador] = [
        PuntuacionJugador(nombre: "Carlos", puntuacion: 85),
        PuntuacionJugador(nombre: "Ana", puntuacion: 100),
        PuntuacionJugador(nombre: "Beatriz", puntuacion: 95),
        PuntuacionJugador(nombre: "David", puntuacion: 85)
    ]

    var body: some View {
        VStack(spacing: 15) {
            Text("Protocolo Comparable")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Hemos hecho que `PuntuacionJugador` sea `Comparable` por su puntuación. Ahora podemos ordenar la lista fácilmente.")
                .font(.body)
                .multilineTextAlignment(.center)

            Divider()
            
            // Mostramos la lista de puntuaciones.
            List(puntuaciones) { puntuacion in
                HStack {
                    Text(puntuacion.nombre)
                        .font(.headline)
                    Spacer()
                    Text("\(puntuacion.puntuacion) puntos")
                        .foregroundColor(.secondary)
                }
            }
            .listStyle(InsetGroupedListStyle())
            
            // PASO 6: AÑADIR ACCIONES PARA ORDENAR
            VStack(spacing: 10) {
                Button("Ordenar por Puntuación (Ascendente)") {
                    // Gracias a que PuntuacionJugador es Comparable,
                    // podemos llamar a .sort() directamente.
                    // Usará nuestra implementación de '<' para ordenar.
                    puntuaciones.sort()
                }
                .buttonStyle(ActionButtonStyle())
                
                Button("Ordenar por Puntuación (Descendente)") {
                    // Para el orden inverso, podemos usar .sort(by: >)
                    puntuaciones.sort(by: >)
                }
                .buttonStyle(ActionButtonStyle())
                
                Button("Ordenar por Nombre (A-Z)") {
                    // También podemos ordenar usando una lógica personalizada
                    // en un closure, ignorando la conformidad a Comparable.
                    puntuaciones.sort { $0.nombre < $1.nombre }
                }
                .buttonStyle(ActionButtonStyle())
                
                Button("Barajar") {
                    puntuaciones.shuffle()
                }
                .buttonStyle(ActionButtonStyle(backgroundColor: .gray))
            }
            
            Spacer()
        }
        .padding()
        .navigationTitle("Ejemplo de Comparable")
    }
}

// Un estilo de botón para reutilizar
struct ActionButtonStyle: ButtonStyle {
    var backgroundColor: Color = .accentColor
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .padding(12)
            .frame(maxWidth: .infinity)
            .background(backgroundColor)
            .foregroundColor(.white)
            .cornerRadius(10)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
    }
}

#Preview {
    NavigationView {
        ComparableExampleView()
    }
}
