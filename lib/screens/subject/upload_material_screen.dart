import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'dart:io';
import '../../core/constants/app_colors.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_text_field.dart';
import '../../services/material_service.dart';

/// Upload material screen with redesigned 3-step flow and centered layout.
///
/// Layout structure:
/// - Centered column with max-width 560px
/// - Three visually distinct steps with eyebrow labels
/// - Full-width dashed drop zone showing real file info
/// - Shared input style across all fields
/// - Disabled/enabled button based on form completeness
class UploadMaterialScreen extends StatefulWidget {
  const UploadMaterialScreen({super.key});

  @override
  State<UploadMaterialScreen> createState() => _UploadMaterialScreenState();
}

class _UploadMaterialScreenState extends State<UploadMaterialScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _topicController = TextEditingController();
  final _materialService = MaterialService();

  PlatformFile? _selectedFile;
  bool _isUploading = false;
  bool _isProcessing = false;
  String? _processingMessage;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Listen to field changes to update button state
    _subjectController.addListener(_updateButtonState);
    _topicController.addListener(_updateButtonState);
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _topicController.dispose();
    super.dispose();
  }

  void _updateButtonState() {
    setState(() {}); // Rebuild to update button enabled/disabled state
  }

  bool get _isFormComplete {
    return _selectedFile != null &&
        _subjectController.text.trim().isNotEmpty &&
        _topicController.text.trim().isNotEmpty;
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: true, // For web
      );

      if (result != null) {
        final file = result.files.first;
        // Check file size (max 10MB)
        if (file.size > 10 * 1024 * 1024) {
          setState(() {
            _errorMessage = 'File too large. Maximum size is 10MB.';
          });
          return;
        }

        setState(() {
          _selectedFile = file;
          _errorMessage = null;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error picking file: $e';
      });
    }
  }

  Future<void> _handleUpload() async {
    if (!_formKey.currentState!.validate() || !_isFormComplete) {
      return;
    }

    setState(() {
      _isUploading = true;
      _errorMessage = null;
      _processingMessage = 'Uploading your PDF...';
    });

    try {
      // Upload the file
      final materialId = await _materialService.uploadPdf(
        file: _selectedFile!,
        subject: _subjectController.text.trim(),
        topic: _topicController.text.trim(),
      );

      setState(() {
        _isUploading = false;
        _isProcessing = true;
        _processingMessage = 'Reading your PDF...';
      });

      // Poll for status
      await _pollForStatus(materialId);
    } catch (e) {
      setState(() {
        _isUploading = false;
        _isProcessing = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _pollForStatus(String materialId) async {
    const maxAttempts = 60; // 60 * 2 seconds = 2 minutes max
    int attempts = 0;

    while (attempts < maxAttempts) {
      try {
        final status = await _materialService.getMaterialStatus(materialId);

        if (status['status'] == 'ready') {
          // Success! Navigate to quiz with generated questions
          if (mounted) {
            context.pushReplacement(
              '/quiz?subject=${_subjectController.text.trim()}&topic=${_topicController.text.trim()}&materialId=$materialId',
            );
          }
          return;
        } else if (status['status'] == 'failed') {
          setState(() {
            _isProcessing = false;
            _errorMessage =
                'Couldn\'t generate questions from this file. Try a clearer PDF.';
          });
          return;
        }

        // Still processing
        setState(() {
          if (attempts < 10) {
            _processingMessage = 'Reading your PDF...';
          } else {
            _processingMessage = 'Generating questions...';
          }
        });

        await Future.delayed(const Duration(seconds: 2));
        attempts++;
      } catch (e) {
        setState(() {
          _isProcessing = false;
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
        });
        return;
      }
    }

    // Timeout
    setState(() {
      _isProcessing = false;
      _errorMessage =
          'Processing is taking longer than expected. Please try again later.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: AppBar(
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, AppColors.primaryDark],
              ),
            ),
          ),
          foregroundColor: Colors.white,
          title: const Text(
            'Upload Study Material',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 18,
            ),
          ),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
        ),
      ),
      body: SafeArea(
        child: _isUploading || _isProcessing
            ? _buildProcessingView()
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: _buildUploadForm(),
                ),
              ),
      ),
    );
  }

  Widget _buildUploadForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Step 1: Select File
            _buildStepSection(
              stepNumber: '1',
              totalSteps: '3',
              title: 'Select File',
              subtitle:
                  'We\'ll analyze your content and create personalized quiz questions for you.',
              child: _buildFileDropZone(),
            ),
            const SizedBox(height: 32),

            // Step 2: Name It
            _buildStepSection(
              stepNumber: '2',
              totalSteps: '3',
              title: 'Name It',
              child: Column(
                children: [
                  AppTextField(
                    controller: _subjectController,
                    label: 'Subject',
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Subject is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _topicController,
                    label: 'Topic',
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Topic is required';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Step 3: Generate
            _buildStepSection(
              stepNumber: '3',
              totalSteps: '3',
              title: 'Generate',
              child: Column(
                children: [
                  // Error message
                  if (_errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.error.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: AppColors.error,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.error,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Generate button
                  AppButton(
                    label: 'Generate Quiz',
                    onPressed: _isFormComplete ? _handleUpload : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds a step section with eyebrow label
  Widget _buildStepSection({
    required String stepNumber,
    required String totalSteps,
    required String title,
    String? subtitle,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Eyebrow label
        Text(
          'STEP $stepNumber OF $totalSteps',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),

        // Title
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),

        // Optional subtitle
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ],

        const SizedBox(height: 16),

        // Content
        child,
      ],
    );
  }

  /// Full-width dashed drop zone showing real file info when selected
  Widget _buildFileDropZone() {
    final bool hasFile = _selectedFile != null;

    return GestureDetector(
      onTap: _pickFile,
      child: Container(
        width: double.infinity,
        height: 120,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: hasFile
                ? AppColors.primary
                : AppColors.primary.withOpacity(0.3),
            width: 2,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
          // Dashed border effect
          boxShadow: hasFile
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: hasFile ? _buildFileInfo() : _buildFilePlaceholder(),
      ),
    );
  }

  Widget _buildFilePlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.upload_file,
          size: 40,
          color: AppColors.primary.withOpacity(0.6),
        ),
        const SizedBox(height: 8),
        Text(
          'Tap to select a PDF file',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Maximum size: 10MB',
          style: TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary.withOpacity(0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildFileInfo() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              // PDF icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.picture_as_pdf,
                  color: AppColors.error,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),

              // File details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _selectedFile!.name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${(_selectedFile!.size / 1024 / 1024).toStringAsFixed(2)} MB',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              // Check icon
              Icon(
                Icons.check_circle,
                color: AppColors.success,
                size: 24,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Change file link
          TextButton(
            onPressed: _pickFile,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'Change file',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProcessingView() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated mascot
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: 1),
                duration: const Duration(milliseconds: 800),
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: 0.9 + (value * 0.1),
                    child: Opacity(
                      opacity: value,
                      child: child,
                    ),
                  );
                },
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.primary.withOpacity(0.15),
                        AppColors.primary.withOpacity(0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(60),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      '🤔',
                      style: TextStyle(fontSize: 56),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Progress indicator
              SizedBox(
                width: 200,
                child: LinearProgressIndicator(
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              ),
              const SizedBox(height: 24),

              // Status message
              Text(
                _processingMessage ?? 'Processing...',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'This usually takes 10-20 seconds',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
