import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/attachment_item.dart';
import '../../models/compose_screen_payload.dart';
import '../../models/user_profile.dart';
import '../../providers/app_providers.dart';
import '../../utils/app_exception.dart';
import 'sent_screen.dart';

class ComposeEmailScreen extends ConsumerStatefulWidget {
  const ComposeEmailScreen({
    super.key,
    this.payload = const ComposeScreenPayload(),
  });

  final ComposeScreenPayload payload;

  static const routeName = 'compose';
  static const routePath = '/mail/compose';

  @override
  ConsumerState<ComposeEmailScreen> createState() => _ComposeEmailScreenState();
}

class _ComposeEmailScreenState extends ConsumerState<ComposeEmailScreen> {
  final _toController = TextEditingController();
  final _subjectController = TextEditingController();
  final _bodyController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isSending = false;

  UserProfile _buildSenderProfile(User user, UserProfile? profile) {
    if (profile != null) {
      return profile;
    }

    final now = DateTime.now();
    final email = user.email?.trim() ?? '';
    return UserProfile(
      uid: user.uid,
      displayName: user.displayName?.trim().isNotEmpty == true
          ? user.displayName!.trim()
          : (email.isNotEmpty ? email.split('@').first : 'Gmail User'),
      email: email,
      emailLower: email.toLowerCase(),
      createdAt: now,
      updatedAt: now,
    );
  }

  @override
  void dispose() {
    _toController.dispose();
    _subjectController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_isSending || !_formKey.currentState!.validate()) return;

    setState(() => _isSending = true);

    try {
      final user = ref.read(currentUserProvider);
      if (user == null) throw const AppException('Please login first.');

      final profile = ref
          .read(currentUserProfileProvider)
          .maybeWhen(data: (value) => value, orElse: () => null);
      final sender = _buildSenderProfile(user, profile);
      final result = await ref
          .read(emailRepositoryProvider)
          .sendEmail(
            sender: sender,
            recipients: _toController.text.split(','),
            subject: _subjectController.text,
            body: _bodyController.text,
            attachments: const <AttachmentItem>[],
            draft: widget.payload.draft,
          );

      if (!mounted) return;
      final snackBarText = result.externalRecipientCount > 0
          ? 'Sent to ${result.deliveredCount} account(s). ${result.externalRecipientCount} recipient(s) were not found.'
          : 'Email sent successfully!';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(snackBarText)));
      context.go(SentScreen.routePath);
    } catch (e) {
      debugPrint("ERROR: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Compose'),
        actions: [
          IconButton(
            onPressed: _isSending ? null : _send,
            icon: _isSending
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(),
                  )
                : const Icon(Icons.send_rounded),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _toController,
              decoration: const InputDecoration(labelText: 'To'),
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Enter recipient' : null,
            ),
            TextFormField(
              controller: _subjectController,
              decoration: const InputDecoration(labelText: 'Subject'),
            ),
            TextFormField(
              controller: _bodyController,
              maxLines: 10,
              decoration: const InputDecoration(labelText: 'Message'),
            ),
          ],
        ),
      ),
    );
  }
}
