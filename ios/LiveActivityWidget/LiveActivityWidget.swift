import ActivityKit
import SwiftUI
import WidgetKit

@main
struct LiveActivityWidgetBundle: WidgetBundle {
  var body: some Widget {
    LiveActivityWidget()
  }
}

struct LiveActivityWidget: Widget {
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: LiveActivityAttributes.self) { context in
      let state = context.state
      let completed = isCompleted(state: state)
      let tint = statusTint(for: state)

      LockScreenDeliveryView(state: state, tint: tint, isCompleted: completed)
        .widgetURL(URL(string: "myapp://detail/\(state.step)"))
        .activityBackgroundTint(.black.opacity(0.42))
        .activitySystemActionForegroundColor(tint)
    } dynamicIsland: { context in
      let state = context.state
      let completed = isCompleted(state: state)
      let tint = statusTint(for: state)
      let progress = completed ? 1.0 : clampProgress(state.progress)

      return DynamicIsland {
        DynamicIslandExpandedRegion(.center) {
          ExpandedDeliveryView(
            state: state,
            tint: tint,
            progress: progress,
            isCompleted: completed
          )
        }
      } compactLeading: {
        ProgressRingView(
          progress: progress,
          tint: tint,
          lineWidth: 3,
          size: 24,
          showRobot: true
        )
      } compactTrailing: {
        Image(systemName: statusSymbol(for: state.step, isCompleted: completed))
          .font(.system(size: 14, weight: .semibold))
          .symbolRenderingMode(.hierarchical)
          .foregroundStyle(tint)
      } minimal: {
        ProgressRingView(
          progress: progress,
          tint: tint,
          lineWidth: 2.8,
          size: 18,
          showRobot: false
        )
      }
      .widgetURL(URL(string: "myapp://detail/\(state.step)"))
      .keylineTint(tint)
    }
  }

  private func isCompleted(state: LiveActivityAttributes.ContentState) -> Bool {
    state.step >= 4 || state.progress >= 1.0
  }

  private func statusTint(for state: LiveActivityAttributes.ContentState) -> Color {
    if state.batteryLevel < 0.2 {
      return .red
    }
    if isCompleted(state: state) {
      return Color(red: 0.20, green: 0.94, blue: 0.52)
    }
    if state.step == 1 {
      return .cyan
    }
    return .orange
  }

  private func statusSymbol(for step: Int, isCompleted: Bool) -> String {
    if isCompleted {
      return "checkmark.circle.fill"
    }

    switch step {
    case 1:
      return "shippingbox.fill"
    case 2, 3:
      return "location.fill"
    default:
      return "checkmark.circle.fill"
    }
  }
}

private struct LockScreenDeliveryView: View {
  let state: LiveActivityAttributes.ContentState
  let tint: Color
  let isCompleted: Bool

  var body: some View {
    GeometryReader { proxy in
      let ringSize = min(max(proxy.size.width * 0.28, 68), 96)
      let progress = isCompleted ? 1.0 : clampProgress(state.progress)

      VStack(alignment: .leading, spacing: 10) {
        Text("🤖 Robot Delivery")
          .font(.caption)
          .foregroundStyle(.secondary)

        HStack(alignment: .center, spacing: 12) {
          ProgressRingView(
            progress: progress,
            tint: tint,
            lineWidth: 7,
            size: ringSize,
            showRobot: true
          )

          VStack(alignment: .leading, spacing: 4) {
            Text(isCompleted ? "Delivery Completed" : state.title)
              .font(.headline)
              .foregroundStyle(.white)
              .lineLimit(1)

            Text("Floor \(state.floorFrom) → Floor \(state.floorTo)")
              .font(.subheadline)
              .foregroundStyle(.white.opacity(0.85))
              .lineLimit(1)

            Text(
              isCompleted
                ? "Package successfully delivered"
                : state.description
            )
            .font(.caption)
            .foregroundStyle(.white.opacity(0.74))
            .lineLimit(2)
          }
        }

        ProgressView(value: progress)
          .progressViewStyle(.linear)
          .tint(tint)

        HStack(spacing: 8) {
          Image(systemName: batterySymbol(for: state.batteryLevel))
            .foregroundStyle(batteryColor(for: state.batteryLevel))
          Text("\(batteryPercent(for: state.batteryLevel))%")
            .font(.caption.monospacedDigit())
            .foregroundStyle(.white.opacity(0.9))

          Spacer()

          Text(isCompleted ? "Completed" : "ETA \(max(0, state.etaSeconds))s")
            .font(.caption.monospacedDigit())
            .foregroundStyle(isCompleted ? tint : .white.opacity(0.9))
        }
      }
      .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
      .padding(12)
      .background(
        RoundedRectangle(cornerRadius: 18, style: .continuous)
          .fill(Color.black.opacity(0.35))
      )
    }
    .frame(minHeight: 148, maxHeight: 170)
    .animation(.easeInOut(duration: 0.25), value: isCompleted)
  }
}

private struct ExpandedDeliveryView: View {
  let state: LiveActivityAttributes.ContentState
  let tint: Color
  let progress: Double
  let isCompleted: Bool

  var body: some View {
    VStack(spacing: 8) {
      ProgressRingView(
        progress: progress,
        tint: tint,
        lineWidth: 6,
        size: 74,
        showRobot: true
      )

      Text(isCompleted ? "Delivery Completed" : state.title)
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(.white)
        .lineLimit(1)

      Text("Floor \(state.floorFrom) → Floor \(state.floorTo)")
        .font(.caption2)
        .foregroundStyle(.white.opacity(0.72))
        .lineLimit(1)
    }
    .frame(maxWidth: .infinity)
    .padding(.top, 6)
    .animation(.easeInOut(duration: 0.25), value: progress)
    .animation(.easeInOut(duration: 0.25), value: isCompleted)
  }
}

private struct ProgressRingView: View {
  let progress: Double
  let tint: Color
  let lineWidth: CGFloat
  let size: CGFloat
  let showRobot: Bool

  var body: some View {
    let clampedProgress = clampProgress(progress)

    ZStack {
      Circle()
        .stroke(tint.opacity(0.22), lineWidth: lineWidth)

      Circle()
        .trim(from: 0, to: clampedProgress)
        .stroke(tint, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
        .rotationEffect(.degrees(-90))
        .shadow(color: tint.opacity(0.6), radius: 4)

      if showRobot {
        Text("🤖")
          .font(.system(size: size * 0.42))
      }
    }
    .frame(width: size, height: size)
    .animation(.easeInOut(duration: 0.35), value: clampedProgress)
  }
}

private func clampProgress(_ value: Double) -> Double {
  max(0.0, min(1.0, value))
}

private func batteryPercent(for batteryLevel: Double) -> Int {
  Int((max(0.0, min(1.0, batteryLevel)) * 100.0).rounded())
}

private func batteryColor(for batteryLevel: Double) -> Color {
  batteryLevel < 0.2 ? .red : .green
}

private func batterySymbol(for batteryLevel: Double) -> String {
  if batteryLevel < 0.2 {
    return "battery.0"
  }
  if batteryLevel < 0.45 {
    return "battery.25"
  }
  if batteryLevel < 0.7 {
    return "battery.50"
  }
  if batteryLevel < 0.9 {
    return "battery.75"
  }
  return "battery.100"
}
