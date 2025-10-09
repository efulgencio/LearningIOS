import SwiftUI
import Combine // ¡Importante! Necesitamos importar el framework Combine.

// PASO 1: DOCUMENTACIÓN - ¿QUÉ ES COMBINE?
// Combine es un framework que proporciona una API declarativa para procesar valores a lo largo del tiempo.
// Se basa en tres conceptos principales:
//
// 1. PUBLISHERS (Editores): Son objetos que emiten una secuencia de valores a lo largo del tiempo.
//    Un @Published property wrapper en un ObservableObject crea automáticamente un publisher.
//    Piensa en un Publisher como una estación de radio que emite una señal.
//
// 2. SUBSCRIBERS (Suscriptores): Son objetos que escuchan y reciben los valores emitidos por un Publisher.
//    Piensa en un Subscriber como la radio de tu coche, sintonizada para recibir la señal.
//
// 3. OPERATORS (Operadores): Son métodos que se encadenan entre el Publisher y el Subscriber.
//    Cada operador transforma, filtra o combina los valores emitidos por el Publisher de alguna manera.
//    Piensa en ellos como el ecualizador de tu radio, que ajusta el sonido antes de que lo escuches.

class CombineExampleViewModel: ObservableObject {
    // PASO 2: CREAR LOS PUBLISHERS
    // @Published hace que estas propiedades emitan un nuevo valor cada vez que cambian.
    // Son la fuente de nuestros datos.
    @Published var username: String = ""
    @Published var isUsernameValid: Bool = false
    
    // Esta propiedad almacenará nuestra "suscripción" para mantenerla viva.
    private var cancellables = Set<AnyCancellable>()

    init() {
        // PASO 3: CONSTRUIR LA CADENA DE OPERADORES (PIPELINE)
        // Aquí es donde ocurre la magia de Combine.
        
        $username // 1. Empezamos con el publisher de la propiedad 'username'.
            .debounce(for: .milliseconds(500), scheduler: RunLoop.main) // 2. OPERADOR: Espera 0.5s después de que el usuario deje de teclear. Evita validar en cada pulsación.
            .removeDuplicates() // 3. OPERADOR: Solo emite un valor si es diferente al anterior.
            .map { username -> Bool in // 4. OPERADOR: Transforma el valor. Recibe un String y devuelve un Bool.
                // Nuestra lógica de validación: el nombre de usuario debe tener al menos 3 caracteres.
                return username.count >= 3
            }
            .assign(to: &$isUsernameValid) // 5. SUBSCRIBER (implícito): Asigna el resultado booleano final a nuestra propiedad 'isUsernameValid'.
        
        // Otra forma de suscribirse es usando .sink, que nos da un closure para manejar el valor.
        // .sink { [weak self] isValid in
        //     self?.isUsernameValid = isValid
        // }
        // .store(in: &cancellables) // Guardamos la suscripción para que no se cancele inmediatamente.
    }
}

struct CombineExampleView: View {
    @StateObject private var viewModel = CombineExampleViewModel()

    var body: some View {
        VStack(spacing: 20) {
            Text("Combine Framework")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Validación de formulario en tiempo real. El botón 'Registrar' solo se habilitará si el nombre de usuario tiene 3 o más caracteres.")
                .font(.body)
                .multilineTextAlignment(.center)

            Divider()
            
            // PASO 4: CONECTAR LA UI A LOS PUBLISHERS
            TextField("Escribe tu nombre de usuario...", text: $viewModel.username)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding()
            
            // Mostramos un mensaje de validación basado en el resultado del pipeline de Combine.
            if !viewModel.isUsernameValid && !viewModel.username.isEmpty {
                Text("El nombre de usuario debe tener al menos 3 caracteres.")
                    .foregroundColor(.red)
                    .font(.caption)
            }
            
            Button("Registrar") {
                // Acción a realizar si el botón está habilitado
                print("¡Registro exitoso!")
            }
            .font(.headline)
            .padding()
            .frame(maxWidth: .infinity)
            .background(viewModel.isUsernameValid ? Color.accentColor : Color.gray)
            .foregroundColor(.white)
            .cornerRadius(10)
            // El estado del botón está directamente controlado por la propiedad 'isUsernameValid',
            // que es actualizada por nuestro pipeline de Combine.
            .disabled(!viewModel.isUsernameValid)
            
            Spacer()
        }
        .padding()
        .navigationTitle("Ejemplo de Combine")
    }
}

#Preview {
    CombineExampleView()
}
