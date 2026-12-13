import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/presentation/screens/settings/settings_tile.dart';
import 'package:katchny/presentation/screens/widgets/error_dialog.dart';
import 'package:katchny/presentation/screens/widgets/primary_button.dart';
import 'package:katchny/presentation/screens/widgets/secondary_button.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key, required this.userId, this.initialTopic});
  final String userId;
  final String? initialTopic;

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  late final TextEditingController _feedback;
  late String? _topic;
  Uint8List? _attachment;
  String? _mimeType;
  String? _fileName;
  bool _sending = false;

  static const _topics = [
    'Bug report',
    'Feature request',
    'Account deletion',
    'Other'
  ];

  @override
  void initState() {
    super.initState();
    _feedback = TextEditingController();
    _topic = _topics.contains(widget.initialTopic) ? widget.initialTopic : null;
  }

  @override
  void dispose() {
    _feedback.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    try {
      final image = await ImagePicker().pickImage(
          source: ImageSource.gallery, maxWidth: 1600, imageQuality: 80);
      if (image == null) return;
      final bytes = await image.readAsBytes();
      if (!mounted) return;
      if (bytes.length > 5 * 1024 * 1024) {
        ErrorDialog.show(context, 'Choose a screenshot under 5 MB.');
        return;
      }
      setState(() {
        _attachment = bytes;
        _fileName = image.name;
        _mimeType = image.mimeType ?? 'image/jpeg';
      });
    } catch (_) {
      if (mounted) ErrorDialog.show(context, 'Could not access your gallery.');
    }
  }

  Future<void> _send() async {
    final topic = _topic;
    final text = _feedback.text.trim();
    if (topic == null || text.isEmpty || text.length > 500) {
      ErrorDialog.show(
          context, 'Choose a topic and enter up to 500 characters.');
      return;
    }
    setState(() => _sending = true);
    Reference? upload;
    try {
      final ref = FirebaseFirestore.instance.collection('feedback').doc();
      final bytes = _attachment;
      if (bytes != null) {
        upload = FirebaseStorage.instance
            .ref('feedback_attachments/${widget.userId}/${ref.id}');
        await upload.putData(bytes, SettableMetadata(contentType: _mimeType));
      }
      await ref.set({
        'user_id': widget.userId,
        'topic': topic,
        'text': text,
        'attachment_path': upload?.fullPath,
        'created_at': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Feedback submitted.')));
    } on FirebaseException {
      if (upload != null) {
        try {
          await upload.delete();
        } on FirebaseException {/* Best-effort cleanup. */}
      }
      if (mounted) {
        ErrorDialog.show(
            context, 'Could not submit feedback. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Send Feedback')),
      body: SafeArea(
          child: ListView(padding: REdgeInsets.all(20), children: [
        Text('Your feedback helps us improve KATCHNY.',
            style: AppStyles.subtitle(context)),
        SizedBox(height: 16.h),
        DropdownButtonFormField<String>(
          initialValue: _topic,
          decoration: const InputDecoration(
              labelText: 'Subject', border: OutlineInputBorder()),
          items: [
            for (final topic in _topics)
              DropdownMenuItem(value: topic, child: Text(topic))
          ],
          onChanged:
              _sending ? null : (topic) => setState(() => _topic = topic),
        ),
        SizedBox(height: 16.h),
        TextField(
          controller: _feedback,
          enabled: !_sending,
          maxLines: 6,
          maxLength: 500,
          decoration: const InputDecoration(
              labelText: 'Your Feedback',
              alignLabelWithHint: true,
              border: OutlineInputBorder()),
        ),
        SizedBox(height: 12.h),
        SettingsTile(
          icon: Icons.camera_alt_outlined,
          title: _fileName ?? 'Add attachment',
          subtitle:
              _fileName == null ? 'Optional screenshot' : 'Tap to replace',
          onTap: _sending ? null : _pick,
          trailing: _fileName == null
              ? null
              : IconButton(
                  tooltip: 'Remove attachment',
                  onPressed: _sending
                      ? null
                      : () => setState(() {
                            _attachment = null;
                            _fileName = null;
                          }),
                  icon: const Icon(Icons.close),
                ),
        ),
        PrimaryButton(
            label: 'Send Feedback',
            icon: Icons.send_outlined,
            onPressed: _send,
            isLoading: _sending),
        SizedBox(height: 10.h),
        SecondaryButton(
            label: 'Cancel',
            onPressed: _sending ? null : () => Navigator.pop(context)),
      ])),
    );
  }
}
