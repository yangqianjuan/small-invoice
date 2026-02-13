//
//  Small_InvoiceApp.swift
//  Small Invoice
//
//  Created by kate on 13/2/26.
//

import SwiftUI
import CoreData

@main
struct Small_InvoiceApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
