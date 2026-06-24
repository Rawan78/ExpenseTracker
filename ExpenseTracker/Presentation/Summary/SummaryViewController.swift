//
//  SummaryViewController.swift
//  ExpenseTracker
//
//  Created by Rawan Elsayed on 05/06/2026.
//

import UIKit

class SummaryViewController: UIViewController {
    
    private let viewModel = SummaryViewModel()
    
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
    
    // Total Card
    private let totalCard: UIView = {
        let view = UIView()
        view.backgroundColor = AppColors.primary
        view.layer.cornerRadius = 20
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let totalTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Total Spent This Month"
        label.textColor = .white.withAlphaComponent(0.8)
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let totalAmountLabel: UILabel = {
        let label = UILabel()
        label.text = "0 EGP"
        label.textColor = .white
        label.font = .boldSystemFont(ofSize: 36)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let budgetStatusLabel: UILabel = {
        let label = UILabel()
        label.text = "No budget set"
        label.textColor = .white.withAlphaComponent(0.8)
        label.font = .systemFont(ofSize: 13)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // Breakdown Title
    private let breakdownLabel: UILabel = {
        let label = UILabel()
        label.text = "Breakdown by Category"
        label.textColor = AppColors.primaryText
        label.font = .boldSystemFont(ofSize: 18)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let categoryStackView: UIStackView = {
        let sv = UIStackView()
        sv.axis = .vertical
        sv.spacing = 12
        sv.distribution = .fill
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()
    
    // MARK: - Data
    var categoryTotals: [(category: String, total: Double)] = []
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupNavBar()
        
        viewModel.onDataUpdated = { [weak self] in
            self?.updateUI()
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        viewModel.loadSummary()
    }
    
    // MARK: - Setup
    private func setupNavBar() {
        title = "Summary"
        navigationController?.navigationBar.prefersLargeTitles = true
        
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = AppColors.background
        appearance.titleTextAttributes = [.foregroundColor: AppColors.primaryText]
        appearance.largeTitleTextAttributes = [.foregroundColor: AppColors.primaryText]
        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        navigationController?.navigationBar.tintColor = AppColors.primary
    }
    
    private func setupUI() {
        view.backgroundColor = AppColors.background
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        contentView.addSubview(totalCard)
        totalCard.addSubview(totalTitleLabel)
        totalCard.addSubview(totalAmountLabel)
        totalCard.addSubview(budgetStatusLabel)
        
        contentView.addSubview(breakdownLabel)
        contentView.addSubview(categoryStackView)
                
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
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Total Card
            totalCard.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 24),
            totalCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            totalCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            // Total Title
            totalTitleLabel.topAnchor.constraint(equalTo: totalCard.topAnchor, constant: 20),
            totalTitleLabel.leadingAnchor.constraint(equalTo: totalCard.leadingAnchor, constant: 20),
            
            // Total Amount
            totalAmountLabel.topAnchor.constraint(equalTo: totalTitleLabel.bottomAnchor, constant: 8),
            totalAmountLabel.leadingAnchor.constraint(equalTo: totalCard.leadingAnchor, constant: 20),
            
            // Budget Status
            budgetStatusLabel.topAnchor.constraint(equalTo: totalAmountLabel.bottomAnchor, constant: 8),
            budgetStatusLabel.leadingAnchor.constraint(equalTo: totalCard.leadingAnchor, constant: 20),
            budgetStatusLabel.bottomAnchor.constraint(equalTo: totalCard.bottomAnchor, constant: -20),
            
            // Breakdown Label
            breakdownLabel.topAnchor.constraint(equalTo: totalCard.bottomAnchor, constant: 32),
            breakdownLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            
            // Category StackView
            categoryStackView.topAnchor.constraint(equalTo: breakdownLabel.bottomAnchor, constant: 16),
            categoryStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            categoryStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            categoryStackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32)
        ])
    }
    
    // MARK: - Load Data
    func updateUI() {
        totalAmountLabel.text = "\(viewModel.totalSpent) EGP"
        budgetStatusLabel.text = viewModel.budgetStatusText
        totalCard.backgroundColor = viewModel.isOverBudget ? AppColors.danger : AppColors.primary
        
        buildCategoryCards()
    }
    
    func buildCategoryCards() {
        categoryStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        for (index, item) in viewModel.categoryTotals.enumerated() {
            let card = makeCategoryCard(category: item.category, total: item.total)
            categoryStackView.addArrangedSubview(card)
            
            card.alpha = 0
            card.transform = CGAffineTransform(translationX: 0, y: 20)
            UIView.animate(
                withDuration: 0.4,
                delay: Double(index) * 0.05,
                options: .curveEaseOut,
                animations: {
                    card.alpha = 1
                    card.transform = .identity
                }
            )
        }
        
        // Force layout recalculation
        scrollView.layoutIfNeeded()
        scrollView.contentSize = CGSize(
            width: scrollView.frame.width,
            height: categoryStackView.frame.maxY + 32
        )
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        scrollView.contentSize = CGSize(
            width: scrollView.frame.width,
            height: categoryStackView.frame.maxY + 50
        )
    }
    
    func makeCategoryCard(category: String, total: Double) -> UIView {
        // Card container
        let card = UIView()
        card.backgroundColor = AppColors.cellBackground
        card.layer.cornerRadius = 12
        card.translatesAutoresizingMaskIntoConstraints = false
        card.heightAnchor.constraint(equalToConstant: 64).isActive = true
        
        // Category label
        let categoryLabel = UILabel()
        categoryLabel.text = category
        categoryLabel.textColor = AppColors.primaryText
        categoryLabel.font = .boldSystemFont(ofSize: 16)
        categoryLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Amount label
        let amountLabel = UILabel()
        amountLabel.text = "\(total) EGP"
        amountLabel.textColor = AppColors.danger
        amountLabel.font = .boldSystemFont(ofSize: 15)
        amountLabel.translatesAutoresizingMaskIntoConstraints = false
        
        card.addSubview(categoryLabel)
        card.addSubview(amountLabel)
        
        NSLayoutConstraint.activate([
            categoryLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            categoryLabel.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            
            amountLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            amountLabel.centerYAnchor.constraint(equalTo: card.centerYAnchor)
        ])
        
        return card
    }
    
}
    
   
