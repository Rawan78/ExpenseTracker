//
//  ExpenseRepository.swift
//  ExpenseTracker
//
//  Created by Rawan Elsayed on 10/06/2026.
//

import Foundation

class ExpenseRepository: ExpenseRepositoryProtocol {
    
    func getAllExpenses() -> [Expense] {
        let entities = CoreDataManager.shared.fetchExpenses()
        return entities.map { entity in
            Expense(
                id: entity.id ?? UUID(),
                title: entity.title ?? "",
                amount: entity.amount,
                category: entity.category ?? "",
                date: entity.date ?? Date()
            )
        }
    }
    
    func addExpense(_ expense: Expense) {
        CoreDataManager.shared.saveExpense(
            id: expense.id,
            title: expense.title,
            amount: expense.amount,
            category: expense.category,
            date: expense.date
        )
    }
    
    func deleteExpense(_ expense: Expense) {
        CoreDataManager.shared.deleteExpense(withId: expense.id)
    }
    
    func getBudget() -> Double {
        return CoreDataManager.shared.getBudget()
    }
    
    func saveBudget(_ amount: Double) {
        CoreDataManager.shared.saveBudget(amount)
    }
}
