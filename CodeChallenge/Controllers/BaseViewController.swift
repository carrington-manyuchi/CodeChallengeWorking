//
//  BaseViewController.swift
//  CodeChallenge
//
//  Created by DA MAC M1 157 on 2023/11/10.
//

import UIKit

class BaseViewController: UIViewController {
    
    private var spinner = UIActivityIndicatorView(style: .large)
    private var spinnerBackgroundView: UIView?
    
    override func loadView() {
        super.loadView()
        
        spinner.translatesAutoresizingMaskIntoConstraints = false
        spinner.hidesWhenStopped = true
        spinner.color = .systemBlue
        view.addSubview(spinner)
        
        NSLayoutConstraint.activate([
            spinner.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            spinner.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        configureNavigationBarBackButton()
        configureNavigationBar()
    }
    
    func configureNavigationBarBackButton() {
        let backButtonImage = UIImage(systemName: "chevron.backward")
        navigationController?.navigationBar.backIndicatorImage = backButtonImage
        navigationController?.navigationBar.backIndicatorTransitionMaskImage = backButtonImage
        navigationController?.navigationBar.tintColor = .white
        navigationItem.backBarButtonItem = UIBarButtonItem(title: "", style: .plain, target: nil, action: nil)
    }
    
    func configureNavigationBar() {  // 🔥 Fix: Corrected method name
        let navBarColor = UIColorFromRGB(rgbValue: 0x39A7FF)
        
        navigationController?.navigationBar.tintColor = .white
        navigationController?.navigationBar.barTintColor = navBarColor
        navigationController?.navigationBar.titleTextAttributes = [
            NSAttributedString.Key.foregroundColor: UIColor.white,
            NSAttributedString.Key.font: UIFont.systemFont(ofSize: 18, weight: .semibold)
        ]
        navigationController?.navigationBar.isTranslucent = false
        navigationController?.navigationBar.barStyle = .black
        navigationController?.navigationBar.shadowImage = UIImage()
        
        if #available(iOS 15.0, *) {
            let appearance = UINavigationBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = navBarColor
            appearance.titleTextAttributes = [
                NSAttributedString.Key.foregroundColor: UIColor.white,
                NSAttributedString.Key.font: UIFont.systemFont(ofSize: 18, weight: .semibold)
            ]
            appearance.shadowImage = UIImage()
            appearance.shadowColor = nil
            
            navigationController?.navigationBar.standardAppearance = appearance
            navigationController?.navigationBar.scrollEdgeAppearance = appearance
            navigationController?.navigationBar.compactAppearance = appearance
        }
    }
    
    func configureNextButton(title: String = "Next") {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .bold)
        button.backgroundColor = .clear
        button.tintColor = .white
        button.layer.masksToBounds = true
        button.layer.cornerRadius = 4
        button.layer.borderColor = UIColor.white.cgColor
        button.layer.borderWidth = 1.5
        button.contentEdgeInsets = UIEdgeInsets(top: 6, left: 12, bottom: 6, right: 12)
        button.addTarget(self, action: #selector(didTapNextButton), for: .touchUpInside)
        
        let barButtonItem = UIBarButtonItem(customView: button)
        navigationItem.rightBarButtonItem = barButtonItem
    }
    
    func configureBackButton() {
        let backButton = UIBarButtonItem(
            image: UIImage(systemName: "chevron.backward"),
            style: .plain,
            target: self,
            action: #selector(didTapBackButton)
        )
        backButton.tintColor = .white
        navigationItem.leftBarButtonItem = backButton
    }
    
    @objc func didTapNextButton() {
        // Override in subclass
    }
    
    @objc func didTapBackButton() {
        navigationController?.popViewController(animated: true)
    }
    
    func showLoading() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            // Add a semi-transparent background view
            if self.spinnerBackgroundView == nil {
                let backgroundView = UIView(frame: self.view.bounds)
                backgroundView.backgroundColor = UIColor.black.withAlphaComponent(0.4)
                backgroundView.translatesAutoresizingMaskIntoConstraints = false
                self.view.addSubview(backgroundView)
                
                NSLayoutConstraint.activate([
                    backgroundView.topAnchor.constraint(equalTo: self.view.topAnchor),
                    backgroundView.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),
                    backgroundView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
                    backgroundView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor)
                ])
                
                self.spinnerBackgroundView = backgroundView
                self.view.bringSubviewToFront(self.spinner)
            }
            
            self.spinnerBackgroundView?.isHidden = false
            self.spinner.startAnimating()
            self.view.isUserInteractionEnabled = false
        }
    }
    
    func hideLoading() {
        DispatchQueue.main.async { [weak self] in
            self?.spinner.stopAnimating()
            self?.spinnerBackgroundView?.isHidden = true
            self?.view.isUserInteractionEnabled = true
        }
    }
    
    func showAlert(title: String = "Error", message: String, completion: (() -> Void)? = nil) {
        DispatchQueue.main.async { [weak self] in
            let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                completion?()
            })
            self?.present(alert, animated: true)
        }
    }
    
    func showSuccessMessage(_ message: String, completion: (() -> Void)? = nil) {
        DispatchQueue.main.async { [weak self] in
            let alert = UIAlertController(title: "Success", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                completion?()
            })
            self?.present(alert, animated: true)
        }
    }
}

// MARK: - Extensions
extension BaseViewController {
    
    func UIColorFromRGB(rgbValue: UInt) -> UIColor {
        return UIColor(
            red: CGFloat((rgbValue & 0xFF0000) >> 16) / 255.0,
            green: CGFloat((rgbValue & 0x00FF00) >> 8) / 255.0,
            blue: CGFloat(rgbValue & 0x0000FF) / 255.0,
            alpha: CGFloat(1.0)
        )
    }
    
    func formattedDate(_ date: Date?) -> String? {
        guard let date = date else { return nil }
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MMMM dd, yyyy"
        return dateFormatter.string(from: date)
    }
    
    func formattedDateString(_ dateString: String?) -> String? {
        guard let dateString = dateString else { return nil }
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
        
        if let date = inputFormatter.date(from: dateString) {
            return formattedDate(date)
        }
        return dateString
    }
}
