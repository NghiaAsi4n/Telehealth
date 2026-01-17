# Hướng dẫn tích hợp payOS Webhook

## Cấu hình Environment Variables

Thêm các biến môi trường sau vào file `.env` của bạn:

```env
# PayOS Credentials (lấy từ https://my.payos.vn)
PAYOS_CLIENT_ID=your_client_id
PAYOS_API_KEY=your_api_key
PAYOS_CHECKSUM_KEY=your_checksum_key

# Base URL của ứng dụng (để tạo returnUrl và cancelUrl)
APP_BASE_URL=https://your-domain.com
```

## Cách lấy thông tin từ payOS

1. Đăng nhập vào [https://my.payos.vn](https://my.payos.vn)
2. Vào phần "Kênh thanh toán" → Chọn kênh thanh toán của bạn
3. Vào "Thông tin tích hợp" để lấy:
   - **Client ID**: ID của kênh thanh toán
   - **Api Key**: Khóa API
   - **Checksum Key**: Khóa để verify signature từ webhook

## Cấu hình Webhook trên payOS

1. Vào phần "Thông tin tích hợp" của kênh thanh toán
2. Thiết lập **Webhook URL**: `https://your-domain.com/api/payment/vietqr`
   - Ví dụ: `https://161c3784f998.ngrok-free.app/api/payment/vietqr` (cho development với ngrok)

## Luồng hoạt động

### 1. Tạo Payment Link (Tùy chọn)

Nếu bạn muốn sử dụng payment link của payOS thay vì QR trực tiếp:

```bash
POST /api/payment/create-link/:appointmentId
```

Response:
```json
{
  "checkoutUrl": "https://pay.payos.vn/web/...",
  "orderCode": 123
}
```

### 2. Webhook tự động cập nhật

Khi khách hàng chuyển khoản thành công, payOS sẽ gửi webhook đến endpoint `/api/payment/vietqr`. Hệ thống sẽ:

1. Verify signature để đảm bảo request đến từ payOS
2. Tìm appointment theo `orderCode` (appointment ID hoặc paymentRef)
3. Tự động cập nhật `paymentStatus = 'PAID'`
4. Emit realtime event để frontend cập nhật ngay lập tức

## Lưu ý

- **orderCode**: Hệ thống sử dụng appointment ID làm orderCode khi tạo payment link
- **Signature Verification**: Tất cả webhook đều được verify signature để đảm bảo an toàn
- **Idempotency**: Hệ thống kiểm tra trạng thái thanh toán trước khi cập nhật để tránh cập nhật nhiều lần

## Testing

Để test webhook trong môi trường development:

1. Sử dụng ngrok để expose local server:
   ```bash
   ngrok http 3000
   ```

2. Cập nhật webhook URL trên payOS với URL từ ngrok

3. Test với payment thật hoặc sử dụng sandbox của payOS (nếu có)

## Troubleshooting

### Webhook không nhận được

- Kiểm tra webhook URL đã được cấu hình đúng trên payOS
- Kiểm tra server có thể nhận request từ internet (không bị firewall chặn)
- Kiểm tra logs để xem có request đến không

### Signature verification failed

- Kiểm tra `PAYOS_CHECKSUM_KEY` đã được set đúng
- Kiểm tra signature được tạo từ `data` object (không phải toàn bộ payload)
- Xem logs để debug signature mismatch

### Appointment không được cập nhật

- Kiểm tra `orderCode` trong webhook có khớp với appointment ID hoặc paymentRef
- Kiểm tra appointment đã tồn tại trong database
- Kiểm tra logs để xem có lỗi gì không

