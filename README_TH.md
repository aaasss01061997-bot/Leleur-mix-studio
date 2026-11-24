# LELEUR MIX STUDIO V1.2.1 — RELIABILITY PATCH

พัฒนาต่อจาก V1.1 โดยรักษาโครงสร้างโปรเจกต์เดิม ไม่เริ่มโปรเจกต์ใหม่

## สิ่งที่เพิ่มใน V1.2
- บันทึก Scene ลงพื้นที่จัดเก็บภายในแอปบน Android ด้วย SharedPreferences
- เรียกดูและโหลด Scene ที่บันทึกไว้จากเมนู Load Scene
- เพิ่มแถบ Input Gain ในหน้า Channel Control (-12 ถึง +60 dB)
- เพิ่ม Master Mute ใน Driver / Core / UI
- Scene Load คืนผลสำเร็จ/ล้มเหลวตามผลจาก Core และตรวจสอบผัง Channel ก่อน Apply
- Scene ที่อ่านจาก Storage จะไม่อ้างว่ากำลังเชื่อมต่อฮาร์ดแวร์
- เพิ่ม Error UI พร้อมปุ่ม Retry เมื่อ Core เริ่มต้นไม่สำเร็จ
- เพิ่ม Unit Tests สำหรับ Scene Storage (บันทึก/อ่าน/ลบ/ปฏิเสธชื่อว่าง)
- เพิ่มการทดสอบคำสั่ง Solo, Gain, Master และการคืนค่า Scene
- คง MixerCore / MixerDriver / MockMixerDriver และโครงสร้างเดิม

## ความสามารถ
- Mock Mixer 16 ช่อง
- Fader, Mute, Solo, Pan, Input Gain และ Master
- แยกสถานะ Channel จาก UI
- Scene Save / Load แบบ local บนอุปกรณ์
- Unit Tests สำหรับ Core
- GitHub Actions สำหรับสร้าง APK

## วิธี Build จากแท็บเล็ต Android
1. แตก ZIP นี้บนแท็บเล็ต
2. อัปโหลดไฟล์และโฟลเดอร์ทั้งหมดเข้า GitHub repository เดิม โดยให้ `pubspec.yaml` อยู่ที่ root
3. เปิด Actions และเลือก `Build LELEUR MIX STUDIO APK`
4. กด `Run workflow`
5. รอให้ workflow ผ่านทั้ง Tests และ Build
6. ดาวน์โหลด Artifact `leleur-mix-studio-v1-2-1-apk`
7. แตก ZIP artifact แล้วติดตั้ง `app-release.apk`

## ข้อจำกัดและการตรวจสอบ
- ยังเป็น Mock Mixer ไม่มีการส่งเสียงหรือควบคุมฮาร์ดแวร์จริง
- Scene ถูกเก็บในพื้นที่แอปของอุปกรณ์ที่บันทึก ไม่ได้ sync ข้ามอุปกรณ์
- ยังไม่ได้รัน Flutter Unit Tests หรือยืนยันผล Build ในสภาพแวดล้อมนี้ ต้องใช้ GitHub Actions ตรวจสอบ
- ต้องติดตั้งและทดสอบบนแท็บเล็ตจริงก่อนถือว่าผ่าน
- Driver ของมิกเซอร์จริงต้องพัฒนาตามโปรโตคอลที่ได้รับอนุญาตและทดสอบกับรุ่นจริง
- ห้ามนำ signing key หรือรหัสผ่านขึ้น GitHub repository

## โครงสร้างหลัก
- `lib/core/models` — Mixer / Channel state
- `lib/core/drivers` — Driver contract และ Mock Driver
- `lib/core/services` — MixerCore และ SceneStorage
- `lib/ui` — หน้าจอควบคุม Mixer
- `test` — Unit tests
