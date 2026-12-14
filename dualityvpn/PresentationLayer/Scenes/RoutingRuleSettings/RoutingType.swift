enum RoutingType {
    case exclusion, direction
    
    var title: String {
        switch self {
        case .exclusion:
            Loc.CustomRouting.Bypass.title
        case .direction:
            Loc.CustomRouting.Direction.title
        }
    }
}
