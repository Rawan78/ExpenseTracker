//
//  ExpensesListViewModel.swift
//  ExpenseTracker
//
//  Created by Rawan Elsayed on 10/06/2026.
//


import Foundation
import Combine

class ExpensesListViewModel {
    
    // MARK: - Dependencies
    private let repository: ExpenseRepositoryProtocol
    
    // MARK: - Published Properties (replaces callbacks!)
    @Published private(set) var expenses: [Expense] = []
    @Published private(set) var totalSpent: Double = 0
    @Published private(set) var isOverBudget: Bool = false
    @Published private(set) var budgetText: String = "No budget set"
    
    // MARK: - Init
    init(repository: ExpenseRepositoryProtocol = ExpenseRepository()) {
        self.repository = repository
    }
    
    // MARK: - Public Methods
    func loadExpenses() {
        expenses = repository.getAllExpenses()
            .sorted { $0.date > $1.date }
        updateBudgetStatus()
    }
    
    func addExpense(title: String, amount: Double, category: String) {
        let expense = Expense(id: UUID(), title: title, amount: amount, category: category, date: Date())
        repository.addExpense(expense)
        loadExpenses()
    }
    
    func deleteExpense(at index: Int) {
        let expense = expenses[index]
        repository.deleteExpense(expense)
        loadExpenses()
    }
    
    func setBudget(_ amount: Double) {
        repository.saveBudget(amount)
        updateBudgetStatus()
    }
    
    var budget: Double {
        repository.getBudget()
    }
    
    var numberOfExpenses: Int {
        expenses.count
    }
    
    func expense(at index: Int) -> Expense {
        expenses[index]
    }
    
    // MARK: - Private
    private func updateBudgetStatus() {
        totalSpent = expenses.reduce(0) { $0 + $1.amount }
        let budget = repository.getBudget()
        isOverBudget = budget > 0 && totalSpent > budget
        
        if budget > 0 {
            budgetText = "Budget: \(budget) EGP"
        } else {
            budgetText = "No budget set"
        }
    }
}
