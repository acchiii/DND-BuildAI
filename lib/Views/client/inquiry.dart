import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import '../../Services/api_service.dart';
import '../../Services/auth_service.dart';
import '../../Services/inquiry_service.dart';
import '../../theme/app_colors.dart';
import '../../Widgets/client_bottom_nav.dart';
import 'inquiry_status.dart';

class InquiryScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigate;

  const InquiryScreen({super.key, this.onNavigate});

  @override
  State<InquiryScreen> createState() => _InquiryScreenState();
}

class _InquiryScreenState extends State<InquiryScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  String _selectedService = 'Interior design & materials';
  final ImagePicker _imagePicker = ImagePicker();

  String? _selectedFile;
  String? _selectedFilePath;
  Uint8List? _selectedImageBytes;
  bool _isSubmitting = false;

  final List<String> _services = const [
    'Interior design & materials',
    'New construction',
    'Home renovation',
    'Building extension',
    'Other services',
  ];

  @override
  void dispose() {
    _subjectController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _chooseReferenceImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    try {
      final image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
        requestFullMetadata: false,
      );
      if (image == null) return;

      final imageBytes = await image.readAsBytes();
      if (!mounted) return;

      setState(() {
        _selectedFile = image.name;
        _selectedFilePath = image.path;
        _selectedImageBytes = imageBytes;
      });
    } catch (e) {
      if (!mounted) return;
      _showMessage('Unable to open the image picker: $e');
    }
  }

  Future<void> _submitInquiry() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedImageBytes == null && _selectedFilePath == null) {
      _showMessage('Please select a room/reference photo.');
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final user =
          await AuthService.getUser(refresh: true) ??
          await AuthService.getCachedUser();
      final userId = AuthService.userIdFrom(
        user == null ? null : {'user': user},
      );
      if (userId == null) {
        _showMessage('Your session expired. Please sign in again.');
        return;
      }

      final photoPath = await ImageService.uploadImage(
        userId: userId,
        folder: 'inquiries',
        bytes: _selectedImageBytes,
        filePath: _selectedFilePath,
        filename: _selectedFile ?? 'inquiry.jpg',
      );

      final subject = _subjectController.text.trim();
      final description = _descriptionController.text.trim();
      final projectType = subject.isEmpty
          ? _selectedService
          : '$_selectedService - $subject';

      final result = await InquiryService.createInquiry(
        userId: userId,
        projectType: projectType,
        preferredLocation: _locationController.text.trim(),
        description: description,
        roomPhotoPath: photoPath,
        status: 'Pending',
      );

      if (!mounted) return;
      final created = ApiService.unwrapData(result);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => InquiryStatusScreen(
            onNavigate: widget.onNavigate,
            subject: subject.isEmpty ? _selectedService : subject,
            project: 'New inquiry',
            service: _selectedService,
            location: _locationController.text.trim(),
            description: description,
            referenceFileName: _selectedFile,
            status: (created['status'] ?? 'Pending').toString(),
            inquiryId: created['inquiry_id']?.toString(),
            dateSubmitted: created['date_submitted']?.toString(),
          ),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      _showMessage(e.message);
    } catch (e) {
      if (!mounted) return;
      _showMessage('Unable to submit inquiry: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.of(context).background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(15, 10, 15, 20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Share what you have in mind. A DND coordinator will review your request.',
                        style: TextStyle(
                          color: AppColors.of(context).textSecondary,
                          fontSize: 10,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildLabel('Service needed'),
                      const SizedBox(height: 7),
                      _buildDropdown(
                        value: _selectedService,
                        items: _services,
                        onChanged: (value) {
                          setState(() {
                            _selectedService = value ?? _selectedService;
                          });
                        },
                      ),
                      const SizedBox(height: 15),
                      _buildLabel('Inquiry subject'),
                      const SizedBox(height: 7),
                      _buildTextField(
                        controller: _subjectController,
                        hint: 'Enter inquiry subject',
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter an inquiry subject.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),
                      _buildLabel('Project location'),
                      const SizedBox(height: 7),
                      _buildTextField(
                        controller: _locationController,
                        hint: 'Enter project location',
                        suffixIcon: Icons.location_on_outlined,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter the project location.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),
                      _buildLabel('Tell us more'),
                      const SizedBox(height: 7),
                      _buildTextField(
                        controller: _descriptionController,
                        hint: 'Describe your project...',
                        maxLines: 6,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please describe your request.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),
                      _buildLabel('Reference photo'),
                      const SizedBox(height: 8),
                      if (_selectedFile != null && _selectedImageBytes != null)
                        _buildAttachment(
                          fileName: _selectedFile!,
                          imageBytes: _selectedImageBytes!,
                        ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: _chooseReferenceImage,
                        child: Text(
                          _selectedFile == null
                              ? '+ Choose an image'
                              : '+ Replace image',
                          style: TextStyle(
                            color: AppColors.of(context).primary,
                            fontSize: 9,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.of(context).surface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.notifications_none,
                              color: AppColors.of(context).textSecondary,
                              size: 16,
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                'Updates appear in your in-app inbox. DND typically reviews inquiries within 1–2 business days.',
                                style: TextStyle(
                                  color: AppColors.of(context).textSecondary,
                                  fontSize: 9,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton(
                          onPressed: _isSubmitting ? null : _submitInquiry,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.of(context).primary,
                            foregroundColor: AppColors.of(context).black,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(7),
                            ),
                          ),
                          child: _isSubmitting
                              ? SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.of(context).black,
                                  ),
                                )
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.send_outlined, size: 15),
                                    SizedBox(width: 8),
                                    Text(
                                      'Submit inquiry',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Center(
                        child: Text(
                          'Your inquiry will appear in your inbox once reviewed.',
                          style: TextStyle(
                            color: AppColors.of(context).textSecondary,
                            fontSize: 9,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: ClientBottomNav(
        currentIndex: 0,
        onTap:
            widget.onNavigate ??
            (_) => Navigator.of(context).popUntil((route) => route.isFirst),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.maybePop(context),
            icon: Icon(
              Icons.arrow_back,
              color: AppColors.of(context).text,
              size: 20,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CLIENT INQUIRY',
                  style: TextStyle(
                    color: AppColors.of(context).textSecondary,
                    fontSize: 7,
                    letterSpacing: 1.3,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Send an inquiry',
                  style: TextStyle(
                    color: AppColors.of(context).text,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.more_horiz, color: AppColors.of(context).text, size: 20),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        color: AppColors.of(context).text,
        fontSize: 10,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      dropdownColor: AppColors.of(context).surface,
      icon: Icon(
        Icons.keyboard_arrow_down,
        color: AppColors.of(context).textSecondary,
      ),
      style: TextStyle(color: AppColors.of(context).text, fontSize: 10),
      decoration: _fieldDecoration(),
      items: items
          .map(
            (item) => DropdownMenuItem<String>(value: item, child: Text(item)),
          )
          .toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    IconData? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      style: TextStyle(color: AppColors.of(context).text, fontSize: 10),
      validator:
          validator ??
          (value) {
            if (value == null || value.trim().isEmpty)
              return 'This field is required.';
            return null;
          },
      decoration: _fieldDecoration(hint: hint, suffixIcon: suffixIcon),
    );
  }

  InputDecoration _fieldDecoration({String? hint, IconData? suffixIcon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: AppColors.of(context).textSecondary,
        fontSize: 10,
      ),
      filled: true,
      fillColor: AppColors.of(context).surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      suffixIcon: suffixIcon != null
          ? Icon(
              suffixIcon,
              color: AppColors.of(context).textSecondary,
              size: 17,
            )
          : null,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.of(context).border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.of(context).primary),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.of(context).error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.of(context).error),
      ),
    );
  }

  Widget _buildAttachment({
    required String fileName,
    required Uint8List imageBytes,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.of(context).surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Image.memory(
              imageBytes,
              width: 40,
              height: 40,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              fileName,
              style: TextStyle(
                color: AppColors.of(context).textSecondary,
                fontSize: 8,
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              setState(() {
                _selectedFile = null;
                _selectedFilePath = null;
                _selectedImageBytes = null;
              });
            },
            child: Icon(
              Icons.close,
              size: 14,
              color: AppColors.of(context).textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
