# STAR CUP DSNPLO HUB ☯ (Lua / Delta Executor)

ระบบสคริปต์ภาษา **Lua (.lua)** แบบแยกโมดูลที่เชื่อมต่อกันอย่างเป็นระบบสำหรับ **Delta Executor** (Android / iOS / PC)

## วิธีใช้งานบน Delta Executor

### วิธีที่ 1: รันจากโฟลเดอร์ `workspace` ของ Delta (แนะนำ)
1. แตกไฟล์ซิปแล้วนำโฟลเดอร์ `Star_Cup_dsnplo☯hub` ไปวางไว้ในโฟลเดอร์ `workspace` ของ Delta Executor
2. เปิดเกมใน Roblox แล้วรันคำสั่งนี้ใน Delta:
```lua
loadstring(readfile("Star_Cup_dsnplo☯hub/main.lua"))()
```

### วิธีที่ 2: รันผ่าน GitHub (HTTPS)
1. อัปโหลดโฟลเดอร์ `Star_Cup_dsnplo☯hub` ขึ้น GitHub Repository ของคุณ
2. รันคำสั่งนี้ใน Delta (เปลี่ยน `<USER>` และ `<REPO>`):
```lua
getgenv().StarCupBaseURL = "https://raw.githubusercontent.com/<USER>/<REPO>/main/Star_Cup_dsnplo☯hub"
loadstring(game:HttpGet(getgenv().StarCupBaseURL .. "/main.lua"))()
```

## โครงสร้างระบบที่เชื่อมต่อกัน
- `main.lua` — ตัวบูตหลัก เชื่อมทุกโมดูลตามลำดับ
- `potex.lua` — ตัวจัดการ Executor (`getgenv`, `gethui`, `request`, `identifyexecutor`)
- `end.lua` — ปิดฮับ ล้าง UI และตัดการเชื่อมต่อทั้งหมดอย่างปลอดภัย
- `Https/` — ระบบดึงสคริปต์และเชื่อมต่อ HTTP/JSON
- `System operation/public/` — ศูนย์รวม Roblox Services และ Module Loader
- `System operation/prevent/` — ระบบ Anti-AFK ป้องกันหลุด
- `System operation/message/` — ระบบแจ้งเตือน UI Toast และข้อความระบบ
- `System operation/sound/` & `song/` — เสียงคลิก UI และเครื่องเล่นเพลงพื้นหลัง
- `System operation/Function/` — ฟังก์ชันหลัก (WalkSpeed, JumpPower, InfJump, Noclip, Fly, ESP + Distance Tag, FullBright, FPS Boost, Rejoin, Server Hop)
- `System operation/control/` — UI ปรับขนาดอัตโนมัติสำหรับ **PC** (กด `RightShift` เปิด/ปิด) และ **Mobile** (ปุ่มลอย `☯` ลากได้)
- `System operation/backyard/` — บันทึก/โหลดการตั้งค่าอัตโนมัติเป็น JSON
