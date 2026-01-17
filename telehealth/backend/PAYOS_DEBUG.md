# Hướng dẫn Debug payOS Webhook

## Kiểm tra Environment Variables

Đảm bảo các biến sau đã được set trong file `.env`:

```env
PAYOS_CLIENT_ID=your_client_id
PAYOS_API_KEY=your_api_key
PAYOS_CHECKSUM_KEY=your_checksum_key
APP_BASE_URL=https://your-domain.com
```

## Kiểm tra Logs

Khi server khởi động, bạn sẽ thấy logs:
- `PAYOS_CHECKSUM_KEY loaded (length: XX)` - Nếu thấy log này, checksum key đã được load
- Nếu không thấy, kiểm tra lại file `.env`

## Khi nhận Webhook

Khi payOS gửi webhook, bạn sẽ thấy logs chi tiết:

```
=== PAYOS WEBHOOK RECEIVED ===
Full payload: {...}
Payload keys: code, desc, data, signature
Has data: true/false
Has signature: true/false
Has code: true/false
```

## Các lỗi thường gặp

### 1. "PAYOS_CHECKSUM_KEY is not set"
- **Nguyên nhân**: Biến môi trường chưa được set
- **Giải pháp**: Kiểm tra file `.env` và restart server

### 2. "Missing data in webhook payload"
- **Nguyên nhân**: PayOS gửi payload không đúng format
- **Giải pháp**: Xem log "Full payload" để kiểm tra format thực tế

### 3. "Invalid webhook signature"
- **Nguyên nhân**: 
  - Checksum key sai
  - PayOS tạo signature khác cách verify của chúng ta
- **Giải pháp**: 
  - Kiểm tra lại checksum key trên payOS dashboard
  - Xem log "Signature mismatch" để debug

## Test Webhook

Bạn có thể test webhook bằng cách gửi request thủ công:

```bash
curl -X POST https://your-domain.com/api/payment/vietqr \
  -H "Content-Type: application/json" \
  -d '{
    "code": "00",
    "desc": "Success",
    "data": {
      "orderCode": 123,
      "amount": 100000,
      "description": "Test",
      "accountNumber": "1234567890",
      "reference": "REF123",
      "transactionDateTime": "2024-01-01T00:00:00",
      "currency": "VND",
      "paymentLinkId": "test",
      "code": "00",
      "desc": "Success"
    },
    "signature": "test_signature"
  }'
```

## Kiểm tra trên payOS Dashboard

1. Vào [https://my.payos.vn](https://my.payos.vn)
2. Chọn kênh thanh toán
3. Xem phần "Webhook" để kiểm tra:
   - Webhook URL đã được set đúng chưa
   - Có lỗi gì từ webhook không
   - Logs của các webhook requests

## Debug Steps

1. **Kiểm tra server logs** khi nhận webhook
2. **Xem payload đầy đủ** trong logs
3. **Kiểm tra checksum key** có đúng không
4. **So sánh signature** được tính với signature nhận được
5. **Kiểm tra format payload** có đúng với DTO không

