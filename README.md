# University API ด้วย Blood

ตัวอย่าง CRUD แบบ Hexagonal ใช้ [Blood 0.0.26](https://github.com/anomalyco/blood/tree/v0.0.26) และ SQLite โดยยึดโครงสร้างโมดูล `universities` ของ `engenius-version7-backend` โปรแกรมฟังที่ `127.0.0.1` เท่านั้น ใช้ข้อมูลทดสอบในเครื่อง เพราะยังไม่มีการยืนยันตัวตนหรือกำหนดสิทธิ์ และ Blood ยังอยู่ในระยะ pre-alpha

## เริ่มใช้งาน

ติดตั้ง [Blood 0.0.26](https://github.com/anomalyco/blood/tree/v0.0.26#get-started) และ GNU Make จากนั้นเปิด Terminal ในโฟลเดอร์โปรเจ็กต์แล้วรัน

```sh
blood --version
make setup
make dev
```

`make setup` ดึงแพ็กเกจตาม `package.lock` และเปิดใช้ Git hook ใน checkout นี้ รันครั้งแรกหลัง clone หากต้องการเฉพาะแพ็กเกจให้ใช้ `make deps` เมื่อเซิร์ฟเวอร์เริ่มทำงาน เปิด [รายการมหาวิทยาลัย](http://127.0.0.1:8080/api/universities) หรือ [OpenAPI](http://127.0.0.1:8080/api/openapi.json) แล้วกด Ctrl+C เมื่อต้องการหยุด

### ตั้งค่าในเครื่อง

ใช้ค่าเริ่มต้นได้โดยไม่ต้องสร้างไฟล์ หากต้องการเปลี่ยนค่า ให้คัดลอก [.env.example](.env.example) ด้วย `cp -n .env.example .env` แล้วแก้ `.env` ก่อนเริ่มเซิร์ฟเวอร์ใหม่ ตัวแปรใน Terminal มีลำดับสูงสุด ตามด้วย `.env` ในโฟลเดอร์ที่รันคำสั่ง แล้วจึงใช้ค่าเริ่มต้น ทั้ง `make dev`, `blood run` และไบนารีอ่านค่าผ่านแพ็กเกจ [config](https://github.com/anomalyco/blood/tree/v0.0.26/pkg/config) ของ Blood

| ตัวแปร | ค่าเริ่มต้น | รายละเอียด |
| --- | --- | --- |
| `PORT` | `8080` | พอร์ต TCP ตั้งแต่ 1 ถึง 65535 |
| `DATABASE_PATH` | `universities.sqlite` | พาธไฟล์ SQLite อ้างอิงจากโฟลเดอร์ที่รันคำสั่ง |

โปรแกรมสร้างฐานข้อมูลและรัน migration ที่ยังไม่ได้ใช้เมื่อเริ่มทำงาน หากต้องการทดลองกับไฟล์แยกและพอร์ตอื่น ให้รัน `PORT=8081 DATABASE_PATH=demo.sqlite make dev` โฟลเดอร์ปลายทางต้องมีอยู่ก่อน Git ละเว้น `.env` และ `.env.*` ยกเว้น `.env.example` ให้เก็บเฉพาะค่าตัวอย่างในไฟล์นี้

### VS Code

เปิดโฟลเดอร์โปรเจ็กต์ใน VS Code และติดตั้งส่วนขยายที่แนะนำใน [.vscode/extensions.json](.vscode/extensions.json) เมื่อเปิดไฟล์ `.blood` ใน workspace ที่เชื่อถือได้ [Blood for VS Code](https://marketplace.visualstudio.com/items?itemName=tobilg.vscode-blood) จะเปิด `blood lsp` สำหรับแสดงข้อผิดพลาด ดูชนิดข้อมูลเมื่อชี้เมาส์ และไปยังนิยามด้วย F12 หากหาโปรแกรมไม่พบ ให้กำหนด `blood.path` ใน User Settings แล้วเรียก `Blood: Restart Language Server` จาก Command Palette

## ทดลอง CRUD

เปิดอีก Terminal ขณะเซิร์ฟเวอร์กำลังทำงาน ตัวอย่างใช้ Python 3 อ่าน ID ที่ได้จากการสร้างข้อมูล

```sh
base=http://127.0.0.1:8080/api/universities

created=$(curl -fsS "$base" -H 'Content-Type: application/json' \
  -d '{"name":"มหาวิทยาลัยเชียงใหม่"}')
echo "$created"
university_id=$(printf '%s' "$created" | python3 -c 'import json,sys; print(json.load(sys.stdin)["id"])')

curl -fsS "$base/$university_id"
curl -fsSG "$base" --data-urlencode 'q=เชียง' -d 'page=1' -d 'limit=10'
curl -fsS -X PATCH "$base/$university_id" -H 'Content-Type: application/json' \
  -d '{"name":"Chiang Mai University"}'
curl -i -X DELETE "$base/$university_id"
curl -i "$base/$university_id"
```

| เมธอดและเส้นทาง | ผลเมื่อสำเร็จ |
| --- | --- |
| `POST /api/universities` | 201 พร้อม `id`, `name`, `createdAt`, `updatedAt` |
| `GET /api/universities?page=1&limit=20&q=mai` | 200 พร้อม `items` และ `pagination` ที่มี `page`, `limit`, `total`, `totalPages` |
| `GET /api/universities/{id}` | 200 พร้อมข้อมูลรายการเดียว |
| `PATCH /api/universities/{id}` | 200 พร้อมข้อมูลหลังเปลี่ยนชื่อ |
| `DELETE /api/universities/{id}` | 200 ไม่มีเนื้อหา เก็บเวลาที่ลบใน `deleted_at` แล้วซ่อนรายการนั้น |
| `GET /api/openapi.json` | 200 พร้อมเส้นทางและสถานะสำเร็จที่ Blood สร้างจาก `http.Api` |

- ใช้ ID จำนวนเต็มบวกของ SQLite แทน MongoDB ObjectId เวลาเป็น UTC ใช้เส้นทางตามตารางโดยไม่เติม `/` ท้าย URL
- POST และ PATCH รับ JSON ที่มีเฉพาะ `name` ตัดช่องว่างหัวท้ายแล้วต้องเหลือ 1–200 ตัวอักษร Unicode ห้ามมีอักขระ NUL ชื่อที่ยังใช้งานต้องไม่ซ้ำกันแบบตรงตัว ใช้ชื่อเดิมได้หลังลบ
- ค้นหา `q` เป็นส่วนหนึ่งของชื่อ โดย `%` และ `_` เป็นอักขระธรรมดา ใช้ `lower()` ของ SQLite สำหรับตัวพิมพ์เล็กใหญ่ภาษาอังกฤษ เรียงตามชื่อแล้วตาม ID ค่าเริ่มต้นคือหน้า 1 หน้าละ 20 รายการ รับ `page` ถึง 1,000,000 และ `limit` ตั้งแต่ 1 ถึง 100
- สถานะที่พบบ่อยคือ 400 เมื่อ ID หรือรูปแบบ query ผิด, 404 เมื่อไม่พบรายการ, 409 เมื่อชื่อซ้ำ, 413 เมื่อ body เกิน 8 KiB และ 422 เมื่อข้อมูลหรือช่วงหน้าไม่ถูกต้อง

## โครงสร้าง

```text
src/
  standalone.blood                 เปิด SQLite รัน migration และเริ่ม HTTP server
  app.blood                        ประกอบ layers ของแอป
  lib/env.blood                    โหลดและตรวจค่า PORT กับ DATABASE_PATH
  domains/                         University, UniversityError, Pagination
  databases/
    schema/                        แมปแถว SQL เป็น domain
    migrations/                    ประวัติการเปลี่ยน schema
  modules/
    module-registry.blood          รวม routes ใต้ /api
    universities/
      university.module.blood      จับคู่ controller กับ repository
      adapters/
        controllers/
          dtos/                    รับ body และ query กำหนดรูปแบบ JSON ที่ส่งกลับ
          university.controller.blood    แปลง DTO เป็น command หรือ query แล้วเรียก use case
          university-error.mapper.blood  แปลง UniversityError เป็น HTTP status
        repositories/              คำสั่ง SQL และการแมปผลลัพธ์
      applications/
        usecases/                  execute แยกตามงาน CRUD
        services/                  กฎการตรวจชื่อและ ID ที่ใช้ร่วมกัน
        ports/                     UniversityRepository และชนิด command/query
```

POST และ PATCH รับ `UniversityWriteDto` ร่วมกันเพราะทั้งคู่รับเฉพาะ `name` ส่วน GET รายการใช้ `UniversityQueryDto` กำหนดค่าเริ่มต้นของ `page`, `limit` และ `q` ตัว controller แปลงข้อมูลเป็น command หรือ query ของ use case และแปลงผลเป็น `UniversityResponseDto` หรือ `UniversityListResponseDto` ก่อนส่งกลับ การตั้งชื่อ JSON เช่น `createdAt` และ `totalPages` จึงอยู่ใน HTTP adapter ทั้งหมด

เริ่มอ่านจาก `adapters/controllers/university.controller.blood` แล้วตาม `CreateUniversity.execute` ไปที่ `applications/ports/university.repository.blood` ตัว use case ระบุ `needs { UniversityRepository }` และให้ `UniversityModule` เลือก implementation ด้วย `layer` จึงเปลี่ยนฐานข้อมูลได้โดยคง use case เดิมไว้

## การเลือก ORM

สำหรับโปรเจ็กต์นี้ใช้ [sql](https://github.com/anomalyco/blood/tree/v0.0.26/pkg/sql) กับ [sql.sqlite](https://github.com/anomalyco/blood/tree/v0.0.26/pkg/sql/sqlite) ได้โดยตรง `@derive(sql.Table)` สร้างตัวแมปแถวและรายการคอลัมน์ ส่วน `sql"..."` ผูกค่าจากผู้ใช้เป็นพารามิเตอร์ ใช้ `sql.tx` เพื่ออ่านจำนวนและข้อมูลหน้าเดียวกันใน transaction เดียว และ `sql.migrate` เก็บเวอร์ชันพร้อม checksum ให้เพิ่ม migration เวอร์ชันใหม่เมื่อต้องเปลี่ยน schema ที่ใช้ไปแล้ว

ถ้าต้องรองรับหลายเครื่องหรือมีงานเขียนพร้อมกันมาก ให้พิจารณา [sql.pg](https://github.com/anomalyco/blood/tree/v0.0.26/pkg/sql/pg) กับ PostgreSQL โดยปรับการเปิด connection, migration และ SQL เฉพาะ SQLite เช่น `strftime`, `instr` และ `AUTOINCREMENT` ใน adapter

SeaORM และ Diesel เป็น Rust crates ใช้ผ่าน Cargo ในฝั่ง Rust การเรียกจาก Blood ต้องให้ Rust เปิดฟังก์ชันผ่าน C ABI หรือเปิดบริการแยกแล้วเขียน adapter เข้ากับ port เดิม วิธีนี้เหมาะเมื่อมีโค้ด Rust ที่ต้องนำมาใช้ซ้ำ ดู `blood guide ffi` สำหรับข้อกำหนดของตัวเชื่อม

## ตรวจสอบและ build

| คำสั่ง | การทำงาน |
| --- | --- |
| `make dev` | เริ่ม API ด้วย `blood run` |
| `make check` และ `make lint` | ตรวจชนิดข้อมูล การเป็นเจ้าของข้อมูล และกฎ lint |
| `make test` | รันชุดทดสอบ |
| `make build` | สร้างไบนารี `./university_api` |
| `make ci` | รัน check, lint, test และ build ด้วย `--frozen` ตาม lockfile |
| `make hooks` | ตั้ง `core.hooksPath` เป็น `.githooks` เฉพาะ repository นี้ |

[Pre-commit hook](.githooks/pre-commit) ตรวจเฉพาะสถานะที่กำลังจะ commit โดยคัดลอกไฟล์จาก Git index ไปยังโฟลเดอร์ชั่วคราวแล้วรัน `blood --frozen check` และ `blood --frozen lint` หากตรวจไม่ผ่าน Git จะหยุด commit โดยคงไฟล์ที่แก้ไว้ ทดสอบ hook ได้ด้วย `git hook run pre-commit`

[GitHub Actions](.github/workflows/ci.yml) รันเมื่อ push, เปิดหรืออัปเดต pull request และเมื่อสั่งรันเอง โดยติดตั้ง Blood ตาม `toolchain` ใน `package.blood` แล้วรัน `make deps` และ `make ci` บน Ubuntu

`blood lint` อ่าน [blood-lint.json](blood-lint.json) และตรวจชื่อ public ตามแนวทางของ Blood เพิ่มเติม ใช้ `blood lint --fix --dry-run` เพื่อดูรายการที่แก้อัตโนมัติได้ก่อนรัน `blood lint --fix`

[.editorconfig](.editorconfig) กำหนดให้ไฟล์ `.blood` เยื้องด้วย 4 ช่องว่าง ใช้ UTF-8 และ LF พร้อมขึ้นบรรทัดใหม่ท้ายไฟล์ ใน VS Code ให้เปิดใช้ส่วนขยาย EditorConfig for VS Code เพื่อใช้กฎเหล่านี้เมื่อแก้ไขและบันทึกไฟล์ Blood 0.0.26 ยังไม่มีคำสั่ง `blood fmt` สำหรับจัดรูปแบบโค้ดทั้งไฟล์

```sh
blood check
blood lint
blood test
blood build -o ./university_api
./university_api
```

การทดสอบใช้ SQLite ในหน่วยความจำและส่งคำขอผ่าน HTTP router ของแอป จึงไม่ต้องเปิดพอร์ตและไม่แก้ไขฐานข้อมูลที่ใช้ตอนรันจริง
