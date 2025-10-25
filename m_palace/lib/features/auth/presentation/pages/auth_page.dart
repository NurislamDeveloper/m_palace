import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import '../../../../core/localization/localization_service.dart';
import '../bloc/auth_bloc.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../widgets/auth_form.dart';

class AuthPage extends HookWidget {
  const AuthPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AuthBloc(AuthRepositoryImpl()),
      child: const _AuthPageContent(),
    );
  }
}

class _AuthPageContent extends HookWidget {
  const _AuthPageContent();

  @override
  Widget build(BuildContext context) {
    final isLogin = useState(true);
    final formKey = useMemoized(() => GlobalKey<FormState>());

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const SizedBox(height: 40),
              
              // App Logo/Title
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.castle,
                  size: 40,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 24),
              
              Text(
                LocalizationService().translate('app_title'),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              
              Text(
                isLogin.value 
                    ? LocalizationService().translate('sign_in')
                    : LocalizationService().translate('sign_up'),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 40),
              
              // Auth Form
              Expanded(
                child: AuthForm(
                  formKey: formKey,
                  isLogin: isLogin.value,
                  onToggleMode: () {
                    isLogin.value = !isLogin.value;
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
