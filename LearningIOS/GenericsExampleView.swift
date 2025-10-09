import SwiftUI

// PASO 1: DOCUMENTACIÓN - ¿QUÉ SON LOS GENÉRICOS?
// Los genéricos nos permiten escribir funciones y tipos que son flexibles y reutilizables.
// En lugar de especificar un tipo concreto (como Int o String), usamos un marcador de posición (normalmente llamado 'T').
// Esto nos evita escribir la misma lógica para diferentes tipos de datos.

// PASO 2: CREACIÓN DE UNA FUNCIÓN GENÉRICA
// Esta función, `obtenerUltimoElemento`, puede operar con un array de CUALQUIER tipo (T).
// La `<T>` después del nombre de la función la declara como "genérica sobre algún tipo T".
// Recibe un array de elementos de tipo 'T' y devuelve un elemento opcional de ese mismo tipo `T?`,
// porque el array podría estar vacío y no tener un último elemento.
func obtenerUltimoElemento<T>(de array: [T]) -> T? {
    return array.last
}

struct GenericsExampleView: View {
    // PASO 3: PREPARACIÓN DE DATOS DE DIFERENTES TIPOS
    // Creamos dos arrays con tipos de datos distintos para demostrar
    // que nuestra función genérica funciona con ambos sin cambios.
    let misNombres: [String] = ["Ana", "Juan", "Pedro"]
    let misNumeros: [Int] = [10, 20, 30, 40]

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Genéricos en Swift")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Hemos definido una función genérica `obtenerUltimoElemento<T>(de array: [T])` que puede encontrar el último elemento de un array de cualquier tipo.")
                .font(.body)

            Divider()

            // PASO 4: USO DE LA FUNCIÓN GENÉRICA CON UN ARRAY DE STRINGS
            Text("Usando la función con un array de Strings:")
                .font(.headline)
            
            // Al llamar a la función, Swift infiere automáticamente que 'T' es 'String' en este caso.
            if let ultimoNombre = obtenerUltimoElemento(de: misNombres) {
                Text("El último nombre es: \(ultimoNombre)")
                    .padding()
                    .background(Color.blue.opacity(0.2))
                    .cornerRadius(8)
            }

            // PASO 5: USO DE LA FUNCIÓN GENÉRICA CON UN ARRAY DE INTS
            Text("Usando la función con un array de Integers:")
                .font(.headline)

            // Aquí, Swift infiere que 'T' es 'Int'. La misma función, diferentes tipos.
            if let ultimoNumero = obtenerUltimoElemento(de: misNumeros) {
                Text("El último número es: \(ultimoNumero)")
                    .padding()
                    .background(Color.green.opacity(0.2))
                    .cornerRadius(8)
            }
            
            Spacer()
        }
        .padding()
        .navigationTitle("Ejemplo de Genéricos") // Título para la barra de navegación
    }
}

#Preview {
    // Envolvemos la vista en un NavigationView para que el título se vea en la preview
    NavigationView {
        GenericsExampleView()
    }
}
