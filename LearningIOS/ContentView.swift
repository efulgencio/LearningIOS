//
//  ContentView.swift
//  LearningIOS
//
//  Created by efulgencio on 6/10/25.
//

import SwiftUI
import SwiftData


struct ContentView: View {
    @State private var menuOptions: [MenuOption] = []
    private let provider = MenuProvider()

    var body: some View {
        NavigationStack {
            List(menuOptions) { option in
                NavigationLink(option.title) {
                    option.destination
                }
            }
            .navigationTitle("Temas de Swift")
            .task {
                menuOptions = await provider.getMenuOptions()
            }
        }
    }
}

#Preview {
    ContentView()
}

