//
//  SummaryViewModel.swift
//  ExpenseTracker
//
//  Created by Rawan Elsayed on 10/06/2026.
//

import Foundation

class SummaryViewModel {
    
    // MARK: - Dependencies
    private let repository: ExpenseRepositoryProtocol
    
    // MARK: - Data
    private(set) var categoryTotals: [(category: String, total: Double)] = []
    
    // MARK: - Callbacks
    var onDataUpdated: (() -> Void)?
    
    // MARK: - Init
    init(repository: ExpenseRepositoryProtocol = ExpenseRepository()) {
        self.repository = repository
    }
    
    // MARK: - Public Methods
    func loadSummary() {
        let expenses = repository.getAllExpenses()
        
        // Group by category
        var dict: [String: Double] = [:]
        for expense in expenses {
            dict[expense.category, default: 0] += expense.amount
        }
        
        categoryTotals = dict.map { (category: $0.key, total: $0.value) }
            .sorted { $0.total > $1.total }
        
        onDataUpdated?()
    }
    
    // MARK: - Computed Business Logic
    var totalSpent: Double {
        repository.getAllExpenses().reduce(0) { $0 + $1.amount }
    }
    
    var budget: Double {
        repository.getBudget()
    }
    
    var remaining: Double {
        budget - totalSpent
    }
    
    var isOverBudget: Bool {
        budget > 0 && remaining < 0
    }
    
    var budgetStatusText: String {
        if budget <= 0 {
            return "No budget set"
        } else if remaining >= 0 {
            return "✅ \(remaining) EGP remaining from \(budget) EGP budget"
        } else {
            return "⚠️ Exceeded by \(abs(remaining)) EGP"
        }
    }

}
