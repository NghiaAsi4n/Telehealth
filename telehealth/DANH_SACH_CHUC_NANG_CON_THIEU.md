# DANH SÁCH CHỨC NĂNG CÒN THIẾU
## So sánh với các app telehealth phổ biến (Doctor Anywhere, Babylon Health, Teladoc, Practo, Zocdoc, Medici)

**Ngày cập nhật:** 2025-01-XX  
**Mục đích:** Liệt kê các chức năng phổ biến trong app telehealth mà hệ thống hiện tại chưa có

---

## 🔴 ƯU TIÊN CAO (Cần làm ngay)

### 1. **Caregiver Join (Người thân tham gia phiên khám)**
**Mức độ:** 🔴 Rất quan trọng  
**Thời gian:** ~2 tuần

**Mô tả:**
- Cho phép bệnh nhân mời người thân (tối đa 1 người) tham gia phiên khám video
- Người thân chỉ xem được video, không xem được hồ sơ bệnh án và ghi chú
- Bác sĩ có quyền chấp thuận/từ chối người thân vào phòng

**Cần làm:**
- Backend: Entity `CaregiverInvite`, endpoints invite/join, logic kiểm tra tối đa 3 người trong phòng
- Frontend: Màn hình mời người thân, màn hình join cho người thân, waiting room

**Tham khảo:** Doctor Anywhere, Teladoc

---

### 2. **Admin Dashboard vận hành**
**Mức độ:** 🔴 Rất quan trọng  
**Thời gian:** ~2 tuần

**Mô tả:**
- Dashboard cho admin quản lý hệ thống
- Hiển thị: số user online, số phòng đang active, call quality stats, appointment stats
- Real-time monitoring và alerts

**Cần làm:**
- Backend: Endpoints `/admin/dashboard`, `/admin/metrics`, `/admin/call-quality`
- Frontend: Màn hình admin dashboard với charts và real-time updates

**Tham khảo:** Tất cả các app telehealth lớn đều có

---

### 3. **Appointment Reminders tự động (Cron Jobs)**
**Mức độ:** 🔴 Rất quan trọng  
**Thời gian:** ~0.5 tuần

**Mô tả:**
- Tự động gửi reminder T-24h và T-15' trước giờ khám
- Gửi qua Email + FCM + SMS (nếu có)

**Cần làm:**
- Backend: Cron job sử dụng `@nestjs/schedule`, gửi reminders qua FCM/Email/SMS
- Frontend: Đã có FCM handling, chỉ cần backend trigger

**Tham khảo:** Tất cả các app telehealth

---

### 4. **File Upload Validation đầy đủ (Theo Proposal)**
**Mức độ:** 🔴 Rất quan trọng (Bảo mật)  
**Thời gian:** ~0.5 tuần

**Mô tả:**
- Validate file size (≤5MB/tệp), MIME type (JPG/PNG/PDF), file name sanitization
- Tối đa 5 tệp/lần upload
- Chặn upload và hiển thị quy định rõ ràng khi vi phạm
- Virus scan (optional)

**Cần làm:**
- Backend: Validation middleware, file size/MIME type check, limit 5 files per request
- Frontend: Validate trước khi upload, hiển thị error message với quy định cụ thể
- Hiển thị quy định: "File cho phép: JPG/PNG/PDF, tối đa 5 tệp/lần, ≤5MB/tệp"

**Tham khảo:** Proposal requirement, Best practice cho mọi app

---

### 5. **No-Show Handling tự động**
**Mức độ:** 🔴 Rất quan trọng  
**Thời gian:** ~0.5 tuần

**Mô tả:**
- Tự động đánh dấu NO_SHOW sau Z phút (ví dụ: 10 phút) nếu BN/BS không join
- Gửi thông báo và nhắc đặt lại
- Cron job kiểm tra appointments đã quá giờ nhưng chưa join

**Cần làm:**
- Backend: Cron job check appointments quá giờ, auto-update status NO_SHOW, gửi notification
- Frontend: Hiển thị thông báo NO_SHOW và nút "Đặt lại lịch"

**Tham khảo:** Proposal requirement (Luồng 8.8)

---

### 6. **Re-join trong cửa sổ 5-10 phút khi mất kết nối**
**Mức độ:** 🔴 Rất quan trọng (UX)  
**Thời gian:** ~0.5 tuần

**Mô tả:**
- Cho phép re-join phòng video trong 5-10 phút sau khi mất kết nối
- Hướng dẫn chuyển sang chat nếu không thể re-join
- Auto-detect mất kết nối và hiển thị nút re-join

**Cần làm:**
- Backend: Logic cho phép re-join trong time window, track connection status
- Frontend: Detect mất kết nối, hiển thị nút re-join, hướng dẫn chuyển sang chat

**Tham khảo:** Proposal requirement (Luồng 8.8)

---

### 7. **BS trễ > Y phút: Thông báo và nút đổi lịch/hủy**
**Mức độ:** 🔴 Rất quan trọng (UX)  
**Thời gian:** ~0.5 tuần

**Mô tả:**
- Nếu BS trễ > Y phút (ví dụ: 10 phút), hiển thị thông báo cho BN
- Cung cấp nút "Đổi lịch" và "Hủy" theo chính sách
- Gửi notification cho BN

**Cần làm:**
- Backend: Logic check BS trễ, gửi notification, endpoints đổi/hủy lịch
- Frontend: Hiển thị thông báo trễ, nút đổi lịch/hủy

**Tham khảo:** Proposal requirement (Luồng 8.3)

---

### 8. **BS bận đột xuất: Gợi ý đổi lịch nhanh**
**Mức độ:** 🔴 Rất quan trọng (UX)  
**Thời gian:** ~0.5 tuần

**Mô tả:**
- Admin/BS có thể gợi ý đổi lịch nhanh cho BN khi BS bận đột xuất
- Gửi notification với slot mới đề xuất
- BN có thể chấp nhận/từ chối

**Cần làm:**
- Backend: Endpoint đề xuất đổi lịch, logic gửi notification với slot mới
- Frontend: Màn hình đề xuất đổi lịch, nút chấp nhận/từ chối

**Tham khảo:** Proposal requirement (Luồng 8.8)

---

### 9. **Audit Log đầy đủ (Theo Proposal)**
**Mức độ:** 🔴 Rất quan trọng (Bảo mật & Compliance)  
**Thời gian:** ~1 tuần

**Mô tả:**
- Log mọi truy cập hồ sơ bệnh án, appointments, ghi chú
- Log: userId, action, resourceType, resourceId, ipAddress, userAgent, timestamp
- PII redaction trong log (ẩn/giảm dữ liệu nhạy cảm)
- Export CSV cho compliance

**Cần làm:**
- Backend: Entity `AuditLog`, interceptor/guard tự động log, PII redaction logic, endpoint `/admin/audit-logs`
- Frontend: Màn hình admin audit logs với filters và export CSV

**Tham khảo:** Proposal requirement (Mục 9), HIPAA compliance requirement

---

### 10. **URL File ký số (Signed URL với thời hạn ngắn)**
**Mức độ:** 🔴 Rất quan trọng (Bảo mật)  
**Thời gian:** ~0.5 tuần

**Mô tả:**
- URL file (ảnh xét nghiệm) có chữ ký số (signed URL)
- Thời hạn ngắn (ví dụ: 15 phút)
- Bảo mật truy cập file trong Object Storage

**Cần làm:**
- Backend: Generate signed URL với expiration time, integrate với Object Storage (S3/Cloudinary)
- Frontend: Sử dụng signed URL khi hiển thị file

**Tham khảo:** Proposal requirement (Mục 9)

---

### 11. **Session Key tạm & AEAD cho API nhạy cảm**
**Mức độ:** 🔴 Rất quan trọng (Bảo mật)  
**Thời gian:** ~1 tuần

**Mô tả:**
- App và Backend thực hiện xác thực lẫn nhau
- Sinh session key tạm
- Toàn bộ API nhạy cảm (cấp token video/URL ký số) dùng kênh đã được AEAD (có nonce & tag)

**Cần làm:**
- Backend: Mutual authentication, session key generation, AEAD encryption cho sensitive APIs
- Frontend: Implement mutual auth, session key handling, AEAD encryption

**Tham khảo:** Proposal requirement (Mục 9)

---

### 12. **Giới hạn phòng: Tối đa 2 người (BN-BS)**
**Mức độ:** 🔴 Rất quan trọng (Business Rule)  
**Thời gian:** ~0.5 tuần

**Mô tả:**
- Kiểm tra tối đa 2 người trong phòng video (BN + BS)
- Block join nếu đã đủ 2 người
- Exception: Caregiver Join (tối đa 3 người: BN + BS + Caregiver)

**Cần làm:**
- Backend: Logic check số lượng participants trước khi join, validate max 2 (hoặc 3 nếu có caregiver)
- Frontend: Hiển thị thông báo nếu phòng đã đầy

**Tham khảo:** Proposal requirement (Mục 8.9)

---

## 🟡 ƯU TIÊN TRUNG BÌNH (Nên làm)

### 13. **Elderly-Friendly UI (Giao diện thân thiện người cao tuổi) - Theo Proposal**
**Mức độ:** 🟡 Quan trọng  
**Thời gian:** ~1.5 tuần

**Mô tả:**
- Chế độ "Dễ sử dụng" với font lớn, nút lớn, khoảng cách tăng
- Video/animation hướng dẫn 30 giây
- Nút "Gọi trợ lý" (dial support number)
- One-tap join button

**Cần làm:**
- Backend: Endpoints settings cho elderly mode
- Frontend: Toggle "Chế độ dễ sử dụng", màn hình hướng dẫn, UI adjustments

**Tham khảo:** Proposal requirement (Mục 3.1), Babylon Health, Teladoc

---


---

### 14. **Call Quality Metrics Logging (Theo Proposal KPI)**
**Mức độ:** 🟡 Quan trọng (Monitoring)  
**Thời gian:** ~1 tuần

**Mô tả:**
- Track và log call quality metrics: setup time, jitter, bitrate, packet loss
- Đánh giá hiệu năng: Tỷ lệ kết nối thành công ≥ 95%, Setup time ≤ 3s (p50), ≤ 6s (p95), Jitter trong ngưỡng SDK, Rớt cuộc gọi < 3%
- Hiển thị trong admin dashboard
- Alert khi call quality thấp

**Cần làm:**
- Backend: Entity `CallQualityLog`, endpoint `/video/call-quality`, aggregate metrics, tính p50/p95
- Frontend: Track metrics trong Agora call, gửi lên backend khi leave channel

**Tham khảo:** Proposal requirement (Mục 3.2), Tất cả các app telehealth lớn

---

### 15. **Multi-language Support (Đa ngôn ngữ)**
**Mức độ:** 🟡 Quan trọng (UX)  
**Thời gian:** ~1 tuần

**Mô tả:**
- Hỗ trợ tiếng Việt và tiếng Anh
- User có thể chuyển đổi ngôn ngữ trong settings
- Tất cả text trong app đều được translate

**Cần làm:**
- Backend: i18n support (optional, nếu có error messages)
- Frontend: Flutter i18n với `flutter_localizations`, translation files

**Tham khảo:** Tất cả các app quốc tế

---

## 🟢 ƯU TIÊN THẤP (Có thể làm sau)

### 16. **SMS Notifications (Theo Proposal)**
**Mức độ:** 🟢 Nice-to-have  
**Thời gian:** ~0.5 tuần

**Mô tả:**x 
- Gửi SMS cho appointment reminders, status updates
- Tích hợp Twilio hoặc Viettel SMS API

**Cần làm:**
- Backend: `SmsService`, integration vào notification flow
- Frontend: Settings bật/tắt SMS notifications

**Tham khảo:** Doctor Anywhere, Practo

---

### 17. **PDF Export (Xuất PDF hồ sơ bệnh án) - Theo Proposal**
**Mức độ:** 🟢 Nice-to-have  
**Thời gian:** ~0.5 tuần

**Mô tả:**
- Bệnh nhân có thể xuất PDF hồ sơ bệnh án
- PDF có format chuẩn, có thể in hoặc gửi email

**Cần làm:**
- Backend: Endpoint `/medical-records/:id/export-pdf`, sử dụng `pdfkit` hoặc `puppeteer`
- Frontend: Nút "Xuất PDF" trong medical record detail

**Tham khảo:** Tất cả các app telehealth

---

---

### 18. **Performance Monitoring**
**Mức độ:** 🟢 Nice-to-have (Monitoring)  
**Thời gian:** ~1 tuần

**Mô tả:**
- Metrics collection (Prometheus + Grafana hoặc đơn giản: lưu vào DB)
- Health check endpoint
- Admin dashboard với performance metrics

**Cần làm:**
- Backend: Metrics collection, endpoint `/health`, endpoint `/admin/metrics`
- Frontend: Admin metrics screen (optional)

**Tham khảo:** Best practice cho production apps

---

### 19. **Offline Mode (Chế độ offline)**
**Mức độ:** 🟢 Nice-to-have (UX)  
**Thời gian:** ~2 tuần

**Mô tả:**
- Cache dữ liệu quan trọng (appointments, medical records) để xem offline
- Sync khi có internet lại

**Cần làm:**
- Backend: API hỗ trợ sync (optional)
- Frontend: Local storage với `shared_preferences` hoặc `sqflite`, sync logic

**Tham khảo:** Medici, Teladoc

---

### 20. **Voice/Video Recording (Ghi lại phiên khám)**
**Mức độ:** 🟢 Nice-to-have (Legal & Compliance)  
**Thời gian:** ~1.5 tuần

**Mô tả:**
- Ghi lại phiên khám video (với consent từ cả 2 bên)
- Lưu trữ an toàn, chỉ bác sĩ và bệnh nhân xem được
- Auto-delete sau X ngày (theo policy)

**Cần làm:**
- Backend: Agora cloud recording, storage, permission management
- Frontend: Toggle recording, consent form, playback screen

**Tham khảo:** Teladoc, Doctor Anywhere (optional feature)

---

## 📊 TỔNG KẾT

### Thống kê:
- **Tổng số chức năng từ Proposal:** 12 chức năng ưu tiên cao
- **Ưu tiên cao:** 12 chức năng (~8-9 tuần)
- **Ưu tiên trung bình:** 3 chức năng (~3.5 tuần)
- **Ưu tiên thấp:** 5 chức năng (~5 tuần)

### Khuyến nghị theo Proposal (8 tuần):
1. **Tuần 1-2:** Caregiver Join, Admin Dashboard
2. **Tuần 3:** Appointment Reminders, File Upload Validation, No-Show Handling
3. **Tuần 4:** Re-join, BS trễ, BS bận đột xuất, Giới hạn phòng
4. **Tuần 5:** Audit Log, Signed URL, Session Key & AEAD
5. **Tuần 6-7:** Elderly-Friendly UI, Call Quality Metrics
6. **Tuần 8:** Multi-language Support, Testing & Polish

### Lưu ý:
- Các chức năng đã được đánh dấu "Theo Proposal" là bắt buộc trong proposal
- Một số chức năng có thể làm song song (ví dụ: File Upload Validation + Signed URL)
- Ước tính thời gian có thể thay đổi tùy theo độ phức tạp thực tế
- Nên ưu tiên các chức năng liên quan đến bảo mật và compliance (Audit Log, Signed URL, Session Key)

---

**Cập nhật lần cuối:** 2025-01-XX
