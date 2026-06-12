//
//  EmployeesViewModel.swift
//  CodeChallenge
//  Created by DA MAC M1 157 on 2023/11/10.

import Foundation

protocol EmployeesDelegate: BaseDelegate {
    func dataReceived()
}

class EmployeesViewModel {
    
    var service: ServiceCallsProtocol
    var selectedEmployee: Employee?
    
    private(set) var employees: [Employee]?
    private weak var delegate: EmployeesDelegate?
     var userInfo: UserInfo
    
    init(delegate: EmployeesDelegate?, service: ServiceCallsProtocol, userInfo: UserInfo) {
        self.service = service
        self.delegate = delegate
        self.userInfo = userInfo
    }
    
    func fetchEmployees() {
        
        self.delegate?.showLoadingIndicator()
        
        DispatchQueue.global(qos: .background).async {  [weak self] in
            
            let result = self?.service.fetchEmployees()
            
            print(result!)
            
            DispatchQueue.main.async {
                switch result {
                case .success(let data):
                    print("✅ Received \(data.data?.count ?? 0) employees")
                    self?.employees = data.data
                    DispatchQueue.main.async {
                        self?.delegate?.hideLoadingIndicator()
                        self?.delegate?.dataReceived()  // 🔥 This triggers table reload
                    }
                    
                case .failure(let error):
                    
                        self?.delegate?.hideLoadingIndicator()
                        self?.delegate?.showError(error: error)
                    print(error.localizedDescription)
                
                    
                case .none:
                    break
                }
            }
        }
        
    }
}
