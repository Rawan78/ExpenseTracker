//
//  AddExpenseViewController.swift
//  ExpenseTracker
//
//  Created by Rawan Elsayed on 06/06/2026.
//

import UIKit

import UIKit

protocol AddExpenseDelegate: AnyObject {
    func didAddExpense(title: String, amount: Double, category: String)
}

class AddExpenseViewController: UIViewController {
    
    private let viewModel = AddExpenseViewModel()
    
    weak var delegate: AddExpenseDelegate?
    
    // MARK: - UI Elements
    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()
    
    private let contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    // Title Field
    private let titleFieldLabel = AddExpenseViewController.makeLabel(text: "Title")
    private let titleTextField = AddExpenseViewController.makeTextField(placeholder: "e.g. Lunch", icon: "📝")
    
    // Amount Field
    private let amountFieldLabel = AddExpenseViewController.makeLabel(text: "Amount")
    private let amountTextField = AddExpenseViewController.makeTextField(placeholder: "e.g. 50", icon: "💰")
    
    // Category Field
    private let categoryFieldLabel = AddExpenseViewController.makeLabel(text: "Category")
    private let categoryTextField = AddExpenseViewController.makeTextField(placeholder: "e.g. 🍔 Food", icon: "🏷️")
    
    // Save Button
    private let saveButton: UIButton = {
        let button = UIButton()
        button.setTitle("Save Expense", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .boldSystemFont(ofSize: 18)
        button.backgroundColor = AppColors.primary
        button.layer.cornerRadius = 16
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupNavBar()
        
        amountTextField.keyboardType = .decimalPad
        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
    }
    
    // MARK: - Setup
    private func setupNavBar() {
        title = "Add Expense"
        
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = AppColors.background
        appearance.titleTextAttributes = [.foregroundColor: AppColors.primaryText]
        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .cancel,
            target: self,
            action: #selector(cancelTapped)
        )
        navigationController?.navigationBar.tintColor = AppColors.primary
    }
    
    private func setupUI() {
        view.backgroundColor = AppColors.background
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        // Add all elements to contentView
        [titleFieldLabel, titleTextField,
         amountFieldLabel, amountTextField,
         categoryFieldLabel, categoryTextField,
         saveButton].forEach {
            contentView.addSubview($0)
        }
        
        NSLayoutConstraint.activate([
            // ScrollView
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // ContentView
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Title Label
            titleFieldLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 32),
            titleFieldLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            
            // Title TextField
            titleTextField.topAnchor.constraint(equalTo: titleFieldLabel.bottomAnchor, constant: 8),
            titleTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            titleTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            titleTextField.heightAnchor.constraint(equalToConstant: 56),
            
            // Amount Label
            amountFieldLabel.topAnchor.constraint(equalTo: titleTextField.bottomAnchor, constant: 24),
            amountFieldLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            
            // Amount TextField
            amountTextField.topAnchor.constraint(equalTo: amountFieldLabel.bottomAnchor, constant: 8),
            amountTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            amountTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            amountTextField.heightAnchor.constraint(equalToConstant: 56),
            
            // Category Label
            categoryFieldLabel.topAnchor.constraint(equalTo: amountTextField.bottomAnchor, constant: 24),
            categoryFieldLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            
            // Category TextField
            categoryTextField.topAnchor.constraint(equalTo: categoryFieldLabel.bottomAnchor, constant: 8),
            categoryTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            categoryTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            categoryTextField.heightAnchor.constraint(equalToConstant: 56),
            
            // Save Button
            saveButton.topAnchor.constraint(equalTo: categoryTextField.bottomAnchor, constant: 40),
            saveButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            saveButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            saveButton.heightAnchor.constraint(equalToConstant: 56),
            saveButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32)
        ])
    }
    
    // MARK: - Helpers
    static func makeLabel(text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.textColor = AppColors.secondaryText
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }
    
    static func makeTextField(placeholder: String, icon: String) -> UITextField {
        let tf = UITextField()
        tf.attributedPlaceholder = NSAttributedString(
            string: "\(icon)  \(placeholder)",
            attributes: [.foregroundColor: AppColors.secondaryText]
        )
        tf.textColor = AppColors.primaryText
        tf.backgroundColor = AppColors.cellBackground
        tf.layer.cornerRadius = 12
        tf.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 0))
        tf.leftViewMode = .always
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }
    
    // MARK: - Actions
    @objc func cancelTapped() {
        dismiss(animated: true)
    }
    
    @objc func saveTapped() {
        let result = viewModel.validateAndCreateExpense(
            title: titleTextField.text,
            amountText: amountTextField.text,
            category: categoryTextField.text
        )
        
        switch result {
        case .success(let expense):
            delegate?.didAddExpense(title: expense.title, amount: expense.amount, category: expense.category)
            dismiss(animated: true)
            
        case .failure(let message):
            showError(message: message)
        }
    }
    
    func showError(message: String) {
        let alert = UIAlertController(
            title: "⚠️ Invalid Input",
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
