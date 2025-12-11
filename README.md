# learnFlutter Workspace

สรุปโปรเจกต์ Flutter ทั้งหมดในโฟลเดอร์นี้ พร้อมลิงก์และวิธีรันอย่างย่อ

## โปรเจกต์ในชุดนี้
- **flutter_application_1 — Namer App**: สุ่มคำคู่และกด Favorite ด้วย Provider
- **flutter_application_2 — Counter**: เคาน์เตอร์เรียบง่าย ปุ่มลอยเพิ่มค่า
- **flutter_application_3_w6 — Contact List (In-Memory)**: รายชื่อผู้ติดต่อเก็บในหน่วยความจำ เพิ่ม/แสดงรายละเอียด พร้อมภาพจาก assets
- **flutter_application_3_w7 — Contact Management (Persistent)**: จัดการรายชื่อเต็มรูปแบบ บันทึก SQLite/SharedPreferences รองรับเลือกรูปจากกล้อง/แกลเลอรี
- **learning — Hello Flutter**: สกาฟโฟลด์ตัวอย่าง แสดงข้อความคงที่

## วิธีรันแต่ละโปรเจกต์
1) เข้าโฟลเดอร์โปรเจกต์ที่ต้องการ (เช่น `flutter_application_1`)
2) ติดตั้งแพ็กเกจ
```bash
flutter pub get
```
3) รันแอป
```bash
flutter run
```

## เวอร์ชันและ dependencies หลัก
- ใช้ Flutter 3.x (ตาม pubspec ของแต่ละโปรเจกต์)
- แพ็กเกจสำคัญ
  - `english_words`, `provider` (Namer)
  - `sqflite`, `shared_preferences`, `path`, `image_picker`, `url_launcher` (Contact Management w7)

## หมายเหตุด้านสิทธิ์ (สำหรับแอปที่ใช้กล้อง/ไฟล์ภาพ)
- หากบิลด์ Android/iOS ให้ตรวจ Platform permissions สำหรับกล้อง/ที่เก็บไฟล์ ก่อนเผยแพร่

## โครงสร้างโฟลเดอร์
- `flutter_application_1/`
- `flutter_application_2/`
- `flutter_application_3_w6/`
- `flutter_application_3_w7/`
- `learning/`
