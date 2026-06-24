//
//  CoreDataManager.swift
//  ExpenseTracker
//
//  Created by Rawan Elsayed on 09/06/2026.
//

import Foundation
import CoreData
import UIKit

class CoreDataManager{
    // Shared instance (Singleton)
    static let shared = CoreDataManager()
    
    let persistentContainer: NSPersistentContainer
    
    private init() {
        persistentContainer = NSPersistentContainer(name: "ExpenseTracker")
        persistentContainer.loadPersistentStores { description, error in
            if let error = error {
                fatalError("CoreData failed to load: \(error)")
            }
        }
    }
    var context: NSManagedObjectContext {
        return persistentContainer.viewContext
    }
    
    // MARK: - Save
    func saveExpense(id: UUID, title: String, amount: Double, category: String, date: Date) {
        let expense = ExpenseEntity(context: context)
        expense.id = id
        expense.title = title
        expense.amount = amount
        expense.category = category
        expense.date = date
        
        do {
            try context.save()
            print("Expense saved successfully ✅")
        } catch {
            print("Failed to save expense: \(error)")
        }
    }
    
    // MARK: - Fetch
    func fetchExpenses() -> [ExpenseEntity] {
        let request: NSFetchRequest<ExpenseEntity> = ExpenseEntity.fetchRequest()
        let sortDescriptor = NSSortDescriptor(key: "date", ascending: false)
        request.sortDescriptors = [sortDescriptor]
        
        do {
            return try context.fetch(request)
        } catch {
            print("Failed to fetch expenses: \(error)")
            return []
        }
    }
    
    // MARK: - Delete
    func deleteExpense(withId id: UUID) {
        let request: NSFetchRequest<ExpenseEntity> = ExpenseEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        
        do {
            let results = try context.fetch(request)
            for object in results {
                context.delete(object)
            }
            try context.save()
            print("Expense deleted ✅")
        } catch {
            print("Failed to delete: \(error)")
        }
    }
    
    // Save budget
    func saveBudget(_ amount: Double) {
        UserDefaults.standard.set(amount, forKey: "monthlyBudget")
    }

    // Get budget
    func getBudget() -> Double {
        return UserDefaults.standard.double(forKey: "monthlyBudget")
    }
}
