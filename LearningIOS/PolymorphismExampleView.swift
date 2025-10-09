import SwiftUI

// PASO 1: DOCUMENTACIÓN - ¿QUÉ ES EL POLIMORFISMO?
// El polimorfismo permite que objetos de diferentes tipos respondan al mismo mensaje (llamada de método)
// de maneras específicas para cada tipo.
//
// En Swift, el polimorfismo se logra más comúnmente a través de PROTOCOLOS.
// 1. Se define un protocolo (el "contrato"): Este establece los requisitos (métodos, propiedades)
//    que cualquier tipo debe cumplir para ser considerado de este "grupo".
// 2. Varios tipos (structs o classes) conforman a ese protocolo: Cada tipo implementa los
//    requisitos del protocolo a su manera.
// 3. Se tratan los objetos por su tipo de protocolo: Podemos tener una colección de objetos
//    del tipo del protocolo, y Swift se encargará de llamar a la implementación correcta
//    para cada objeto en tiempo de ejecución.

// PASO 2: DEFINIR EL PROTOCOLO (EL CONTRATO)
// Cualquier cosa que quiera ser "Dibujable" debe tener un nombre y un método `dibujar()`.
protocol Dibujable {
    var nombre: String { get }
    func dibujar() -> AnyView // Devuelve una vista de SwiftUI. AnyView nos permite borrar el tipo concreto.
}

// PASO 3: CREAR TIPOS CONCRETOS QUE CONFORMAN AL PROTOCOLO
// Cada struct implementa los requisitos de 'Dibujable' a su manera.

struct Circulo: Dibujable {
    var nombre: String = "Círculo"
    
    func dibujar() -> AnyView {
        // El círculo se dibuja a sí mismo de esta forma.
        return AnyView(
            Circle()
                .fill(Color.blue)
                .frame(width: 100, height: 100)
        )
    }
}

struct Cuadrado: Dibujable {
    var nombre: String = "Cuadrado"
    
    func dibujar() -> AnyView {
        // El cuadrado se dibuja de esta otra forma.
        return AnyView(
            Rectangle()
                .fill(Color.red)
                .frame(width: 100, height: 100)
        )
    }
}

struct Capsula: Dibujable {
    var nombre: String = "Cápsula"
    
    func dibujar() -> AnyView {
        // Y la cápsula se dibuja de esta otra.
        return AnyView(
            Capsule()
                .fill(Color.green)
                .frame(width: 150, height: 80)
        )
    }
}

struct PolymorphismExampleView: View {
    // PASO 4: USAR EL POLIMORFISMO
    // Creamos un array donde todos los elementos son de tipo 'Dibujable'.
    // No nos importa si son Círculos, Cuadrados o Cápsulas; los tratamos a todos por igual,
    // como objetos que simplemente son "Dibujables".
    let formas: [Dibujable] = [Circulo(), Cuadrado(), Capsula(), Circulo()]

    var body: some View {
        VStack(spacing: 20) {
            Text("Polimorfismo")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Tenemos un array de tipo `[Dibujable]`. Al iterar, llamamos al mismo método `dibujar()` en cada objeto, pero cada uno responde de su propia forma.")
                .font(.body)
                .multilineTextAlignment(.center)

            Divider()
            
            // Iteramos sobre el array de 'Dibujable'.
            ForEach(formas.indices, id: \.self) { index in
                let forma = formas[index]
                
                VStack {
                    Text("Tipo: \(forma.nombre)")
                        .font(.headline)
                    
                    // ¡AQUÍ OCURRE LA MAGIA!
                    // Llamamos a `forma.dibujar()`. Swift determina en tiempo de ejecución
                    // qué implementación específica de `dibujar()` debe ejecutar
                    // (la del Círculo, la del Cuadrado, etc.).
                    forma.dibujar()
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(10)
            }
            
            Spacer()
        }
        .padding()
        .navigationTitle("Ejemplo de Polimorfismo")
    }
}

#Preview {
    NavigationView {
        PolymorphismExampleView()
    }
}
