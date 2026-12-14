import SwiftUI

extension Binding where Value == Int {
    init(const: Int) {
        self.init {
            const
        } set: { _ in
            
        }
        
    }
}

extension Binding where Value == Bool {
    init(const: Bool) {
        self.init {
            const
        } set: { _ in
            
        }
    }
}
