import { Controller, Post, Body, HttpCode, HttpStatus, Logger, Param, ParseIntPipe } from '@nestjs/common';
import { PaymentService } from './payment.service';
import { PayOSWebhookDto } from './dto/payos-webhook.dto';

@Controller('payment')
export class PaymentController {
  private readonly logger = new Logger(PaymentController.name);

  constructor(private readonly paymentService: PaymentService) {}

  /**
   * Webhook endpoint để nhận thông báo thanh toán từ payOS
   * URL: POST /api/payment/vietqr
   */
  @Post('vietqr')
  @HttpCode(HttpStatus.OK)
  async handlePayOSWebhook(@Body() webhookDto: any) {
    this.logger.log('=== PAYOS WEBHOOK RECEIVED ===');
    this.logger.log(`Full payload: ${JSON.stringify(webhookDto, null, 2)}`);
    this.logger.log(`Payload keys: ${Object.keys(webhookDto || {}).join(', ')}`);
    this.logger.log(`Has data: ${!!webhookDto?.data}`);
    this.logger.log(`Has signature: ${!!webhookDto?.signature}`);
    this.logger.log(`Has code: ${!!webhookDto?.code}`);
    
    try {
      await this.paymentService.handleWebhook(webhookDto);
      return { success: true };
    } catch (error: any) {
      this.logger.error(`Error handling webhook: ${error.message}`, error.stack);
      // Trả về 200 để payOS không retry liên tục, nhưng log lỗi
      return { success: false, error: error.message };
    }
  }

  /**
   * Tạo payment link với payOS cho appointment
   * URL: POST /api/payment/create-link/:appointmentId
   */
  @Post('create-link/:appointmentId')
  async createPaymentLink(@Param('appointmentId', ParseIntPipe) appointmentId: number) {
    this.logger.log(`Creating payment link for appointment ${appointmentId}`);
    
    try {
      const result = await this.paymentService.createPaymentLink(appointmentId);
      return result;
    } catch (error) {
      this.logger.error(`Error creating payment link: ${error.message}`, error.stack);
      throw error;
    }
  }
}

