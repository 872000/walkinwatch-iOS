//
//  WebSocketClient.swift
//  walkinwatch-ios
//
//  Created by Marcin Koziel on 2024-11-27.
//

import Foundation

enum WebSocketError: Error {
  case invalidURL
  case connectionFailed(Error)
  case messageSendFailed(Error)
}

protocol WebSocketClientDelegate: AnyObject {
  func webSocketDidConnect()
  func webSocketDidDisconnect(error: Error?)
  func webSocketDidReceiveMessage(_ message: String)
}

class WebSocketClient: NSObject, URLSessionWebSocketDelegate {
  private var webSocket: URLSessionWebSocketTask?
  private var session: URLSession?
  private let url: URL
  var isConnected = false
  private var shouldReconnect: Bool
  private var reconnectAttemptCount = 0
  private var pingTimer: Timer?
  
  weak var delegate: WebSocketClientDelegate?
  
  init(host: String, port: Int, path: String, shouldReconnect: Bool = true) throws {
    guard let url = URL(string: "ws://\(host):\(port)\(path)") else {
      throw WebSocketError.invalidURL
    }
    self.url = url
    self.shouldReconnect = shouldReconnect
    super.init()
    
    setupSession()
  }
  
  private func setupSession() {
    session = URLSession(configuration: .default, delegate: self, delegateQueue: OperationQueue())
    connect()
  }
  
  func connect() {
    NSLog("🔄 Attempting to connect to WebSocket at \(url)")
    webSocket = session?.webSocketTask(with: url)
    webSocket?.resume()
    setupPingTimer()
    receiveMessage()
  }
  
  private func setupPingTimer() {
    pingTimer?.invalidate()
    pingTimer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in
      self?.ping()
    }
  }
  
  private func ping() {
    webSocket?.sendPing { [weak self] error in
      if let error = error {
        NSLog("❌ Ping failed: \(error.localizedDescription)")
        self?.handleDisconnection(error: error)
      }
    }
  }
  
  private func receiveMessage() {
    webSocket?.receive { [weak self] result in
      switch result {
      case .success(let message):
        switch message {
        case .string(let text):
          self?.delegate?.webSocketDidReceiveMessage(text)
        case .data(let data):
          if let text = String(data: data, encoding: .utf8) {
            self?.delegate?.webSocketDidReceiveMessage(text)
          }
        @unknown default:
          break
        }
        self?.receiveMessage()
        
      case .failure(let error):
        self?.handleDisconnection(error: error)
      }
    }
  }
  
  func send(event: String, data: [String: Any]) {
    let message = ["event": event, "data": data] as [String : Any]
    guard let jsonData = try? JSONSerialization.data(withJSONObject: message),
          let jsonString = String(data: jsonData, encoding: .utf8) else {
      return
    }
    
    webSocket?.send(.string(jsonString)) { [weak self] error in
      if let error = error {
        self?.handleDisconnection(error: error)
      }
    }
  }
  
  private func handleDisconnection(error: Error) {
    isConnected = false
    NSLog("❌ WebSocket disconnected: \(error.localizedDescription)")
    delegate?.webSocketDidDisconnect(error: error)
    
    if shouldReconnect {
      NSLog("🔄 Scheduling reconnection...")
      scheduleReconnection()
    }
  }
  
  private func scheduleReconnection() {
    let delay = min(pow(2.0, Double(reconnectAttemptCount)), 30.0)
    reconnectAttemptCount += 1
    
    NSLog("🔄 Attempting to reconnect in \(delay) seconds (attempt #\(reconnectAttemptCount))")
    DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
      self?.connect()
    }
  }
  
  func disconnect() {
    pingTimer?.invalidate()
    pingTimer = nil
    webSocket?.cancel(with: .goingAway, reason: nil)
    webSocket = nil
    isConnected = false
  }
  
  // MARK: - URLSessionWebSocketDelegate
  
  func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask, didOpenWithProtocol protocol: String?) {
    isConnected = true
    reconnectAttemptCount = 0
    print("WebSocket successfully connected to \(url)")
    delegate?.webSocketDidConnect()
  }
  
  func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask, didCloseWith closeCode: URLSessionWebSocketTask.CloseCode, reason: Data?) {
    isConnected = false
    let error = NSError(domain: "WebSocket", code: Int(closeCode.rawValue), userInfo: nil)
    handleDisconnection(error: error)
  }
}
