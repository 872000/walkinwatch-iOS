enum Config {
  enum REST {
#if DEBUG
    static let host = "localhost"
    static let port = 3000
    static let scheme = "http"
#else
    static let host = "production-host.com"
    static let port = 443
    static let scheme = "https"
#endif
    
    static var baseURL: String {
      "\(scheme)://\(host):\(port)/api"
    }

    static let defaultClinicId = "default-clinic"
  }
  
  enum WebSocket {
#if DEBUG
    static let host = "localhost"
    static let port = 3001
    static let path = "/ws"
#else
    static let host = "production-host.com"
    static let port = 443
    static let path = "/ws"
#endif
  }
}
