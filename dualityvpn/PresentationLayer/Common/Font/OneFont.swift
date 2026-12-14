import SwiftUI

    struct OneText: View {
    
    let text: String
    let style: OneStyle
    
    var body: some View {
        Text(text)
            .font(style.font)
    }
}

enum OneStyle {
    case header
    case headerMRegular
    case headerTimerXL
    case headerXLRegular
    case headerXLBold
    case headerXLSemiBold
    case captureRegular
    case bodyRegular
    case openSansRegular10
    case openSansRegular14
    case openSansBold14
    case openSansBold16
    case spacemonoBold12
    case spaceMonoBold14
    case spaceMonoRegular15
    case spaceMonoRegular18
    case spaceMonoRegular20
    case spaceMonoBold15
    case spaceMonoBold20
    case titleBold
    case logo
    case base
    case section
    case price
    case openSansSemiBold
    case openSansSemiBold12
    case openSansSemiBold14
    case openSansSemiBold21
    case openSansSemiBold24
    case openSansSemiBold65
    
    
    var font: Font? {
        switch self {
        case .header:
            return .custom("OpenSans-Medium", size: 18)
        case .headerXLRegular:
            return Font.system(.headline, design: .monospaced)
        case .headerXLBold:
            return .custom("SpaceMono-Bold", size: 24)
        case .headerXLSemiBold:
            return .custom("OpenSans-SemiBold", size: 46)
        case .headerTimerXL:
            return .custom("SpaceMono-Bold", size: 32)
        case .spacemonoBold12:
            return .custom("SpaceMono-Bold", size: 12)
        case .headerMRegular:
            return .custom("OpenSans-Regular", size: 18)
        case .captureRegular:
            return .custom("OpenSans-Regular", size: 12)
        case .openSansRegular10:
            return .custom("OpenSans-Regular", size: 10)
        case .openSansRegular14:
            return .custom("OpenSans-Regular", size: 14)
        case .bodyRegular:
            return .custom("OpenSans-Regular", size: 16)
        case .spaceMonoRegular15:
            return .custom("SpaceMono-Regular", size: 15)
        case .spaceMonoRegular18:
            return .custom("SpaceMono-Regular", size: 18)
        case .spaceMonoRegular20:
            return .custom("SpaceMono-Regular", size: 20)
        case .spaceMonoBold15:
            return .custom("SpaceMono-Bold", size: 15)
        case .spaceMonoBold14:
            return .custom("SpaceMono-Bold", size: 14)
        case .spaceMonoBold20:
            return .custom("SpaceMono-Bold", size: 20)
        case .logo:
            return .custom("SpaceMono-Bold", size: 48)
        case .titleBold:
            return .custom("SpaceMono-Bold", size: 40)
        case .base:
            return .custom("OpenSans-Medium", size: 20)
        case .section:
            return .custom("OpenSans-Bold", size: 20)
        case .openSansBold14:
            return .custom("OpenSans-Bold", size: 14)
        case .openSansBold16:
            return .custom("OpenSans-Bold", size: 16)
        case .price:
            return .custom("SpaceMono-Bold", size: 24)
        case .openSansSemiBold: 
            return .custom("OpenSans-SemiBold", size: 16)
        case .openSansSemiBold12:
            return .custom("OpenSans-SemiBold", size: 12)
        case .openSansSemiBold14:
            return .custom("OpenSans-SemiBold", size: 14)
        case .openSansSemiBold21:
            return .custom("OpenSans-SemiBold", size: 21)
        case .openSansSemiBold24:
            return .custom("OpenSans-SemiBold", size: 24)
        case .openSansSemiBold65:
            return .custom("OpenSans-SemiBold", size: 65)
        }
    }
}
