@main
struct TimerAlertTests {
  static func main() throws {
    let deadline = Int(Date().timeIntervalSince1970) + 180
    let ids = [
      "denoti.timer.1.20261218", "denoti.timer.1.20261218.15", "denoti.timer.area.20261218.d29yaw",
    ]
    let routes = ["task:20261218:1", "task:20261218:1", "journal:20261218"]
    let rows = ids.map {
      ["id": $0, "deadline": deadline, "body": "Time is up", "sound": "silent"] as [String: Any]
    }
    let items = try Alert.parse(["alerts": rows], cycle: false)
    precondition(items.count == 3)
    for (index, item) in items.enumerated() {
      precondition(Alert.isPlanner(item.id))
      precondition(Alert.destination(for: item.id) == routes[index])
      precondition(item.matches(item.request))
      precondition(item.request.content.sound == nil)
      precondition(item.trigger.nextTriggerDate() == Date(timeIntervalSince1970: TimeInterval(deadline)))
      var update = rows[index]
      update["deadline"] = deadline + 1
      let next = try Alert.parse(["alerts": [update]], cycle: false)[0]
      precondition(!next.matches(item.request))
      update["sound"] = "system"
      let sound = try Alert.parse(["alerts": [update]], cycle: false)[0]
      precondition(sound.request.content.sound != nil)
      precondition(!sound.matches(next.request))
    }
    precondition((try? Alert.parse(["alerts": rows + rows], cycle: false)) == nil)
    precondition(!Alert.isPlanner("denoti.alarm.1.20261218"))
    let limitID = "denoti.app-limit.\(UUID().uuidString)"
    precondition(!Alert.isPlanner(limitID))
    let warning = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
    for trigger in [nil, warning] {
      let request = UNNotificationRequest(identifier: limitID, content: UNMutableNotificationContent(), trigger: trigger)
      precondition(Alert.destination(for: request) == "apps")
    }
    precondition(Alert.destination(for: UNNotificationRequest(
      identifier: ids[0], content: UNMutableNotificationContent(), trigger: nil)) == nil)
    for malformed in [
      "denoti.timer.1.20261218.0", "denoti.timer.area.20261218.", "denoti.timer.area.20261218.bad%",
      "denoti.timer.", "denoti.timer.0.20261218", "denoti.timer.1.20260231", "denoti.alarm.1.20261218",
    ] {
      var row = rows[0]
      row["id"] = malformed
      precondition(Alert.destination(for: malformed) == nil)
      precondition((try? Alert.parse(["alerts": [row]], cycle: false)) == nil)
    }
    let regular: [String: Any] = [
      "id": "denoti.plan.1.20261218", "date": [2026, 12, 18, 10, 55], "body": "Task",
    ]
    let task = try Alert.parse(["alerts": [regular]], cycle: false)[0]
    precondition(Alert.destination(for: task.id) == "task:20261218:1")
    precondition(Alert.destination(for: task.request) == "task:20261218:1")
    precondition(task.matches(task.request))
    print("PASS timer alert routing, triggers, replacement and sound settings")
  }
}
