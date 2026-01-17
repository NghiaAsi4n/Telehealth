import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../services/medical_record_service.dart';
import '../../../services/appointment_service.dart';
import '../../../services/notification_service.dart';
import '../../../models/appointment.dart';
import '../../../features/reschedule/doctor_reschedule_proposal_dialog.dart';

class PrescriptionItem {
  String name;
  String dosage;
  String frequency;
  String duration;
  String note;

  PrescriptionItem({
    this.name = '',
    this.dosage = '',
    this.frequency = '',
    this.duration = '',
    this.note = '',
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'dosage': dosage,
      'frequency': frequency,
      'duration': duration,
      'note': note,
    };
  }
}

class PostConsultationFormScreen extends StatefulWidget {
  final Appointment appointment;
  final bool autoCompleteAppointment;
  final String? patientName;

  const PostConsultationFormScreen({
    Key? key,
    required this.appointment,
    this.autoCompleteAppointment = true,
    this.patientName,
  }) : super(key: key);

  @override
  State<PostConsultationFormScreen> createState() => _PostConsultationFormScreenState();
}

class _PostConsultationFormScreenState extends State<PostConsultationFormScreen> 
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  final TextEditingController _diagnosisController = TextEditingController();
  final TextEditingController _icd10Controller = TextEditingController();
  final TextEditingController _treatmentController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  
  DateTime? _followUpDate;
  List<PrescriptionItem> _prescriptions = [PrescriptionItem()];
  
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _diagnosisController.dispose();
    _icd10Controller.dispose();
    _treatmentController.dispose();
    _notesController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (_isLoading) return;

    setState(() => _isLoading = true);

    try {
      final appointmentId = int.tryParse(widget.appointment.id) ?? 0;
      if (appointmentId <= 0) {
        throw Exception('ID lịch hẹn không hợp lệ');
      }

      final validPrescriptions = _prescriptions
          .where((p) => p.name.trim().isNotEmpty)
          .map((p) => p.toJson())
          .toList();

      final hasData = _diagnosisController.text.trim().isNotEmpty ||
          _treatmentController.text.trim().isNotEmpty ||
          validPrescriptions.isNotEmpty ||
          _notesController.text.trim().isNotEmpty;

      if (hasData) {
        await MedicalRecordService().createMedicalRecord(
          appointmentId: appointmentId,
          diagnosis: _diagnosisController.text.trim().isEmpty 
              ? null 
              : _diagnosisController.text.trim(),
          icd10Code: _icd10Controller.text.trim().isEmpty 
              ? null 
              : _icd10Controller.text.trim(),
          treatment: _treatmentController.text.trim().isEmpty 
              ? null 
              : _treatmentController.text.trim(),
          prescription: validPrescriptions.isEmpty ? null : validPrescriptions,
          notes: _notesController.text.trim().isEmpty 
              ? null 
              : _notesController.text.trim(),
          followUpDate: _followUpDate?.toIso8601String(),
        );
      }

      if (widget.autoCompleteAppointment) {
        await AppointmentService().completeAppointment(
          id: appointmentId,
          realEndTime: DateTime.now(),
        );

        if (!mounted) return;
        await _checkRescheduleNotification(context);
      }

      if (!mounted) return;
      Navigator.of(context).pop(true);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle_outline, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.autoCompleteAppointment
                      ? (hasData 
                          ? 'Đã lưu hồ sơ và hoàn thành ca khám' 
                          : 'Đã hoàn thành ca khám')
                      : (hasData 
                          ? 'Đã lưu hồ sơ thành công' 
                          : 'Chưa có thông tin để lưu'),
                ),
              ),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          backgroundColor: Colors.green.shade600,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(child: Text('Lỗi: ${e.toString()}')),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          backgroundColor: Colors.red.shade600,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleSkip() async {
    if (_isLoading) return;

    final cs = Theme.of(context).colorScheme;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: cs.errorContainer.withOpacity(0.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.warning_amber_rounded, color: cs.error),
            ),
            const SizedBox(width: 12),
            const Text('Bỏ qua hồ sơ?'),
          ],
        ),
        content: const Text(
          'Bạn có chắc muốn bỏ qua việc ghi hồ sơ? Bạn có thể ghi sau.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: cs.error,
            ),
            child: const Text('Bỏ qua'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);

    try {
      final appointmentId = int.tryParse(widget.appointment.id) ?? 0;
      if (appointmentId <= 0) {
        throw Exception('ID lịch hẹn không hợp lệ');
      }

      if (widget.autoCompleteAppointment) {
        await AppointmentService().completeAppointment(
          id: appointmentId,
          realEndTime: DateTime.now(),
        );

        if (!mounted) return;
        await _checkRescheduleNotification(context);
      }

      if (!mounted) return;
      Navigator.of(context).pop(true);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.autoCompleteAppointment
                ? 'Đã hoàn thành ca khám'
                : 'Đã bỏ qua ghi hồ sơ',
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi: ${e.toString()}'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          backgroundColor: Colors.red.shade600,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _checkRescheduleNotification(BuildContext context) async {
    try {
      await Future.delayed(const Duration(milliseconds: 1500));
      
      if (!mounted) return;
      
      final notificationService = NotificationService();
      final response = await notificationService.getNotifications(limit: 5, offset: 0);
      
      try {
        final rescheduleNotif = response.notifications.firstWhere(
          (n) => n.type == 'reschedule_proposal' && !n.isRead,
        );
        
        if (rescheduleNotif.data != null && mounted) {
          showDialog(
            context: context,
            barrierDismissible: true,
            builder: (_) => DoctorRescheduleProposalDialog(
              notificationData: rescheduleNotif.data!,
            ),
          ).then((accepted) {
            if (accepted == true) {
              notificationService.markAsRead(rescheduleNotif.id);
            }
          });
        }
      } catch (e) {
        // Không có notification - không cần làm gì
      }
    } catch (e) {
      // Lỗi khi check notification - không cần làm gì
    }
  }

  void _addPrescription() {
    setState(() {
      _prescriptions.add(PrescriptionItem());
    });
  }

  void _removePrescription(int index) {
    setState(() {
      _prescriptions.removeAt(index);
    });
  }

  Future<void> _selectFollowUpDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _followUpDate ?? now.add(const Duration(days: 7)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      locale: const Locale('vi', 'VN'),
    );

    if (picked != null) {
      setState(() {
        _followUpDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: cs.surface,
        surfaceTintColor: cs.surfaceTint,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Hồ sơ bệnh án',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.5,
              ),
            ),
            Text(
              'Ghi nhận thông tin khám bệnh',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          if (_isLoading)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: cs.primary,
                ),
              ),
            ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Thông tin bệnh nhân
              _PatientInfoCard(
                appointment: widget.appointment,
                patientName: widget.patientName,
              ),

              const SizedBox(height: 16),

              // Chẩn đoán - Important section
              _ModernTextField(
                controller: _diagnosisController,
                label: 'Chẩn đoán',
                hint: 'Nhập chẩn đoán của bệnh nhân',
                icon: Icons.medical_services_rounded,
                maxLines: 3,
                isImportant: true,
              ),

              const SizedBox(height: 16),

              // Mã ICD-10
              _ModernTextField(
                controller: _icd10Controller,
                label: 'Mã ICD-10',
                hint: 'Ví dụ: J00, K59.0',
                icon: Icons.code_rounded,
                helperText: 'Mã phân loại bệnh quốc tế (ICD-10)',
              ),

              const SizedBox(height: 16),

              // Điều trị
              _ModernTextField(
                controller: _treatmentController,
                label: 'Phương pháp điều trị',
                hint: 'Mô tả phương pháp điều trị cho bệnh nhân',
                icon: Icons.healing_rounded,
                maxLines: 4,
              ),

              const SizedBox(height: 24),

              // Đơn thuốc
              _PrescriptionSection(
                prescriptions: _prescriptions,
                onAdd: _addPrescription,
                onRemove: _removePrescription,
              ),

              const SizedBox(height: 16),

              // Ghi chú
              _ModernTextField(
                controller: _notesController,
                label: 'Ghi chú thêm',
                hint: 'Thông tin bổ sung về ca khám',
                icon: Icons.notes_rounded,
                maxLines: 4,
              ),

              const SizedBox(height: 16),

              // Lịch tái khám
              _FollowUpDateCard(
                followUpDate: _followUpDate,
                onSelect: _selectFollowUpDate,
                onClear: () => setState(() => _followUpDate = null),
              ),

              const SizedBox(height: 32),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isLoading ? null : _handleSkip,
                      icon: const Icon(Icons.skip_next_rounded),
                      label: const Text('Bỏ qua'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: _isLoading ? null : _handleSave,
                      icon: const Icon(Icons.check_circle_outline_rounded),
                      label: const Text('Lưu và hoàn thành'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// Patient Info Card Widget
class _PatientInfoCard extends StatelessWidget {
  final Appointment appointment;
  final String? patientName;

  const _PatientInfoCard({
    required this.appointment,
    this.patientName,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            cs.primaryContainer,
            cs.primaryContainer.withOpacity(0.7),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: cs.primary.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: cs.primary.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: cs.primary.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Icon(
                  Icons.person_rounded,
                  color: cs.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Thông tin bệnh nhân',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: cs.onPrimaryContainer,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cs.surface.withOpacity(0.9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.badge_rounded,
                      size: 16,
                      color: cs.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        patientName ?? 
                        appointment.patientName ?? 
                        (appointment.patientId != null 
                            ? "ID ${appointment.patientId}" 
                            : "N/A"),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: cs.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
                if (appointment.reason != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: cs.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Lý do khám',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: cs.onSurfaceVariant,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              appointment.reason!,
                              style: TextStyle(
                                fontSize: 13,
                                color: cs.onSurface,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
                if (appointment.symptoms != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.sick_rounded,
                        size: 16,
                        color: cs.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Triệu chứng',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: cs.onSurfaceVariant,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              appointment.symptoms!,
                              style: TextStyle(
                                fontSize: 13,
                                color: cs.onSurface,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Modern Text Field Widget
class _ModernTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final int maxLines;
  final bool isImportant;
  final String? helperText;

  const _ModernTextField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.maxLines = 1,
    this.isImportant = false,
    this.helperText,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isImportant 
              ? cs.error.withOpacity(0.3)
              : cs.outlineVariant.withOpacity(0.5),
          width: isImportant ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isImportant 
                ? cs.error.withOpacity(0.08)
                : cs.shadow.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isImportant
                        ? cs.error.withOpacity(0.1)
                        : cs.primaryContainer.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    size: 16,
                    color: isImportant ? cs.error : cs.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isImportant ? cs.error : cs.primary,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
                if (isImportant)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: cs.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: cs.error.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      'Quan trọng',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: cs.error,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: TextFormField(
              controller: controller,
              maxLines: maxLines,
              style: TextStyle(
                fontSize: 14,
                color: cs.onSurface,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(
                  color: cs.onSurfaceVariant.withOpacity(0.6),
                  fontWeight: FontWeight.w400,
                ),
                helperText: helperText,
                helperMaxLines: 2,
                helperStyle: TextStyle(
                  fontSize: 11,
                  color: cs.onSurfaceVariant,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                filled: true,
                fillColor: cs.surfaceContainerHigh.withOpacity(0.3),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: cs.outlineVariant.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: cs.primary.withOpacity(0.5),
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Prescription Section Widget
class _PrescriptionSection extends StatelessWidget {
  final List<PrescriptionItem> prescriptions;
  final VoidCallback onAdd;
  final void Function(int) onRemove;

  const _PrescriptionSection({
    required this.prescriptions,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: cs.outlineVariant.withOpacity(0.5),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.purple.withOpacity(0.15),
                          Colors.purple.withOpacity(0.08),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.medication_rounded,
                      color: Colors.purple,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Đơn thuốc',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ),
              Container(
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: IconButton(
                  icon: const Icon(Icons.add_rounded),
                  onPressed: onAdd,
                  tooltip: 'Thêm thuốc',
                  iconSize: 22,
                  color: cs.onPrimaryContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...List.generate(prescriptions.length, (index) {
            return _PrescriptionItemCard(
              item: prescriptions[index],
              index: index,
              canRemove: prescriptions.length > 1,
              onRemove: () => onRemove(index),
            );
          }),
        ],
      ),
    );
  }
}

// Prescription Item Card
class _PrescriptionItemCard extends StatelessWidget {
  final PrescriptionItem item;
  final int index;
  final bool canRemove;
  final VoidCallback onRemove;

  const _PrescriptionItemCard({
    required this.item,
    required this.index,
    required this.canRemove,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh.withOpacity(0.5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: cs.outlineVariant.withOpacity(0.3),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.purple.withOpacity(0.2),
                      Colors.purple.withOpacity(0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.purple.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.medication_liquid_rounded,
                      size: 14,
                      color: Colors.purple,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Thuốc ${index + 1}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: Colors.purple,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
              if (canRemove)
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, size: 20),
                  onPressed: onRemove,
                  color: cs.error,
                  tooltip: 'Xóa thuốc',
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            initialValue: item.name,
            decoration: InputDecoration(
              labelText: 'Tên thuốc',
              hintText: 'Ví dụ: Paracetamol 500mg',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              filled: true,
              fillColor: cs.surface,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
            ),
            onChanged: (value) => item.name = value,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: item.dosage,
                  decoration: InputDecoration(
                    labelText: 'Liều lượng',
                    hintText: '500mg',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    filled: true,
                    fillColor: cs.surface,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                  onChanged: (value) => item.dosage = value,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  initialValue: item.frequency,
                  decoration: InputDecoration(
                    labelText: 'Tần suất',
                    hintText: '2 lần/ngày',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    filled: true,
                    fillColor: cs.surface,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                  onChanged: (value) => item.frequency = value,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: item.duration,
                  decoration: InputDecoration(
                    labelText: 'Thời gian',
                    hintText: '7 ngày',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    filled: true,
                    fillColor: cs.surface,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                  onChanged: (value) => item.duration = value,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  initialValue: item.note,
                  decoration: InputDecoration(
                    labelText: 'Ghi chú',
                    hintText: 'Sau ăn',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    filled: true,
                    fillColor: cs.surface,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                  onChanged: (value) => item.note = value,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Follow Up Date Card
class _FollowUpDateCard extends StatelessWidget {
  final DateTime? followUpDate;
  final VoidCallback onSelect;
  final VoidCallback onClear;

  const _FollowUpDateCard({
    required this.followUpDate,
    required this.onSelect,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: followUpDate != null
              ? cs.tertiary.withOpacity(0.3)
              : cs.outlineVariant.withOpacity(0.5),
          width: followUpDate != null ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: followUpDate != null
                ? cs.tertiary.withOpacity(0.08)
                : cs.shadow.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onSelect,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        cs.tertiaryContainer,
                        cs.tertiaryContainer.withOpacity(0.7),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: cs.tertiary.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    Icons.calendar_month_rounded,
                    color: cs.tertiary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Lịch tái khám',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: cs.onSurface,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        followUpDate != null
                            ? DateFormat('EEEE, dd/MM/yyyy', 'vi').format(followUpDate!)
                            : 'Chọn ngày tái khám (tùy chọn)',
                        style: TextStyle(
                          fontSize: 13,
                          color: followUpDate != null
                              ? cs.tertiary
                              : cs.onSurfaceVariant,
                          fontWeight: followUpDate != null
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                if (followUpDate != null)
                  IconButton(
                    icon: const Icon(Icons.clear_rounded),
                    onPressed: onClear,
                    color: cs.onSurfaceVariant,
                    tooltip: 'Xóa ngày tái khám',
                  )
                else
                  Icon(
                    Icons.chevron_right_rounded,
                    color: cs.onSurfaceVariant,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}