import 'package:katchny/core/utils/colors_manger.dart';
import 'dart:typed_data';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/core/utils/routes_manger.dart';
import 'package:katchny/database_manger/model/user_dm.dart';
import 'package:katchny/presentation/screens/settings/settings_avatar.dart';
import 'package:katchny/presentation/screens/settings/settings_tile.dart';
import 'package:katchny/presentation/screens/widgets/custom_text_field.dart';
import 'package:katchny/presentation/screens/widgets/error_dialog.dart';
import 'package:katchny/presentation/screens/widgets/primary_button.dart';
import 'package:katchny/presentation/screens/widgets/secondary_button.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, required this.profile});
  final UserDm profile;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _name;
  late final TextEditingController _age;
  late final TextEditingController _height;
  late final TextEditingController _weight;
  late final TextEditingController _goal;
  late String? _fitness;
  Uint8List? _photo;
  String? _photoContentType;
  bool _removePhoto = false;
  bool _saving = false;
  static const _levels = ['beginner', 'intermediate', 'advanced'];

  @override
  void initState() {
    super.initState();
    final profile = widget.profile;
    _name = TextEditingController(text: profile.fullName);
    _age = TextEditingController(text: profile.age?.toString() ?? '');
    _height = TextEditingController(text: profile.heightCm?.toString() ?? '');
    _weight = TextEditingController(text: profile.weightKg?.toString() ?? '');
    _goal = TextEditingController(text: profile.fitnessGoal ?? '');
    _fitness =
        _levels.contains(profile.fitnessLevel) ? profile.fitnessLevel : null;
  }

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _height.dispose();
    _weight.dispose();
    _goal.dispose();
    super.dispose();
  }

  void _photoOptions() {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.noHeader,
      body: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('Change Image', style: AppStyles.title(context)),
        ListTile(
            leading: const Icon(Icons.camera_alt_outlined),
            title: const Text('Camera'),
            onTap: () {
              Navigator.pop(context);
              _pickPhoto(ImageSource.camera);
            }),
        ListTile(
            leading: const Icon(Icons.image_outlined),
            title: const Text('Gallery'),
            onTap: () {
              Navigator.pop(context);
              _pickPhoto(ImageSource.gallery);
            }),
        if (_photo != null ||
            (!_removePhoto && (widget.profile.photoUrl?.isNotEmpty ?? false)))
          ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Remove photo'),
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  _photo = null;
                  _removePhoto = true;
                });
              }),
      ]),
    ).show();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final image = await ImagePicker()
          .pickImage(source: source, maxWidth: 1024, imageQuality: 80);
      if (image == null) return;
      final bytes = await image.readAsBytes();
      if (!mounted) return;
      if (bytes.length > 5 * 1024 * 1024) {
        ErrorDialog.show(context, 'Select an image under 5 MB.');
        return;
      }
      setState(() {
        _photo = bytes;
        _photoContentType = image.mimeType ?? 'image/jpeg';
        _removePhoto = false;
      });
    } catch (_) {
      if (mounted) {
        ErrorDialog.show(context, 'Could not open the selected image source.');
      }
    }
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final age = int.tryParse(_age.text.trim());
    final height = int.tryParse(_height.text.trim());
    final weight = double.tryParse(_weight.text.trim().replaceAll(',', '.'));
    final goal = _goal.text.trim();
    if (name.isEmpty ||
        name.length > 100 ||
        goal.length > 100 ||
        (_age.text.trim().isNotEmpty &&
            (age == null || age < 1 || age > 120)) ||
        (_height.text.trim().isNotEmpty &&
            (height == null || height < 20 || height > 300)) ||
        (_weight.text.trim().isNotEmpty &&
            (weight == null ||
                !weight.isFinite ||
                weight < 1 ||
                weight > 700))) {
      ErrorDialog.show(
          context, 'Check your name and fitness measurements before saving.');
      return;
    }
    setState(() => _saving = true);
    Reference? uploaded;
    try {
      final profile = widget.profile;
      String? photoUrl = _removePhoto ? null : profile.photoUrl;
      final bytes = _photo;
      if (bytes != null) {
        final name = DateTime.now().microsecondsSinceEpoch.toString();
        uploaded =
            FirebaseStorage.instance.ref('profile_photos/${profile.id}/$name');
        await uploaded.putData(
            bytes, SettableMetadata(contentType: _photoContentType));
        photoUrl = await uploaded.getDownloadURL();
      }
      final split = name.split(RegExp(r'\s+'));
      final changes = <String, dynamic>{
        'first_name': split.first,
        'last_name': split.skip(1).join(' '),
        'age': age ?? profile.age,
        'height_cm': height,
        'weight_kg': weight,
        'fitness_goal': goal.isEmpty ? null : goal,
        'fitness_level': _fitness ?? profile.fitnessLevel,
        'photo_url': photoUrl,
      };
      await FirebaseFirestore.instance
          .collection(UserDm.collectionName)
          .doc(profile.id)
          .update(changes);
      final previousUrl = profile.photoUrl;
      final updated =
          UserDm.fromFireStore({...profile.toFireStore(), ...changes});
      UserDm.currentUser = updated;
      if (previousUrl != null &&
          previousUrl.isNotEmpty &&
          previousUrl != photoUrl) {
        try {
          final old = FirebaseStorage.instance.refFromURL(previousUrl);
          if (old.fullPath.startsWith('profile_photos/${profile.id}/')) {
            await old.delete();
          }
        } catch (_) {
          // The profile already points to the new image.
        }
      }
      if (mounted) Navigator.pop(context, true);
    } on FirebaseException {
      if (uploaded != null) {
        try {
          await uploaded.delete();
        } on FirebaseException {/* Best-effort cleanup. */}
      }
      if (mounted) {
        ErrorDialog.show(context,
            'Could not save your profile. Check your connection and try again.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _photo;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
          child: ListView(
        padding: REdgeInsets.all(16),
        children: [
          Center(
              child: SettingsAvatar(
            profile: widget.profile,
            onPhotoTap: _saving ? null : _photoOptions,
            preview: bytes == null
                ? (_removePhoto
                    ? ColoredBox(
                        color: context.palette.card,
                        child: Icon(Icons.person_outline))
                    : null)
                : Image.memory(bytes, fit: BoxFit.cover),
          )),
          SizedBox(height: 10.h),
          Text(widget.profile.email,
              style: AppStyles.subtitle(context), textAlign: TextAlign.center),
          SizedBox(height: 20.h),
          CustomTextField(controller: _name, label: 'Name', hint: 'Your name'),
          SizedBox(height: 12.h),
          SettingsTile(
              icon: Icons.lock_outline,
              title: 'Change Password',
              onTap: () =>
                  Navigator.pushNamed(context, RoutesManger.changePassword)),
          Row(children: [
            Expanded(
                child: CustomTextField(
                    controller: _age,
                    label: 'Age',
                    hint: 'Years',
                    keyboardType: TextInputType.number)),
            SizedBox(width: 8.w),
            Expanded(
                child: CustomTextField(
                    controller: _height,
                    label: 'Height',
                    hint: 'cm',
                    keyboardType: TextInputType.number)),
            SizedBox(width: 8.w),
            Expanded(
                child: CustomTextField(
                    controller: _weight,
                    label: 'Weight',
                    hint: 'kg',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true))),
          ]),
          SizedBox(height: 12.h),
          CustomTextField(
              controller: _goal, label: 'Fitness goal', hint: 'Your goal'),
          SizedBox(height: 12.h),
          DropdownButtonFormField<String>(
            initialValue: _fitness,
            decoration: const InputDecoration(
                labelText: 'Activity Level', border: OutlineInputBorder()),
            items: const [
              DropdownMenuItem(value: 'beginner', child: Text('Beginner')),
              DropdownMenuItem(
                  value: 'intermediate', child: Text('Intermediate')),
              DropdownMenuItem(value: 'advanced', child: Text('Advanced')),
            ],
            onChanged:
                _saving ? null : (value) => setState(() => _fitness = value),
          ),
          SizedBox(height: 20.h),
          Row(children: [
            Expanded(
                flex: 2,
                child: PrimaryButton(
                    label: 'Save Changes',
                    onPressed: _save,
                    isLoading: _saving)),
            SizedBox(width: 10.w),
            Expanded(
                child: SecondaryButton(
                    label: 'Cancel',
                    onPressed: _saving ? null : () => Navigator.pop(context))),
          ]),
        ],
      )),
    );
  }
}
