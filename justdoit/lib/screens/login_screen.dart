import 'package:flutter/material.dart';

import '../services/storage_helper.dart';
import '../team_crud_template.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, required this.onLogin});

  final ValueChanged<String> onLogin;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _name = TextEditingController();
  final _storage = StorageHelper();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadName();
  }

  Future<void> _loadName() async {
    try {
      final saved = await _storage.readProfileName();
      if (mounted && !_saving && _name.text.isEmpty && saved != null) {
        _name.text = saved;
      }
    } catch (_) {
      if (mounted) {
        _warn('Could not load your saved name. Enter your name to continue.');
      }
    }
  }

  void _warn(String message) {
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _continue() async {
    if (_saving) return;
    final name = _name.text.trim();
    if (name.isEmpty) {
      _warn('Enter your name to continue.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      await _storage.saveProfileName(name);
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        _warn('Could not save your profile. Please try again.');
      }
      return;
    }
    if (mounted) widget.onLogin(name);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: CircleAvatar(
                        radius: 28,
                        backgroundColor: themeColor,
                        child: Icon(itemIcon, color: Colors.white, size: 30),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(appTitle,
                        style:
                            Theme.of(context).textTheme.headlineLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: themeColor,
                                )),
                    const SizedBox(height: 8),
                    const Text(
                        'Enter your name to open your student competition list.'),
                    const SizedBox(height: 26),
                    TextField(
                      key: const Key('profileName'),
                      controller: _name,
                      enabled: !_saving,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _continue(),
                      decoration: const InputDecoration(
                        labelText: 'Full name',
                        hintText: 'e.g. Alex',
                        prefixIcon: Icon(Icons.person_outline),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      key: const Key('continueLogin'),
                      style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52)),
                      onPressed: _saving ? null : _continue,
                      child: Text(_saving ? 'Saving…' : 'Continue'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
