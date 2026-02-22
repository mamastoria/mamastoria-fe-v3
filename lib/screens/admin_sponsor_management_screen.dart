import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import '../repositories/profile_repository.dart';
import '../l10n/app_localizations.dart';

class AdminSponsorManagementScreen extends ConsumerStatefulWidget {
  const AdminSponsorManagementScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AdminSponsorManagementScreen> createState() => _AdminSponsorManagementScreenState();
}

class _AdminSponsorManagementScreenState extends ConsumerState<AdminSponsorManagementScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  bool isLoading = false;
  List<dynamic> sponsors = [];

  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSponsors();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadSponsors() async {
    if (!mounted) return;
    setState(() => isLoading = true);
    try {
      final response = await ref.read(profileRepositoryProvider).getAdminSponsors();
      if (!mounted) return;
      if (response.ok == true) {
        setState(() {
          sponsors = response.data is List ? response.data : [response.data];
          isLoading = false;
        });
      } else {
        _showErrorSnackBar(response.message ?? 'Failed to load sponsors');
        setState(() => isLoading = false);
      }
    } on DioException catch (e) {
      if (!mounted) return;
      // Silently ignore cancelled requests
      if (e.type == DioExceptionType.cancel) {
        debugPrint('Request cancelled: ${e.message}');
        setState(() => isLoading = false);
        return;
      }
      _showErrorSnackBar('Failed to load sponsors: ${e.message}');
      setState(() => isLoading = false);
    } catch (e) {
      if (!mounted) return;
      _showErrorSnackBar('Failed to load sponsors: $e');
      setState(() => isLoading = false);
    }
  }

  Future<void> _pickAndUploadLogo() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1024,
        maxHeight: 1024,
      );

      if (image == null) return;
      if (!mounted) return;

      setState(() => isLoading = true);

      // Create FormData for multipart upload
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(image.path, filename: image.name),
      });

      // Upload logo to GCS via admin endpoint
      final uploadResponse = await ref.read(profileRepositoryProvider).uploadSponsorLogo(formData);

      if (!mounted) return;
      if (uploadResponse.ok == true) {
        final data = uploadResponse.data as Map<String, dynamic>;
        final logoUrl = data['logo_url'];
        final logoPath = data['logo_path'];

        // Show success and let user create sponsor with this logo
        if (mounted) {
          _showCreateSponsorDialog(logoUrl, logoPath);
        }
      } else {
        _showErrorSnackBar(uploadResponse.message ?? 'Upload failed');
      }

      setState(() => isLoading = false);
    } on DioException catch (e) {
      if (!mounted) return;
      // Silently ignore cancelled requests
      if (e.type == DioExceptionType.cancel) {
        debugPrint('Upload cancelled: ${e.message}');
        setState(() => isLoading = false);
        return;
      }
      _showErrorSnackBar('Error uploading logo: ${e.message}');
      setState(() => isLoading = false);
    } catch (e) {
      if (!mounted) return;
      _showErrorSnackBar('Error uploading logo: $e');
      setState(() => isLoading = false);
    }
  }

  void _showCreateSponsorDialog(String logoUrl, String logoPath) {
    _nameController.clear();
    _codeController.clear();
    _descriptionController.clear();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Sponsor'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Logo preview
              Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Image.network(
                  logoUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported),
                ),
              ),
              const SizedBox(height: 20),
              // Form fields
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Sponsor Name',
                  hintText: 'e.g., Nike, Adidas',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _codeController,
                decoration: const InputDecoration(
                  labelText: 'Sponsor Code',
                  hintText: 'e.g., nike_2024',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description (Optional)',
                  hintText: 'Sponsor details...',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (_nameController.text.isEmpty || _codeController.text.isEmpty) {
                _showErrorSnackBar('Name and Code are required');
                return;
              }

              await _createSponsor(logoUrl, logoPath);
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  Future<void> _createSponsor(String logoUrl, String logoPath) async {
    try {
      if (!mounted) return;
      setState(() => isLoading = true);

      final response = await ref.read(profileRepositoryProvider).createAdminSponsor({
        'sponsor_name': _nameController.text,
        'sponsor_code': _codeController.text,
        'logo_url': logoUrl,
        'logo_path': logoPath,
        if (_descriptionController.text.isNotEmpty) 'description': _descriptionController.text,
      });

      if (!mounted) return;
      if (response.ok == true) {
        _showSuccessSnackBar('Sponsor created successfully');
        _loadSponsors();
      } else {
        _showErrorSnackBar(response.message ?? 'Failed to create sponsor');
      }

      setState(() => isLoading = false);
    } on DioException catch (e) {
      if (!mounted) return;
      // Silently ignore cancelled requests
      if (e.type == DioExceptionType.cancel) {
        debugPrint('Create sponsor cancelled: ${e.message}');
        setState(() => isLoading = false);
        return;
      }
      _showErrorSnackBar('Error creating sponsor: ${e.message}');
      setState(() => isLoading = false);
    } catch (e) {
      if (!mounted) return;
      _showErrorSnackBar('Error creating sponsor: $e');
      setState(() => isLoading = false);
    }
  }

  Future<void> _updateSponsor(int sponsorId, Map<String, dynamic> updates) async {
    try {
      setState(() => isLoading = true);

      final response = await ref
          .read(profileRepositoryProvider)
          .updateAdminSponsor(sponsorId, updates);

      if (response.ok == true) {
        _showSuccessSnackBar('Sponsor updated successfully');
        _loadSponsors();
      } else {
        _showErrorSnackBar(response.message ?? 'Failed to update sponsor');
      }

      setState(() => isLoading = false);
    } catch (e) {
      _showErrorSnackBar('Error updating sponsor: $e');
      setState(() => isLoading = false);
    }
  }

  Future<void> _deleteSponsor(int sponsorId) async {
    try {
      setState(() => isLoading = true);

      final response = await ref.read(profileRepositoryProvider).deleteAdminSponsor(sponsorId);

      if (response.ok == true) {
        _showSuccessSnackBar('Sponsor deactivated');
        _loadSponsors();
      } else {
        _showErrorSnackBar(response.message ?? 'Failed to deactivate sponsor');
      }

      setState(() => isLoading = false);
    } catch (e) {
      _showErrorSnackBar('Error deactivating sponsor: $e');
      setState(() => isLoading = false);
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: const Text('Sponsor Management'), elevation: 0),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: isLoading ? null : _pickAndUploadLogo,
        icon: const Icon(Icons.add_a_photo),
        label: const Text('Add Sponsor'),
      ),
      body: isLoading && sponsors.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadSponsors,
              child: sponsors.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.image_not_supported, size: 64, color: Colors.grey),
                          const SizedBox(height: 16),
                          const Text(
                            'No sponsors added yet',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: sponsors.length,
                      itemBuilder: (context, index) {
                        final sponsor = sponsors[index];
                        final isActive = sponsor['is_active'] == true;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Logo preview
                                Container(
                                  width: double.infinity,
                                  height: 150,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: isActive ? Colors.green : Colors.grey,
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                    color: Colors.grey[100],
                                  ),
                                  child: Image.network(
                                    sponsor['logo_url'] ?? '',
                                    fit: BoxFit.cover,
                                    loadingBuilder: (_, child, progress) => progress == null
                                        ? child
                                        : const Center(child: CircularProgressIndicator()),
                                    errorBuilder: (_, __, ___) => const Center(
                                      child: Icon(Icons.image_not_supported, size: 48),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                // Sponsor info
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            sponsor['sponsor_name'] ?? 'Unknown',
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Code: ${sponsor['sponsor_code'] ?? 'N/A'}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isActive ? Colors.green : Colors.grey,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        isActive ? 'Active' : 'Inactive',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (sponsor['description'] != null &&
                                    (sponsor['description'] as String).isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(
                                      sponsor['description'],
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                const SizedBox(height: 12),
                                // Action buttons
                                Row(
                                  children: [
                                    if (isActive)
                                      Expanded(
                                        child: ElevatedButton.icon(
                                          onPressed: isLoading
                                              ? null
                                              : () => _showEditDialog(sponsor),
                                          icon: const Icon(Icons.edit, size: 16),
                                          label: const Text('Edit'),
                                        ),
                                      ),
                                    if (isActive) const SizedBox(width: 8),
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: isLoading
                                            ? null
                                            : () => _showDeactivateDialog(sponsor),
                                        icon: Icon(
                                          isActive ? Icons.delete : Icons.restore,
                                          size: 16,
                                        ),
                                        label: Text(isActive ? 'Deactivate' : 'Archived'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: isActive ? Colors.red : Colors.grey,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }

  void _showEditDialog(Map<String, dynamic> sponsor) {
    _nameController.text = sponsor['sponsor_name'] ?? '';
    _descriptionController.text = sponsor['description'] ?? '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Sponsor'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Sponsor Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              await _updateSponsor(sponsor['id_sponsor'], {
                'sponsor_name': _nameController.text,
                'description': _descriptionController.text,
              });
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showDeactivateDialog(Map<String, dynamic> sponsor) {
    final isActive = sponsor['is_active'] == true;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isActive ? 'Deactivate Sponsor?' : 'Archived'),
        content: Text(
          isActive
              ? 'This sponsor will be deactivated and users with this sponsor selected will revert to default watermark.'
              : 'This sponsor is archived.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          if (isActive)
            ElevatedButton(
              onPressed: () async {
                await _deleteSponsor(sponsor['id_sponsor']);
                if (mounted) Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Deactivate'),
            ),
        ],
      ),
    );
  }
}
