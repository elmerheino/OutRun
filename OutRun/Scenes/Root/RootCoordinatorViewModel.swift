//
//  RootViewModel.swift
//
//  OutRun
//  Copyright (C) 2022 Tim Fraedrich <timfraedrich@icloud.com>
//
//  This program is free software: you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation, either version 3 of the License, or
//  (at your option) any later version.
//
//  This program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU General Public License for more details.
//
//  You should have received a copy of the GNU General Public License
//  along with this program.  If not, see <http://www.gnu.org/licenses/>.
//

import Foundation
import Combine

class RootCoordinatorViewModel: ObservableObject {
    
    private var cancellables: [AnyCancellable] = []
    
    @Published private(set) var rootState: RootState
    
    @Published private(set) var setupCoordinatorViewModel = SetupCoordinatorViewModel()
    
    init() {
        self.rootState = RootState(isAppSetUp: UserPreferences.isSetUp.value)
        UserPreferences.isSetUp.publisher
            .map { RootState(isAppSetUp: $0) }
            .removeDuplicates()
            .sink { [weak self] newState in
                guard let self else { return }
                if newState == .setup {
                    // start the setup from the beginning, e.g. after all data was deleted
                    self.setupCoordinatorViewModel = SetupCoordinatorViewModel()
                }
                self.rootState = newState
            }
            .store(in: &cancellables)
    }
    
    enum RootState {
        case setup
        case main
        
        init(isAppSetUp: Bool) {
            self = isAppSetUp ? .main : .setup
        }
    }
}
