import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:mama_story_flutter/providers/commission/commission_provider.dart';
import 'package:mama_story_flutter/providers/withdrawal/withdrawal_provider.dart';
import 'package:mama_story_flutter/services/credit_service.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class WithdrawalScreen extends ConsumerStatefulWidget {
  const WithdrawalScreen({super.key});

  @override
  ConsumerState<WithdrawalScreen> createState() => _WithdrawalScreenState();
}

class _WithdrawalScreenState extends ConsumerState<WithdrawalScreen> {
  late double saldoKomisiToken;
  static const int minWithdrawToken = 100;
  static const double tokenToRupiahRate = 800; // 1 token ≈ Rp800

  final TextEditingController jumlahController = TextEditingController();
  final TextEditingController namaRekeningController = TextEditingController();
  final TextEditingController nomorRekeningController = TextEditingController();
  final TextEditingController namaEWalletController = TextEditingController();
  final TextEditingController nomorEWalletController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController whatsappController = TextEditingController();
  final TextEditingController catatanController = TextEditingController();

  String metodeWithdrawal = 'bank';
  String? namaBank;
  String? namaEWalletProvider;
  bool agreeTerms = false;
  bool isLoading = false;

  String? jumlahError;

  final List<String> bankList = ['BCA', 'BRI', 'Mandiri', 'BNI', 'CIMB Niaga'];
  final List<String> ewalletList = ['OVO', 'DANA', 'GoPay', 'ShopeePay'];

  @override
  void initState() {
    super.initState();
    jumlahController.addListener(_validateJumlah);
    namaRekeningController.addListener(_onFieldChanged);
    nomorRekeningController.addListener(_onFieldChanged);
    namaEWalletController.addListener(_onFieldChanged);
    nomorEWalletController.addListener(_onFieldChanged);
    emailController.addListener(_onFieldChanged);
    whatsappController.addListener(_onFieldChanged);
  }

  void _onFieldChanged() {
    setState(() {});
  }

  void _validateJumlah() {
    final jumlah = double.tryParse(jumlahController.text) ?? 0;
    setState(() {
      if (jumlahController.text.isEmpty) {
        jumlahError = null;
      } else if (jumlah < minWithdrawToken) {
        jumlahError = 'Minimal $minWithdrawToken token'; // Keep for now or localize later if key exists
      } else if (jumlah > saldoKomisiToken) {
        jumlahError =
            'Melebihi saldo komisi (${CreditService.formatCredit(saldoKomisiToken)} token)';
      } else {
        jumlahError = null;
      }
    });
  }

  bool get isFormValid {
    if (jumlahController.text.isEmpty || jumlahError != null) return false;
    if (!agreeTerms) return false;
    if (metodeWithdrawal == 'bank') {
      if (namaBank == null ||
          namaRekeningController.text.isEmpty ||
          nomorRekeningController.text.isEmpty)
        return false;
    } else {
      if (namaEWalletProvider == null ||
          namaEWalletController.text.isEmpty ||
          nomorEWalletController.text.isEmpty)
        return false;
    }
    if (emailController.text.isEmpty || whatsappController.text.isEmpty) return false;
    return true;
  }

  void _submitWithdrawal() {
    if (!isFormValid) return;
    final t = AppLocalizations.of(context)!;
    final jumlah = double.parse(jumlahController.text); // token
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.paymentConfirmWithdrawal),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _summaryRow(
                t.withdrawAmount,
                '${CreditService.formatCredit(jumlah)} token (≈ ${CreditService.formatRupiah(jumlah * tokenToRupiahRate)})',
              ),
              const SizedBox(height: 12),
              _summaryRow(
                t.commonService, // Or a better key for 'Metode' if exists
                metodeWithdrawal == 'bank' ? namaBank ?? '' : namaEWalletProvider ?? '',
              ),
              const SizedBox(height: 12),
              if (metodeWithdrawal == 'bank') ...[
                _summaryRow(t.withdrawAccountName, namaRekeningController.text),
                const SizedBox(height: 12),
                _summaryRow(t.withdrawAccountNumber, nomorRekeningController.text),
              ] else ...[
                _summaryRow(t.withdrawEWalletAccountName, namaEWalletController.text),
                const SizedBox(height: 12),
                _summaryRow(t.withdrawEWalletNumber, nomorEWalletController.text),
              ],
              const SizedBox(height: 12),
              _summaryRow(t.withdrawEmail, emailController.text),
              const SizedBox(height: 12),
              _summaryRow(t.withdrawWhatsApp, whatsappController.text),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: Navigator.of(ctx).pop, child: Text(t.commonCancel)),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _processWithdrawal();
            },
            child: Text(t.commonConfirm),
          ),
        ],
      ),
    );
  }

  Future<void> _processWithdrawal() async {
    final t = AppLocalizations.of(context)!;
    final jumlah = int.tryParse(jumlahController.text) ?? 0;

    // Tentukan data berdasarkan metode
    final String finalBankName = metodeWithdrawal == 'bank'
        ? (namaBank ?? '')
        : (namaEWalletProvider ?? '');
    final String finalAccountNumber = metodeWithdrawal == 'bank'
        ? nomorRekeningController.text
        : nomorEWalletController.text;
    final String finalAccountName = metodeWithdrawal == 'bank'
        ? namaRekeningController.text
        : namaEWalletController.text;

    setState(() => isLoading = true);

    try {
      await ref
          .read(requestWithdrawalControllerProvider.notifier)
          .request(
            amount: jumlah,
            bankName: finalBankName,
            accountNumber: finalAccountNumber,
            accountName: finalAccountName,
            email: emailController.text,
            whatsapp: whatsappController.text,
            note: catatanController.text,
          );

      if (mounted) {
        _resetForm(); // Reset form setelah berhasil
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: Text(t.withdrawSuccessTitle),
            content: Text(t.withdrawSuccessMessage),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.of(ctx).pop(); // Tutup dialog
                  Navigator.of(context).pop(); // Kembali ke halaman komisi
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.paymentFailed(e.toString())), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void _resetForm() {
    jumlahController.clear();
    namaRekeningController.clear();
    nomorRekeningController.clear();
    namaEWalletController.clear();
    nomorEWalletController.clear();
    emailController.clear();
    whatsappController.clear();
    catatanController.clear();
    setState(() {
      metodeWithdrawal = 'bank';
      namaBank = null;
      namaEWalletProvider = null;
      agreeTerms = false;
      jumlahError = null;
    });
  }

  Widget _summaryRow(String label, String value) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: theme.textTheme.bodySmall?.copyWith(color: const Color(0xFF6C757D))),
        const SizedBox(width: 12),
        Flexible(
          child: Text(value, textAlign: TextAlign.right, style: theme.textTheme.bodyMedium),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    // Get current user's available commission (net) in token
    final availableCommAsync = ref.watch(availableCommissionProvider);
    saldoKomisiToken = availableCommAsync.when(
      data: (val) => val.toDouble(),
      loading: () => 0.0,
      error: (_, __) => 0.0,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F8),
      appBar: AppBar(
        title: Text(t.withdrawTitle),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFE9ECEF),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: const Color(0xFF2F7D32).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              PhosphorIconsFill.wallet,
                              color: Color(0xFF2F7D32),
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.commissionAvailable,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: const Color(0xFF6C757D),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${CreditService.formatCredit(saldoKomisiToken)} token (≈ ${CreditService.formatRupiah(saldoKomisiToken * tokenToRupiahRate)})',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: const Color(0xFF2F7D32).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            PhosphorIconsFill.clipboard,
                            color: Color(0xFF2F7D32),
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.withdrawForm,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              t.withdrawFormSubtitle,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: const Color(0xFF6C757D),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFE9ECEF),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.withdrawAmount,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: jumlahController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            decoration: InputDecoration(
                              hintText: t.withdrawAmountHint(
                                minWithdrawToken.toString(),
                                CreditService.formatRupiah(minWithdrawToken * tokenToRupiahRate),
                              ),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                              errorText: jumlahError,
                            ),
                          ),
                          const SizedBox(height: 24),

                          Text(
                            t.withdrawMethod,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: const Color(0xFFE9ECEF)),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              children: [
                                RadioListTile<String>(
                                  value: 'bank',
                                  groupValue: metodeWithdrawal,
                                  onChanged: (value) => setState(() {
                                    metodeWithdrawal = value!;
                                    namaBank = null;
                                  }),
                                  title: Text(t.withdrawBank),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                                  dense: true,
                                ),
                                const Divider(height: 1, color: Color(0xFFE9ECEF)),
                                RadioListTile<String>(
                                  value: 'ewallet',
                                  groupValue: metodeWithdrawal,
                                  onChanged: (value) => setState(() {
                                    metodeWithdrawal = value!;
                                    namaEWalletProvider = null;
                                  }),
                                  title: Text(t.withdrawEWallet),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                                  dense: true,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          if (metodeWithdrawal == 'bank') ...[
                            Text(
                              t.withdrawBankName,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              value: namaBank,
                              items: bankList
                                  .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                                  .toList(),
                              onChanged: (v) => setState(() => namaBank = v),
                              decoration: InputDecoration(
                                hintText: t.withdrawSelectBank,
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              t.withdrawAccountName,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: namaRekeningController,
                              decoration: InputDecoration(
                                hintText: t.withdrawHintName,
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              t.withdrawAccountNumber,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: nomorRekeningController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              decoration: InputDecoration(
                                hintText: t.withdrawHintNumber,
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                          ] else ...[
                            Text(
                              t.withdrawEWalletProvider,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              value: namaEWalletProvider,
                              items: ewalletList
                                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                                  .toList(),
                              onChanged: (v) => setState(() => namaEWalletProvider = v),
                              decoration: InputDecoration(
                                hintText: t.withdrawSelectEWallet,
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              t.withdrawEWalletAccountName,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: namaEWalletController,
                              decoration: InputDecoration(
                                hintText: t.withdrawHintName,
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              t.withdrawEWalletNumber,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: nomorEWalletController,
                              keyboardType: TextInputType.phone,
                              decoration: InputDecoration(
                                hintText: t.withdrawHintPhone,
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],

                          Text(
                            t.withdrawEmail,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              hintText: t.withdrawHintEmail,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            t.withdrawWhatsApp,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: whatsappController,
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(
                              hintText: t.withdrawHintPhone,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            t.withdrawDataUsageWarning,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: const Color(0xFF6C757D),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 20),

                          Text(
                            t.withdrawNote,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: catatanController,
                            maxLines: 3,
                            decoration: InputDecoration(
                              hintText: t.withdrawNoteHint,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFE9ECEF),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: CheckboxListTile(
                        value: agreeTerms,
                        onChanged: (value) => setState(() => agreeTerms = value ?? false),
                        title: Text(
                          t.withdrawAgreement,
                          style: theme.textTheme.bodySmall?.copyWith(fontSize: 13),
                        ),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          if (isLoading)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.3),
                child: Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      const Color(0xFF2F7D32).withOpacity(0.8),
                    ),
                  ),
                ),
              ),
            ),

          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  height: 56,
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF2F7D32),
                      disabledBackgroundColor: const Color(0xFFCED4DA),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: isFormValid ? _submitWithdrawal : null,
                    child: Text(
                      t.withdrawSendRequest,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    jumlahController.dispose();
    namaRekeningController.dispose();
    nomorRekeningController.dispose();
    namaEWalletController.dispose();
    nomorEWalletController.dispose();
    emailController.dispose();
    whatsappController.dispose();
    catatanController.dispose();
    super.dispose();
  }
}
