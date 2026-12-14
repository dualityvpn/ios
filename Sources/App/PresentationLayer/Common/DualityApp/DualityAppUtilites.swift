import Foundation
#if os(iOS)
import UIKit
#endif

final class DualityAppUtilites {
    static func endEditing() {
#if os(iOS)
        UIApplication.shared.endEditing()
#endif
    }
}
