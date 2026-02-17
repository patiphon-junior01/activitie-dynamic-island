import ActivityKit

struct LiveActivityAttributes: ActivityAttributes {
  public struct ContentState: Codable, Hashable {
    var step: Int
    var title: String
    var description: String
    var floorFrom: Int
    var floorTo: Int
    var etaSeconds: Int
    var batteryLevel: Double
    var progress: Double
  }
}
