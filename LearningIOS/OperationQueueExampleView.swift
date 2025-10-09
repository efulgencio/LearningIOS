import SwiftUI
import Foundation // OperationQueue forma parte de Foundation
import Combine

// PASO 1: DOCUMENTACIÓN - ¿QUÉ ES OPERATIONQUEUE?
// OperationQueue es una clase que gestiona la ejecución de un conjunto de tareas (objetos 'Operation').
// En lugar de gestionar hilos manualmente, simplemente creas las operaciones y las añades a una cola.
// El sistema operativo se encarga de ejecutarlas de la manera más eficiente.
//
// Características clave:
// - Permite establecer el número máximo de operaciones que se pueden ejecutar simultáneamente (`maxConcurrentOperationCount`).
// - Permite establecer dependencias (ej: "la operación B no puede empezar hasta que la A termine").
// - Permite pausar, reanudar y cancelar las operaciones en la cola.

class OperationQueueViewModel: ObservableObject {
    
    // PASO 2: GESTIÓN DEL ESTADO
    // Usamos @Published para que la vista se actualice automáticamente cuando estos valores cambien.
    @Published var operationStatus: [String] = ["Pendiente", "Pendiente", "Pendiente"]
    
    // Creamos nuestra propia cola de operaciones.
    private var downloadQueue = OperationQueue()
    
    func startOperations() {
        // PASO 3: CONFIGURAR LA COLA
        // Reiniciamos los estados.
        operationStatus = ["Pendiente", "Pendiente", "Pendiente"]
        
        // ¡Esta es la clave! Limitamos la cola para que solo ejecute 2 operaciones a la vez,
        // aunque le añadamos 3. Esto es útil para no saturar la red o el procesador.
        downloadQueue.maxConcurrentOperationCount = 2
        
        // PASO 4: CREAR Y AÑADIR LAS OPERACIONES
        for i in 0..<operationStatus.count {
            // Creamos una operación usando BlockOperation, que es una forma sencilla de
            // definir el trabajo que se debe hacer en un bloque de código.
            let downloadOperation = BlockOperation {
                // Simulamos un trabajo que tarda un tiempo variable.
                let sleepTime = UInt32.random(in: 1...3)
                print("Operación \(i): Iniciando (durará \(sleepTime)s)")
                sleep(sleepTime)
                print("Operación \(i): Finalizada")
                
                // PASO 5: ACTUALIZAR LA UI EN EL HILO PRINCIPAL
                // Las actualizaciones de la UI SIEMPRE deben hacerse en el hilo principal.
                // OperationQueue.main es una cola especial que siempre ejecuta en el hilo principal.
                OperationQueue.main.addOperation {
                    self.operationStatus[i] = "Descargado ✅"
                }
            }
            
            // Añadimos la operación a nuestra cola. El sistema decidirá cuándo ejecutarla.
            downloadQueue.addOperation(downloadOperation)
        }
    }
}

struct OperationQueueExampleView: View {
    // Usamos @StateObject para crear y mantener viva nuestra instancia del ViewModel.
    @StateObject private var viewModel = OperationQueueViewModel()

    var body: some View {
        VStack(spacing: 20) {
            Text("OperationQueue")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Simulamos 3 descargas, pero limitamos la cola a 2 operaciones concurrentes. Observa cómo dos empiezan a la vez, y la tercera espera a que una de las dos primeras termine.")
                .font(.body)
                .multilineTextAlignment(.center)

            Divider()
            
            // Mostramos el estado de cada operación.
            ForEach(0..<viewModel.operationStatus.count, id: \.self) { index in
                Text("Imagen \(index + 1): \(viewModel.operationStatus[index])")
                    .font(.headline)
            }
            
            Button("Iniciar Descargas") {
                viewModel.startOperations()
            }
            .font(.headline)
            .padding()
            .background(Color.accentColor)
            .foregroundColor(.white)
            .cornerRadius(10)
            
            Spacer()
        }
        .padding()
        .navigationTitle("Ejemplo de OperationQueue")
    }
}

#Preview {
    NavigationView {
        OperationQueueExampleView()
    }
}
