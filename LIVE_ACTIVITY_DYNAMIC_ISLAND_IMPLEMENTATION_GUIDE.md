# LIVE_ACTIVITY_DYNAMIC_ISLAND_IMPLEMENTATION_GUIDE

เอกสารนี้เป็นคู่มือเชิงเทคนิคสำหรับการพัฒนา `Live Activity + Dynamic Island` ร่วมกับ Flutter และ iOS ActivityKit โดยอ้างอิงโครงสร้างและแนวทางที่ใช้ได้จริงในโปรเจกต์ปัจจุบัน

## ภาพรวมสถาปัตยกรรม (Architecture Overview)

ระบบแบ่งเป็น 2 ฝั่งหลักที่สื่อสารกันผ่าน MethodChannel

- ฝั่ง Flutter: จัดการสถานะภารกิจ, ควบคุมเวลา, เรนเดอร์ UI หลักของแอป, เล่นเสียงใน foreground
- ฝั่ง iOS Native: สร้างและอัปเดต Live Activity, เรนเดอร์ Lock Screen และ Dynamic Island, ยิง local notification เมื่อแอปอยู่ background/terminated
- ช่องสื่อสารหลัก: `FlutterMethodChannel("live_activity")`
- แหล่งข้อมูลสถานะเดียวกัน: `LabStatus` ที่ serialize เป็น JSON แล้วส่งเข้า Swift

ภาพรวมการไหลของข้อมูล

- Flutter Controller เปลี่ยน state ทุก tick
- Flutter Service ส่ง `start/update/end` ไป iOS
- AppDelegate รับ method แล้วเรียก ActivityKit API
- Widget Extension อ่าน `ContentState` แล้ววาด Live Activity UI
- เมื่อ mission completed
- Foreground: Flutter เล่น loop sound + haptic
- Background/Terminated: iOS ส่ง local notification แบบ time-sensitive + custom sound

---

# ส่วนที่ 1

# 🧩 การสร้าง Dynamic Island + Live Activity แบบ Step-by-Step (ละเอียดจริง)

## 1. บทนำ

### Live Activity คืออะไร

- Live Activity คือการแสดงข้อมูลอัปเดตแบบเรียลไทม์บน Lock Screen และ Dynamic Island
- ใช้สำหรับงานที่มีช่วงเวลาและความคืบหน้า เช่น เดลิเวอรี่, การเดินทาง, งานติดตามสถานะ
- ข้อมูลถูกควบคุมโดย ActivityKit ผ่าน `ActivityAttributes` และ `ContentState`

### Dynamic Island คืออะไร

- Dynamic Island คือพื้นที่แสดงผลแบบย่อ/ขยายบน iPhone ที่รองรับฮาร์ดแวร์รุ่นที่มี island
- รองรับหลายโหมด
- Expanded
- CompactLeading
- CompactTrailing
- Minimal

### ทำงานอย่างไรใน iOS

- แอป native เรียก `Activity.request()` เพื่อเริ่ม Live Activity
- อัปเดตด้วย `activity.update(...)`
- จบด้วย `activity.end(...)`
- Widget Extension เรนเดอร์ตาม `ContentState` ที่ส่งมา

### ข้อจำกัดของ ActivityKit

- ไม่รองรับ full-screen takeover แบบหน้าจอระบบโทรเข้า
- interaction จำกัด ไม่สามารถทำปุ่มที่ execute logic ได้ตรงจาก Live Activity เหมือน in-app UI
- animation ที่หนักหรือ infinite animation ไม่แนะนำและอาจเกิด layout/energy issue
- อายุ Live Activity มีข้อจำกัดตามนโยบายระบบ

### ความแตกต่างระหว่าง Local Update กับ Push Update

| หัวข้อ | Local Update | Push Update |
|---|---|---|
| แหล่งอัปเดต | จากตัวแอปบนเครื่อง | จากเซิร์ฟเวอร์ผ่าน APNs |
| ตอนแอปโดน kill | อัปเดตไม่ได้ | อัปเดตได้ถ้ามี push token |
| ความซับซ้อน | ต่ำ | สูง (ต้องมี backend + APNs flow) |
| เหมาะกับ | prototype/lab | production real-time |

---

## 2. การเตรียมโปรเจค Flutter

### 2.1 สร้างโปรเจค

```bash
flutter create lab
cd lab
```

### 2.2 เพิ่ม dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  flutter_riverpod: ^2.6.1
  go_router: ^16.2.1
  freezed_annotation: ^3.1.0
  json_annotation: ^4.10.0
  audioplayers: ^6.5.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  build_runner: ^2.6.0
  freezed: ^3.2.3
  json_serializable: ^6.11.1

flutter:
  uses-material-design: true
  assets:
    - assets/audio/delivery_complete.mp3
```

คำสั่งที่ต้องรัน

```bash
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

### 2.3 โครงสร้างโฟลเดอร์ที่แนะนำ

```text
lib/
├── main.dart
├── router/
│   └── app_router.dart
└── features/
    └── lab/
        ├── model/
        │   ├── lab_status.dart
        │   ├── lab_status.freezed.dart
        │   └── lab_status.g.dart
        ├── controller/
        │   └── lab_controller.dart
        ├── pages/
        │   ├── home_page.dart
        │   └── detail_page.dart
        └── services/
            ├── live_activity_service.dart
            └── sound_service.dart
```

### 2.4 การตั้งค่า minimum iOS version 16.1+

ต้องตั้งทั้งฝั่ง app target และ widget extension

- `ios/Runner.xcodeproj/project.pbxproj` ตั้ง `IPHONEOS_DEPLOYMENT_TARGET = 16.1`
- Widget target ต้องใช้ 16.1 ขึ้นไปเช่นกัน
- เปิด `NSSupportsLiveActivities` ใน Info.plist ที่เกี่ยวข้อง

---

## 3. การสร้างฝั่ง Flutter

### 3.1 Model (Freezed)

ไฟล์หลัก: `lib/features/lab/model/lab_status.dart`

โครงสร้าง `LabStatus` ที่ใช้ในระบบ

- `step` (int)
- `title` (String)
- `description` (String)
- `floorFrom` (int)
- `floorTo` (int)
- `etaSeconds` (int)
- `batteryLevel` (double)
- `progress` (double)

ตัวอย่างโค้ด

```dart
@freezed
abstract class LabStatus with _$LabStatus {
  const factory LabStatus({
    required int step,
    required String title,
    required String description,
    required int floorFrom,
    required int floorTo,
    required int etaSeconds,
    required double batteryLevel,
    required double progress,
  }) = _LabStatus;

  factory LabStatus.fromJson(Map<String, dynamic> json) =>
      _$LabStatusFromJson(json);
}
```

เหตุผลที่ใช้ Freezed

- immutable model ป้องกัน state mutation ที่ไม่ตั้งใจ
- ได้ `copyWith`, equality, JSON serialization
- ส่งข้อมูลเข้า MethodChannel ได้ด้วย `toJson()`

การ generate

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 3.2 Controller (Riverpod)

ไฟล์หลัก: `lib/features/lab/controller/lab_controller.dart`

หลักการทำงาน

- ใช้ `StateNotifier<LabStatus?>`
- เริ่ม mission ด้วย `deployNewMission()`
- อัปเดตสถานะทุก tick ด้วย `Timer.periodic`
- ส่ง state ไป iOS ทุกรอบผ่าน service
- จบ mission แล้วเรียก end activity

จุดที่ต้องมีเพื่อความเสถียร

- guard ป้องกัน duplicate timer
- guard ป้องกัน re-entrant update (`_isTicking`)
- เก็บ `_lastMission` เพื่อเปิด detail ได้แม้ mission จบแล้ว
- มี `resetMission()` และ `deployNewMission()` แยกชัดเจน

ตัวอย่าง pattern ป้องกัน timer ซ้ำ

```dart
await _stopTimer();
_timer = Timer.periodic(_tickDuration, (_) {
  unawaited(_onTick());
});
```

### 3.3 MethodChannel Service

ไฟล์หลัก: `lib/features/lab/services/live_activity_service.dart`

แนวทาง

- สร้าง channel เดียวชื่อ `live_activity`
- มี method `start`, `update`, `end`
- payload เป็น `Map<String, dynamic>` จาก `status.toJson()`

ตัวอย่างโค้ด

```dart
static const MethodChannel _channel = MethodChannel('live_activity');

Future<void> start(LabStatus status) => _invoke('start', status.toJson());
Future<void> update(LabStatus status) => _invoke('update', status.toJson());
Future<void> end(LabStatus status) => _invoke('end', status.toJson());
```

การ handle exception

- จับ `MissingPluginException` สำหรับ platform ที่ไม่รองรับ
- จับ `PlatformException` แล้ว log เพื่อ trace native error

### 3.4 Router (GoRouter)

ไฟล์หลัก: `lib/router/app_router.dart`

ต้องรองรับ

- route หลัก `/`
- route detail `/detail/:step`
- deep link scheme `myapp://detail/:step`

ตัวอย่าง redirect deep link

```dart
redirect: (context, state) {
  final uri = state.uri;
  if (uri.scheme == 'myapp' && uri.host == 'detail' && uri.pathSegments.isNotEmpty) {
    final step = int.tryParse(uri.pathSegments.first);
    if (step != null) return '/detail/$step';
  }
  return null;
}
```

การ sync state เมื่อเปิดจาก notification

- parse `step` จาก path
- ให้ DetailPage ดึงข้อมูลผ่าน `detailStatusForStep(step)`
- ถ้า mission จบหรือไม่มี active state ยังแสดง last result ได้

### 3.5 File-Level Breakdown

| ไฟล์ | หน้าที่ |
|---|---|
| `lib/main.dart` | ตั้งค่า MaterialApp.router และธีมหลัก |
| `lib/router/app_router.dart` | route + deep link mapping |
| `lib/features/lab/model/lab_status.dart` | domain model + helper logic (progress/battery/eta) |
| `lib/features/lab/controller/lab_controller.dart` | orchestration state + timer + native trigger |
| `lib/features/lab/services/live_activity_service.dart` | MethodChannel bridge ไป iOS |
| `lib/features/lab/services/sound_service.dart` | foreground alarm loop control |
| `lib/features/lab/pages/home_page.dart` | deploy UI + mission overview |
| `lib/features/lab/pages/detail_page.dart` | command center detail + stop alarm |
| `ios/Shared/LiveActivityAttributes.swift` | shared ActivityAttributes + ContentState |
| `ios/LiveActivityWidget/LiveActivityWidget.swift` | Lock Screen + Dynamic Island UI |
| `ios/Runner/AppDelegate.swift` | start/update/end activity + local notification |
| `ios/Runner/Info.plist` | URL scheme + Live Activity capability |

---

## 4. การสร้าง Live Activity ฝั่ง iOS

### 4.1 สร้าง Widget Extension

ขั้นตอน

1. เปิดโปรเจค `ios/Runner.xcworkspace` ใน Xcode
2. เลือก `File > New > Target...`
3. เลือก `Widget Extension`
4. ติ๊ก `Include Live Activity`
5. ตั้ง Deployment Target เป็น iOS 16.1+

ผลลัพธ์ที่ต้องมี

- target ใหม่ เช่น `LiveActivityWidget`
- ไฟล์ `LiveActivityWidget.swift`
- Info.plist ของ extension

### 4.2 สร้าง ActivityAttributes

ไฟล์: `ios/Shared/LiveActivityAttributes.swift`

```swift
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
```

อธิบาย

- `ActivityAttributes` คือ schema หลักของ activity
- `ContentState` คือข้อมูลที่เปลี่ยนแปลงระหว่างอายุการทำงานของ activity
- `Codable` จำเป็นสำหรับการ serialize/transport state
- `Hashable` จำเป็นสำหรับ SwiftUI diffing และ state identity

### 4.3 สร้าง LiveActivityWidget.swift

ไฟล์: `ios/LiveActivityWidget/LiveActivityWidget.swift`

ส่วนสำคัญ

- `ActivityConfiguration(for: LiveActivityAttributes.self)`
- Lock Screen view ที่จัด spacing ชัดเจนและใช้ `GeometryReader` กัน layout overflow
- Dynamic Island ทั้ง 4 mode

Expanded

- แสดงวงกลม progress
- icon robot ตรงกลาง
- status และ route

CompactLeading

- ring ขนาดเล็ก + robot

CompactTrailing

- status symbol ตาม state

Minimal

- tiny ring

ตัวอย่าง progress ring

```swift
Circle()
  .trim(from: 0, to: progress)
  .stroke(tint, style: StrokeStyle(lineWidth: 6, lineCap: .round))
  .rotationEffect(.degrees(-90))
  .animation(.easeInOut(duration: 0.35), value: progress)
```

หลักการลดปัญหา layout พัง

- จำกัดขนาดด้วย `frame(minHeight:maxHeight:)`
- หลีกเลี่ยง nested view ที่ไม่มี constraint
- ใช้ `lineLimit` ในข้อความ dynamic
- หลีกเลี่ยง animation ที่ไม่จบ (`repeatForever`) ใน completed state

### 4.4 เชื่อม Flutter กับ Swift

ไฟล์: `ios/Runner/AppDelegate.swift`

ช่องทางสื่อสาร

```swift
let channel = FlutterMethodChannel(name: "live_activity", binaryMessenger: registrar.messenger())
```

handle method

- `start`
- `update`
- `end`

ActivityKit API ที่ใช้

```swift
Activity.request(...)
currentActivity.update(...)
currentActivity.end(...)
```

หลักความปลอดภัย

- ไม่มี force unwrap
- parse type แบบ defensive (`Int`, `Double`, `String`)
- รองรับเงื่อนไข iOS version ด้วย `@available(iOS 16.1, *)`

---

## 5. การจัดการ Completed State อย่างถูกต้อง

แนวทางที่ควรใช้

- ใช้เงื่อนไข `isCompleted` จาก `step >= 4 || progress >= 1.0`
- เปลี่ยนเป็น UI แบบ stable โดยคงโครงสร้าง layout เดิม
- แสดง ring เป็น 100% และข้อความ `Delivery Completed`
- ใช้ animation ระยะสั้นแบบ implicit เฉพาะจังหวะเปลี่ยนค่า

สิ่งที่ต้องหลีกเลี่ยง

- full-screen simulation บน Live Activity
- infinite animation ที่กินพลังงานหรือทำให้ frame jump
- view tree ที่เปลี่ยนขนาดรุนแรงจนเกิด misalignment

เทคนิคป้องกัน state glitch

- guard completion ด้วย flag เดียว (`_completionNotified`)
- update state ผ่าน pipeline เดียวจาก controller
- end activity หลัง update สุดท้ายเพื่อให้ UI ปิด flow สวยงาม

---

# ส่วนที่ 2

# 🔊 การ Implement ระบบเสียง + Notification แบบถูกต้อง

## 1. ปัญหาของการเล่นเสียงใน iOS

ข้อเท็จจริงสำคัญ

- Flutter audio player ทำงานได้ดีใน foreground
- เมื่อแอป background/terminated การเล่น loop audio จาก Flutter ไม่เชื่อถือได้
- Live Activity ไม่สามารถเล่นเสียงเองโดยตรง

ผลกระทบ

- ถ้าใช้ Flutter audio อย่างเดียว ผู้ใช้จะไม่ได้ยินเสียงเมื่อแอปไม่ active
- จำเป็นต้องใช้ local notification custom sound เป็น fallback ฝั่ง iOS

---

## 2. การทำ Hybrid Sound Architecture

### Foreground

แนวทาง

- เล่น loop sound ผ่าน `SoundService` (`audioplayers`)
- trigger `HapticFeedback.heavyImpact()`
- ป้องกัน duplicate sound ด้วย flag `_completionNotified`
- check app lifecycle ก่อนเล่นเสียง เพื่อกันการยิงซ้ำใน background

ตัวอย่างแนวคิด

```dart
if (!isForeground) return;
await SoundService.instance.playLoop();
await HapticFeedback.heavyImpact();
```

### Background / Terminated

แนวทาง

- ใช้ `UNUserNotificationCenter`
- ตั้ง `interruptionLevel = .timeSensitive`
- ตั้ง custom sound เช่น `delivery_complete.wav` (ต้องอยู่ใน app bundle)
- เมื่อผู้ใช้กด notification ให้เปิด deep link ไป Detail

สิ่งที่ต้องตั้งค่า

- ขอ notification permission ตั้งแต่เปิดแอป
- เพิ่มไฟล์เสียง `.wav` ลง Runner target resources
- ตั้ง deep link scheme (`myapp`) ใน Info.plist

---

## 3. การสร้าง Local Notification

ขั้นตอนหลัก

1. ขอ permission

```swift
UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
```

2. สร้าง content

```swift
let content = UNMutableNotificationContent()
content.title = "DELIVERY COMPLETED"
content.body = "Package successfully delivered on Floor \(floor)."
content.sound = UNNotificationSound(named: UNNotificationSoundName(rawValue: "delivery_complete.wav"))
content.interruptionLevel = .timeSensitive
content.userInfo = ["deep_link": "myapp://detail/4"]
```

3. สร้าง trigger และ add request

```swift
let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
let request = UNNotificationRequest(identifier: "robot_delivery_completion", content: content, trigger: trigger)
UNUserNotificationCenter.current().add(request)
```

4. handle tap แล้วเปิด Detail

```swift
UIApplication.shared.open(url, options: [:], completionHandler: nil)
```

---

# ส่วนที่ 3

# ⚙️ Workflow การทำงานของระบบ

```text
User Tap Deploy
↓
Flutter HomePage -> LabController.deployNewMission()
↓
สร้าง LabStatus(step=1)
↓
LiveActivityService.start(status.toJson())
↓
MethodChannel("live_activity") -> iOS AppDelegate
↓
Activity.request()
↓
Timer.periodic (ทุก 15 วินาที)
↓
LabController คำนวณ step/progress/battery/eta
↓
LiveActivityService.update(...)
↓
iOS activity.update(...)
↓
Progress = 100% / step = 4
↓
LiveActivityService.end(...)
↓
iOS activity.end(...)
↓
แตก branch ตาม app state
↓
Foreground -> SoundService.playLoop() + HapticFeedback.heavyImpact()
↓
Background/Terminated -> Local Notification (timeSensitive + custom sound)
↓
ผู้ใช้แตะ Live Activity หรือ Notification
↓
Deep Link: myapp://detail/:step
↓
GoRouter -> /detail/:step
↓
DetailPage เปิดและเรียก SoundService.stop()
```

---

# ส่วนที่ 4

# 🚨 ข้อจำกัดของระบบ

ข้อจำกัดเชิงแพลตฟอร์ม

- Live Activity ไม่ใช่ full-screen UI
- interaction จำกัด ไม่รองรับ in-widget complex input
- animation มากเกินไปเสี่ยงโดนระบบ throttle
- Dynamic Island layout มีข้อจำกัดด้านพื้นที่สูง
- ไม่สามารถพึ่งพา local timer อย่างเดียวเมื่อแอปถูก kill

ข้อจำกัดเชิง runtime

- foreground audio จาก Flutter ไม่รับประกันใน background/terminated
- local notification sound ต้องเป็นไฟล์เสียงที่รองรับและอยู่ใน bundle
- ควรออกแบบให้ app state กับ Live Activity state ไม่แยกทางกัน

ข้อจำกัดด้าน production

- ถ้าต้องอัปเดตแม่นยำตลอดเวลา จำเป็นต้องใช้ push-driven model
- ต้องมีระบบ backend ที่จัดการ activity token และ event timeline

---

# ส่วนที่ 5

# 🚀 การต่อยอด Production

## 1. Push Token จาก ActivityKit

แนวคิด

- ดึง push token ของแต่ละ activity
- ส่ง token ไป backend ผูกกับ mission id
- backend ใช้ token ยิง APNs update เฉพาะ activity นั้น

## 2. ยิงผ่าน FCM → APNs

แนวคิดการเชื่อม

- backend รับ event จากระบบธุรกิจ
- แปลงเป็น APNs payload สำหรับ Live Activity
- ส่งผ่าน APNs โดยตรง หรือผ่าน FCM ที่ทำ APNs bridge

## 3. Server-Driven Update

แนวทาง

- ให้ server เป็น source of truth
- client ใช้สำหรับ render และ interaction
- รองรับกรณีผู้ใช้ปิดแอปแล้วสถานะยังวิ่งต่อได้

## 4. Multi-Robot System

แนวทาง

- ออกแบบ model ให้มี `missionId`, `robotId`
- เก็บ mission history ใน local db
- เลือกแสดง activity เฉพาะงานที่ active และมี priority สูงสุด

## 5. Smart Building Navigation

แนวทาง

- เพิ่มข้อมูล route segment เช่น lift, corridor, checkpoint
- เพิ่ม status step ย่อยตามตำแหน่งจริง
- ใช้ heuristic เพื่อลด ETA drift

## 6. Battery Simulation

แนวทาง

- แยก battery model เป็น deterministic function
- รองรับ profile หลากหลาย เช่น peak-hour / low-power mode
- เพิ่ม threshold policy เช่น battery ต่ำกว่า 20% ให้เปลี่ยน alert theme

## 7. ETA Calculation

แนวทาง

- คำนวณจากระยะทาง, ความหนาแน่น traffic ภายในอาคาร, elevator wait
- update ETA จาก backend เพื่อความแม่นยำ
- แสดง confidence interval เพื่อไม่ให้ผู้ใช้เข้าใจผิด

---

## Checklist สำหรับใช้งานจริง (Production Readiness)

- ตั้ง iOS deployment target = 16.1+ ครบทุก target
- ตั้ง URL scheme และ deep link route ครบ
- มี guard ป้องกัน duplicate timer และ duplicate completion notification
- มี hybrid sound path ครบ foreground/background
- มี local notification permission flow ที่ชัดเจน
- ทดสอบบน device จริงทั้ง lock screen และ dynamic island
- ทดสอบกรณี app active, background, terminated
- มี fallback UI เมื่อ Live Activity ไม่ได้รับอนุญาต
- รองรับ error จาก MethodChannel และ ActivityKit อย่างปลอดภัย

---

## บทสรุป

เอกสารนี้ครอบคลุมทั้งระดับการลงมือทำและระดับสถาปัตยกรรมสำหรับระบบ `Flutter + ActivityKit + Dynamic Island` โดยเน้นความเสถียร, ความเข้าใจง่าย, และการต่อยอด production ได้จริง

- ใช้เป็น Technical Reference
- ใช้เป็น Architecture Guide
- ใช้เป็น Implementation Manual
- ใช้เป็น Knowledge Transfer Document
