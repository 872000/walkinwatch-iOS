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
    
    private static var baseHostURL: String {
      "\(scheme)://\(host):\(port)"
    }

    static var baseURL: String {
      "\(baseHostURL)/api"
    }

    static var apiBaseURL: String { baseURL }

    static var resourceBaseURL: String { baseHostURL }

    static let defaultClinicId = "default-clinic"
    static let allClinicsToken = "all"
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
  
  enum Appointments {
    static let defaultBookingHorizonDays = 30
    static let quickSelectDays = 7
    static let defaultDurationMinutes = 30
  }
}
