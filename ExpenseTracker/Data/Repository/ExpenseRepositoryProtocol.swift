//
//  ExpenseRepositoryProtocol.swift
//  ExpenseTracker
//
//  Created by Rawan Elsayed on 10/06/2026.
//

import Foundation

protocol ExpenseRepositoryProtocol {
    func getAllExpenses() -> [Expense]
    func addExpense(_ expense: Expense)
    func deleteExpense(_ expense: Expense)
    func getBudget() -> Double
    func saveBudget(_ amount: Double)
}
