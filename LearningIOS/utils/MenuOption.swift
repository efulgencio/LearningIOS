//
//  Untitled.swift
//  LearningIOS
//
//  Created by efulgencio on 9/10/25.
//

import SwiftUI

struct MenuOption: Identifiable {
    let id = UUID()
    let title: String
    let destination: AnyView // use of anyview
}

extension MenuOption {
    init<V: View>(title: String, destination: V) {
        self.title = title
        self.destination = AnyView(destination)
    }
}

actor MenuProvider {
    @MainActor
    func getMenuOptions() async -> [MenuOption] {
        [
            .init(title: "1. Genéricos (Generics)", destination: GenericsExampleView()),
            .init(title: "2. Async / Await", destination: AsyncAwaitExampleView()),
            .init(title: "3. OperationQueue (Clásico)", destination: OperationQueueExampleView()),
            .init(title: "4. TaskGroup (Moderno)", destination: TaskGroupExampleView()),
            .init(title: "5. Async Let (Moderno)", destination: AsyncLetExampleView()),
            .init(title: "6. Struct vs Class", destination: StructVsClassExampleView()),
            .init(title: "7. Combine Framework", destination: CombineExampleView()),
            .init(title: "8. Strong vs Weak self", destination: StrongWeakSelfExampleView()),
            .init(title: "9. Enums", destination: EnumExampleView()),
            .init(title: "10. Comparable", destination: ComparableExampleView()),
            .init(title: "11. Polimorfismo", destination: PolymorphismExampleView())
        ]
    }
}


