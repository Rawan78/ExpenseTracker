//
//  AddExpenseViewModel.swift
//  ExpenseTracker
//
//  Created by Rawan Elsayed on 10/06/2026.
//

import Foundation

class AddExpenseViewModel {
    
    // MARK: - Dependencies
    private let repository: ExpenseRepositoryProtocol
    
    // MARK: - Init
    init(repository: ExpenseRepositoryProtocol = ExpenseRepository()) {
        self.repository = repository
    }
    
    // MARK: - Validation Result
    enum ValidationResult {
        case success(Expense)
        case failure(String)
    }
    
    // MARK: - Business Logic — Validation
    func validateAndCreateExpense(title: String?, amountText: String?, category: String?) -> ValidationResult {
        guard let title = title, !title.trimmingCharacters(in: .whitespaces).isEmpty else {
            return .failure("Please enter a title")
        }
        
        guard let amountText = amountText, !amountText.isEmpty else {
            return .failure("Please enter an amount")
        }
        
        guard let amount = Double(amountText), amount > 0 else {
            return .failure("Please enter a valid amount greater than 0")
        }
        
        guard let category = category, !category.trimmingCharacters(in: .whitespaces).isEmpty else {
            return .failure("Please enter a category")
        }
        
        let expense = Expense(id: UUID(), title: title, amount: amount, category: category, date: Date())
        return .success(expense)
    }
    
    // MARK: - Save
    func saveExpense(_ expense: Expense) {
        repository.addExpense(expense)
    }
}
