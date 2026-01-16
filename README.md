# learnFlutter Workspace

สรุปโปรเจกต์ Flutter ทั้งหมดในโฟลเดอร์นี้ พร้อมลิงก์และวิธีรันอย่างย่อ

## โปรเจกต์ในชุดนี้
- **flutter_application_1 — Namer App**: สุ่มคำคู่และกด Favorite ด้วย Provider
- **flutter_application_2 — Counter**: เคาน์เตอร์เรียบง่าย ปุ่มลอยเพิ่มค่า
- **flutter_application_3_w6 — Contact List (In-Memory)**: รายชื่อผู้ติดต่อเก็บในหน่วยความจำ เพิ่ม/แสดงรายละเอียด พร้อมภาพจาก assets
- **flutter_application_3_w7 — Contact Management (Persistent)**: จัดการรายชื่อเต็มรูปแบบ บันทึก SQLite/SharedPreferences รองรับเลือกรูปจากกล้อง/แกลเลอรี
- **http — http App**: แอป Contact Management แบบ Client-Server ใช้ HTTP API เชื่อมต่อกับ Python Flask backend
- **learning — Hello Flutter**: สกาฟโฟลด์ตัวอย่าง แสดงข้อความคงที่
- **server — Flask API Server**: Python REST API พร้อม SQLite database สำหรับ http app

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
  - `http`, `image_picker` (http App)
- Python backend: `Flask`, `flask-cors` (server)

## หมายเหตุด้านสิทธิ์ (สำหรับแอปที่ใช้กล้อง/ไฟล์ภาพ)
- หากบิลด์ Android/iOS ให้ตรวจ Platform permissions สำหรับกล้อง/ที่เก็บไฟล์ ก่อนเผยแพร่

## โครงสร้างโฟลเดอร์
- `flutter_application_1/`
- `flutter_application_2/`
- `flutter_application_3_w6/`
- `flutter_application_3_w7/`
- `http/` - Flutter app with HTTP client
- `server/` - Python Flask REST API server
- `learning/`

## วิธีรัน http App (Client-Server)
1) เริ่มต้น Python server ก่อน:
```bash
cd server
pip install -r requirements.txt
python app.py
```
2) จากนั้นรัน Flutter app:
```bash
cd ../http
flutter pub get
flutter run
```
3) แก้ไข `lib/services/api_service.dart` ตั้งค่า baseUrl ให้ตรงกับ environment (emulator/simulator/device)
