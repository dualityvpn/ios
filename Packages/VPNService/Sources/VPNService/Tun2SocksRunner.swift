import Tun2SocksKit
import CoreLayer
import os

final class Tun2SocksRunner {
    private let logger: Logger

    /// Optional error surface. Wired from `TunnelSettings.errorHandler` so a
    /// non-zero exit from the hev-socks5 tunnel loop is reported to the app
    /// instead of crashing the whole NE extension.
    private let errorHandler: ((CoreLayer.TargetMessage) -> Void)?

    init(logger: Logger, errorHandler: ((CoreLayer.TargetMessage) -> Void)? = nil) {
        self.logger = logger
        self.errorHandler = errorHandler
    }

    func start(mtu: Int, port: Int) async throws {
        let socks5Config = """
        tunnel:
          mtu: \(mtu)

        socks5:
          port: \(port)
          address: 127.0.0.1
          udp: 'udp'

        misc:
          task-stack-size: 20480
          connect-timeout: 5000
          read-write-timeout: 60000
          log-file: stderr
          log-level: info
          limit-nofile: 65535
        """

        // `run` executes `hev_socks5_tunnel_main` on a background queue and invokes
        // this completion when the tunnel loop EXITS. code == 0 is a clean shutdown
        // (e.g. our own `quit()` during a network-switch restart); any non-zero code
        // is an abnormal exit.
        //
        // Previously this called `fatalError()` on a non-zero code, which crashed the
        // entire packet-tunnel extension. On a restart (network switch) the previous
        // `Socks5Tunnel.quit()` may not have fully torn down before `run()` is called
        // again, so `run()` can legitimately return non-zero — turning a recoverable
        // hiccup into a hard crash of the NE process. Instead we log it and surface it
        // through the existing non-fatal error path, letting the caller (restartStack)
        // recover.
        Socks5Tunnel.run(withConfig: .string(content: socks5Config)) { [logger, errorHandler] code in
            guard code != 0 else { return }

            logger.error("tun2socks exited with non-zero code \(code, privacy: .public)")
            nonFatalError(message: "tun2socks exited with code \(code)", info: ["code": "\(code)"])
            errorHandler?(
                .init(status: .error(title: nil, errorMessage: "tun2socks exited with code \(code)"))
            )
        }
    }

    func stop() {
        Socks5Tunnel.quit()
    }
}
