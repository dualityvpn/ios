import Foundation

protocol ServerRepositoryProtocol {
    var servers: [RemoteVPNServer] { get }
    var serversPublisher: Published<[RemoteVPNServer]>.Publisher { get }
    
    func updateServers() async throws
}

final class ServerRepository: ServerRepositoryProtocol {
    
    var serversPublisher: Published<[RemoteVPNServer]>.Publisher { $servers }
    @Published var servers: [RemoteVPNServer] = []
    
    private let serverService: ServerServiceProtocol
    
    init(serverService: ServerServiceProtocol) {
        self.serverService = serverService
        
        Task {
           try? await updateServers()
        }
    }
    func updateServers() async throws {
        do {
            try await servers = serverService.getServersAvailability()
        } catch {
            throw error
        }
    }
}
