import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/repositories/profile_repository.dart';
import 'package:mama_story_flutter/repositories/notification_repository.dart';
import 'package:mama_story_flutter/repositories/commission_repository.dart';
import 'package:mama_story_flutter/repositories/comic_request_repository.dart';
import 'package:mama_story_flutter/providers/authentication/auth_provider.dart';
import 'package:mama_story_flutter/core/constants/environtments.dart';
import 'package:mama_story_flutter/repositories/config_repository.dart';
import 'package:mama_story_flutter/services/credit_service.dart';

class ComicSouvenirOrderScreen extends ConsumerStatefulWidget {
  const ComicSouvenirOrderScreen({super.key, this.authorId, this.comicTitle});

  final int? authorId;
  final String? comicTitle;

  @override
  ConsumerState<ComicSouvenirOrderScreen> createState() => _ComicSouvenirOrderScreenState();
}

class _ComicSouvenirOrderScreenState extends ConsumerState<ComicSouvenirOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController(
      text: widget.comicTitle != null ? "Judul Komik: ${widget.comicTitle}" : "",
    );
  }

  bool _isSubmitting = false;

  Future<void> _submitOrder() async {
    // Trigger rebuild
    if (!_formKey.currentState!.validate()) return;

    // Check credit
    final authState = ref.read(authProvider);
    final currentCredit = authState.value?.user?.kredit ?? 0.0;
    final cost = CreditService.getCreditRequirement('request_comic');

    if (currentCredit < cost) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Token tidak mencukupi (Butuh ${CreditService.formatCredit(cost)} Token, "
              "Kamu punya ${CreditService.formatCredit(currentCredit)}).",
            ),
          ),
        );
      }
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final authNotifier = ref.read(authProvider.notifier);
      final profileRepo = ref.read(profileRepositoryProvider);

      // Deduct Credit
      await authNotifier.updateCredit(
        amount: cost,
        description: 'order komik sovenir',
        repo: profileRepo,
      );

      // Create commission (100 * cost = 2000 credits? or logic based on profit share?)
      // Assuming same logic: cost * 100 or specific amount.
      // Reading gives 100 for 1 cost.
      // Print HD gives 1000 (10 * 100).
      // Order Sovenir cost 20. So maybe 2000? Let's use cost * 100 for consistency.
      final requestDetails =
          "Judul: ${widget.comicTitle ?? '-'}\nNama: ${_nameController.text}\nNo Tlp: ${_phoneController.text}\nAlamat: ${_addressController.text}\nCatatan: ${_notesController.text}";

      if (widget.authorId != null) {
        try {
          final commissionAmount = CreditService.getAuthorCommission(cost);
          await ref.read(commissionRepositoryProvider).create({
            "id_user": widget.authorId,
            "kredit": commissionAmount,
            "keterangan": "Seseorang memesan komik sovenir dari ceritamu 🎁",
            "type": "request",
            "created_at": DateTime.now().toIso8601String(),
          });


          await ref.read(notificationRepositoryProvider).create({
            "user_id": widget.authorId!,
            "type": "commission",
            "title": "Yeay dapat ${CreditService.formatCredit(commissionAmount)} token",
            "message": "Seseorang memesan komik sovenir dari ceritamu 🎁",
          });

          // Notification to Author about the request
          await ref.read(notificationRepositoryProvider).create({
            "user_id": widget.authorId!,
            "type": "request_comic",
            "title": "Ada yang request komik '${widget.comicTitle ?? '-'}'",
            "message": requestDetails,
          });
        } catch (e) {
          // Ignore error
        }
      }

      // Notify User
      final user = authState.value?.user;
      if (user?.idUsers != null) {
        // Call API
        await ref.read(comicRequestRepositoryProvider).createComicRequest({
          "recipient_name": _nameController.text,
          "phone_number": _phoneController.text,
          "shipping_address": _addressController.text,
          "notes": _notesController.text,
        });

        // Create notification for user
        await ref.read(notificationRepositoryProvider).create({
          "user_id": user!.idUsers,
          "type": "request_comic",
          "title": "kamu berhasil request komik '${widget.comicTitle ?? '-'}'",
          "message": requestDetails,
          "data": "",
        });

        // Send Email Notification via Backend
        final now = DateTime.now();
        final formattedDate =
            "${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";

        final emailHtml =
            '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <style>
    body {
      font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
      background-color: #f5f5f5;
      margin: 0;
      padding: 20px;
    }
    .container {
      max-width: 600px;
      margin: 0 auto;
      background-color: #ffffff;
      border-radius: 12px;
      overflow: hidden;
      box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
    }
    .header {
      background: linear-gradient(135deg, #78C841 0%, #64A736 100%);
      color: white;
      padding: 30px 20px;
      text-align: center;
    }
    .header h1 {
      margin: 0;
      font-size: 28px;
      font-weight: 700;
    }
    .header p {
      margin: 10px 0 0 0;
      font-size: 16px;
      opacity: 0.95;
    }
    .content {
      padding: 30px 20px;
    }
    .comic-info {
      background: linear-gradient(135deg, #FD004C 0%, #D3003F 100%);
      border-radius: 8px;
      padding: 20px;
      margin-bottom: 25px;
      color: white;
    }
    .comic-info h2 {
      margin: 0 0 15px 0;
      font-size: 22px;
      font-weight: 700;
    }
    .info-row {
      display: flex;
      align-items: center;
      margin-bottom: 10px;
      font-size: 15px;
    }
    .info-row:last-child {
      margin-bottom: 0;
    }
    .info-label {
      font-weight: 600;
      min-width: 120px;
      opacity: 0.9;
    }
    .info-value {
      flex: 1;
    }
    .section {
      background-color: #f8f9fa;
      border-radius: 8px;
      padding: 20px;
      margin-bottom: 20px;
    }
    .section h3 {
      margin: 0 0 15px 0;
      color: #006376;
      font-size: 18px;
      font-weight: 700;
      border-bottom: 2px solid #78C841;
      padding-bottom: 8px;
    }
    .detail-item {
      margin-bottom: 12px;
      padding: 10px;
      background-color: white;
      border-radius: 6px;
      border-left: 3px solid #78C841;
    }
    .detail-item:last-child {
      margin-bottom: 0;
    }
    .detail-label {
      font-weight: 600;
      color: #006376;
      font-size: 14px;
      margin-bottom: 4px;
    }
    .detail-value {
      color: #2F4858;
      font-size: 15px;
    }
    .footer {
      background-color: #f8f9fa;
      padding: 20px;
      text-align: center;
      border-top: 1px solid #e0e0e0;
    }
    .footer p {
      margin: 5px 0;
      color: #748590;
      font-size: 13px;
    }
    .badge {
      display: inline-block;
      background-color: #FF9B2F;
      color: white;
      padding: 4px 12px;
      border-radius: 12px;
      font-size: 12px;
      font-weight: 600;
      margin-left: 10px;
    }
  </style>
</head>
<body>
  <div class="container">
    <div class="header">
      <h1>🎉 Pesanan Komik Sovenir Baru!</h1>
      <p>Ada pesanan baru dari <strong>${user.username ?? user.fullName ?? 'User'}</strong></p>
    </div>
    
    <div class="content">
      <div class="comic-info">
        <h2>📚 Informasi Komik</h2>
        <div class="info-row">
          <span class="info-label">Judul Komik:</span>
          <span class="info-value"><strong>${widget.comicTitle ?? 'Tidak ada judul'}</strong></span>
        </div>
        <div class="info-row">
          <span class="info-label">Publisher:</span>
          <span class="info-value">${user.username ?? user.fullName ?? 'Unknown'}</span>
        </div>
        <div class="info-row">
          <span class="info-label">Tanggal Request:</span>
          <span class="info-value">$formattedDate WIB</span>
        </div>
      </div>
      
      <div class="section">
        <h3>📦 Detail Pengiriman</h3>
        <div class="detail-item">
          <div class="detail-label">Nama Penerima</div>
          <div class="detail-value">${_nameController.text}</div>
        </div>
        <div class="detail-item">
          <div class="detail-label">Telepon / WhatsApp</div>
          <div class="detail-value">${_phoneController.text}</div>
        </div>
        <div class="detail-item">
          <div class="detail-label">Alamat Lengkap</div>
          <div class="detail-value">${_addressController.text}</div>
        </div>
        ${_notesController.text.isNotEmpty ? '''
        <div class="detail-item">
          <div class="detail-label">Catatan Tambahan</div>
          <div class="detail-value">${_notesController.text}</div>
        </div>
        ''' : ''}
      </div>
      
      <div class="section">
        <h3>👤 Informasi Pemesan</h3>
        <div class="detail-item">
          <div class="detail-label">Username</div>
          <div class="detail-value">${user.username ?? '-'}</div>
        </div>
        <div class="detail-item">
          <div class="detail-label">Nama Lengkap</div>
          <div class="detail-value">${user.fullName ?? '-'}</div>
        </div>
        <div class="detail-item">
          <div class="detail-label">Email</div>
          <div class="detail-value">${user.email ?? '-'}</div>
        </div>
      </div>
    </div>
    
    <div class="footer">
      <p><strong>⚡ Mohon segera diproses!</strong></p>
      <p><em>Email otomatis dari MamaStoria App</em></p>
      <p style="color: #97A4AC; font-size: 11px; margin-top: 10px;">© ${now.year} MamaStoria. All rights reserved.</p>
    </div>
  </div>
</body>
</html>
        ''';

        // Fetch config email_cetak
        String targetEmail = Env.emailAdmin;
        try {
          final config = await ref.read(configProvider('email_cetak').future);
          if (config.valueConfig != null) {
            targetEmail = config.valueConfig!;
          }
        } catch (e) {
          debugPrint('Failed to get email config: $e');
        }

        // Send Email Notification via Backend
        try {
          await ref.read(notificationRepositoryProvider).sendEmail({
            "emailTo": targetEmail,
            "title": '🚀 Order Komik Sovenir Baru [${user.username ?? 'User'}]',
            "message": emailHtml,
          });
        } catch (emailError) {
          // Log error but don't fail the entire order success flow
          debugPrint("Failed to send email notification: $emailError");
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Order berhasil dikirim!")));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Gagal mengirim order: $e")));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cost = CreditService.getCreditRequirement('request_comic');
    return Scaffold(
      appBar: AppBar(title: const Text("Request Order Komik Sovenir")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.padding),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Isi form berikut untuk memesan komik fisik sebagai sovenir.",
                style: TextStyle(color: AppColors.neutral50),
              ),
              const SizedBox(height: AppSpacing.neighbor),

              // Name
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: "Nama Penerima",
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Nama wajib diisi' : null,
              ),
              const SizedBox(height: AppSpacing.neighbor),

              // Phone
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: "Nomor Telepon / WhatsApp",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                validator: (v) => v == null || v.isEmpty ? 'Nomor telepon wajib diisi' : null,
              ),
              const SizedBox(height: AppSpacing.neighbor),

              // Address
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: "Alamat Lengkap Pengiriman",
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                maxLines: 3,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Alamat wajib diisi';
                  if (v.length < 10) return 'Alamat minimal 10 karakter';
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.neighbor),

              // Notes
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: "Catatan Tambahan (misal: Judul Komik)",
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: AppSpacing.stranger),

              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isSubmitting ? null : _submitOrder,
                  child: _isSubmitting
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text("Kirim Request (${CreditService.formatCredit(cost)} Token)"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
