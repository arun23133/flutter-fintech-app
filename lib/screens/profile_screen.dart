import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/validators.dart';
import '../state/app_state.dart';
import '../widgets/common_widgets.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  final AppState state;
  const ProfileScreen({super.key, required this.state});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late final TextEditingController _city;

  @override
  void initState() {
    super.initState();
    final p = widget.state.profile;
    _name = TextEditingController(text: p.name);
    _email = TextEditingController(text: p.email);
    _phone = TextEditingController(text: p.phone);
    _city = TextEditingController(text: p.city);
  }

  @override
  void dispose() {
    _name.dispose(); _email.dispose(); _phone.dispose(); _city.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.state.updateProfile(UserProfile(
      name: _name.text.trim(),
      email: _email.text.trim(),
      phone: _phone.text.trim(),
      city: _city.text.trim(),
    ));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Profile saved locally (demo). Nothing was sent anywhere.')));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: ListenableBuilder(
          listenable: widget.state,
          builder: (context, _) => Form(
            key: _formKey,
            child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
              const DemoBanner(),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(children: [
                  CircleAvatar(radius: 36,
                      child: Text(widget.state.profile.initials,
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold))),
                  const SizedBox(height: 10),
                  Text(widget.state.profile.name,
                      style: Theme.of(context).textTheme.titleLarge),
                  Text('${widget.state.profile.city} · Demo account',
                      style: const TextStyle(color: Colors.grey)),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  TextFormField(controller: _name,
                      decoration: const InputDecoration(labelText: 'Full name'),
                      validator: Validators.name),
                  const SizedBox(height: 12),
                  TextFormField(controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Email'),
                      validator: Validators.email),
                  const SizedBox(height: 12),
                  TextFormField(controller: _phone,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                          labelText: 'Mobile number', prefixText: '+91 '),
                      validator: Validators.indianMobile),
                  const SizedBox(height: 12),
                  TextFormField(controller: _city,
                      decoration: const InputDecoration(labelText: 'City'),
                      validator: (v) => Validators.required(v, 'City')),
                  const SizedBox(height: 20),
                  FilledButton(onPressed: _save, child: const Text('Save profile')),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.settings_outlined),
                    label: const Text('Open settings'),
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => SettingsScreen(state: widget.state))),
                  ),
                ]),
              ),
            ]),
          ),
        ),
      );
}
