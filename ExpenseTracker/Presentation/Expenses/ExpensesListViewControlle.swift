//
//  ExpensesListViewControlle.swift
//  ExpenseTracker
//
//  Created by Rawan Elsayed on 05/06/2026.
//

import UIKit
import Combine

class ExpensesListViewControlle: UITableViewController {
    
    private var cancellables = Set<AnyCancellable>()

    private let viewModel = ExpensesListViewModel()
    
    // MARK: - Header View
    private func createHeaderView() -> UIView {
        let header = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 160))
        header.backgroundColor = .clear
        
        // Card
        let card = UIView()
        card.backgroundColor = AppColors.cardBackground
        card.layer.cornerRadius = 20
        card.translatesAutoresizingMaskIntoConstraints = false
        header.addSubview(card)
        
        // Total label
        let totalTitleLabel = UILabel()
        totalTitleLabel.text = "Total Spent"
        totalTitleLabel.textColor = AppColors.secondaryText
        totalTitleLabel.font = .systemFont(ofSize: 14)
        totalTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Amount label
        let totalAmountLabel = UILabel()
        totalAmountLabel.tag = 100
        totalAmountLabel.textColor = AppColors.primaryText
        totalAmountLabel.font = .boldSystemFont(ofSize: 32)
        totalAmountLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Budget label
        let budgetLabel = UILabel()
        budgetLabel.tag = 101
        budgetLabel.textColor = AppColors.secondaryText
        budgetLabel.font = .systemFont(ofSize: 14)
        budgetLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Set Budget button
        let setBudgetButton = UIButton()
        setBudgetButton.setTitle("Set Budget", for: .normal)
        setBudgetButton.setTitleColor(AppColors.primary, for: .normal)
        setBudgetButton.titleLabel?.font = .boldSystemFont(ofSize: 14)
        setBudgetButton.translatesAutoresizingMaskIntoConstraints = false
        setBudgetButton.addTarget(self, action: #selector(setBudgetTapped), for: .touchUpInside)
        
        card.addSubview(totalTitleLabel)
        card.addSubview(totalAmountLabel)
        card.addSubview(budgetLabel)
        card.addSubview(setBudgetButton)
        
        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: header.topAnchor, constant: 8),
            card.leadingAnchor.constraint(equalTo: header.leadingAnchor, constant: 16),
            card.trailingAnchor.constraint(equalTo: header.trailingAnchor, constant: -16),
            card.bottomAnchor.constraint(equalTo: header.bottomAnchor, constant: -8),
            
            totalTitleLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            totalTitleLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            
            totalAmountLabel.topAnchor.constraint(equalTo: totalTitleLabel.bottomAnchor, constant: 4),
            totalAmountLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            
            budgetLabel.topAnchor.constraint(equalTo: totalAmountLabel.bottomAnchor, constant: 4),
            budgetLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            
            setBudgetButton.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            setBudgetButton.centerYAnchor.constraint(equalTo: card.centerYAnchor)
        ])
        
        return header
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
                
        self.title = "Expenses"
        // Add "+" button to navigation bar
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(addExpenseTapped)
        )
                
        tableView.tableHeaderView = createHeaderView()
        
        // Dark background
        view.backgroundColor = AppColors.background
        tableView.backgroundColor = AppColors.background
        tableView.separatorStyle = .none

        // Register custom cell
        tableView.register(ExpenseCell.self, forCellReuseIdentifier: "ExpenseCell")

        // Fix navigation bar appearance
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = AppColors.background
        appearance.titleTextAttributes = [.foregroundColor: AppColors.primaryText]
        appearance.largeTitleTextAttributes = [.foregroundColor: AppColors.primaryText]

        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        navigationController?.navigationBar.tintColor = AppColors.primary
        
        //combine Bindind ViewModel
        bindViewModel()
        viewModel.loadExpenses()
    }
    
    private func bindViewModel() {
        // When expenses change → reload tableView
        viewModel.$expenses
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.tableView.reloadData()
                self?.updateHeader()
            }
            .store(in: &cancellables)
        
        // When over budget → show alert
        viewModel.$isOverBudget
            .receive(on: DispatchQueue.main)
            .filter { $0 == true }
            .sink { [weak self] _ in
                guard let self = self else { return }
                self.showBudgetAlert(
                    total: self.viewModel.totalSpent,
                    budget: self.viewModel.budget
                )
            }
            .store(in: &cancellables)
    }

    func updateHeader() {
        guard let header = tableView.tableHeaderView else { return }
        
        if let totalLabel = header.viewWithTag(100) as? UILabel {
            totalLabel.text = "\(viewModel.totalSpent) EGP"
            totalLabel.textColor = viewModel.isOverBudget ? AppColors.danger : AppColors.primaryText
        }
        
        if let budgetLabel = header.viewWithTag(101) as? UILabel {
            budgetLabel.text = viewModel.budgetText
        }
    }

    // Show alert
    func showBudgetAlert(total: Double, budget: Double) {
        let alert = UIAlertController(
            title: "⚠️ Budget Exceeded!",
            message: "You spent \(total) EGP out of your \(budget) EGP budget!",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    // Set budget
    @objc func setBudgetTapped() {
        let alert = UIAlertController(
            title: "Set Monthly Budget",
            message: "Enter your budget in EGP",
            preferredStyle: .alert
        )
        
        alert.addTextField { textField in
            textField.placeholder = "e.g. 1000"
            textField.keyboardType = .decimalPad
        }
        
        alert.addAction(UIAlertAction(title: "Save", style: .default) { [weak self] _ in
            if let text = alert.textFields?.first?.text,
               let budget = Double(text) {
                self?.viewModel.setBudget(budget)
            }
        })
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
    
    @objc func addExpenseTapped() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let addVC = storyboard.instantiateViewController(withIdentifier: "AddExpenseViewController") as! AddExpenseViewController
        
        // SET THE DELEGATE
        addVC.delegate = self
        
        let navController = UINavigationController(rootViewController: addVC)
        present(navController, animated: true)
    }
    
    // MARK: - Table view data source
    
    override func numberOfSections(in tableView: UITableView) -> Int {
        // #warning Incomplete implementation, return the number of sections
        return 1
    }
    
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.numberOfExpenses
    }
    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ExpenseCell", for: indexPath) as! ExpenseCell
        let expense = viewModel.expense(at: indexPath.row)
        cell.configure(with: expense)
        return cell
    }

    override func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 80
    }
    
    // Override to support conditional editing of the table view.
    override func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        // Return false if you do not want the specified item to be editable.
        return true
    }
    override func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            viewModel.deleteExpense(at: indexPath.row)
        }
    }

}

extension ExpensesListViewControlle: AddExpenseDelegate {
    func didAddExpense(title: String, amount: Double, category: String) {
        viewModel.addExpense(title: title, amount: amount, category: category)
    }
}
