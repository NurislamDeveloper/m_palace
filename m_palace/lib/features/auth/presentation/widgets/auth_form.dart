import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import '../../../../core/localization/localization_service.dart';
import '../bloc/auth_bloc.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../main_page.dart';

class AuthForm extends HookWidget {
  final bool isLogin;
  final VoidCallback onToggleMode;
  final GlobalKey<FormState> formKey;

  const AuthForm({
    super.key,
    required this.isLogin,
    required this.onToggleMode,
    required this.formKey,
  });

  @override
  Widget build(BuildContext context) {
    final nameController = useTextEditingController();
    final emailController = useTextEditingController();
    final passwordController = useTextEditingController();
    final confirmPasswordController = useTextEditingController();
    final isLoading = useState(false);
    final obscurePassword = useState(true);
    final obscureConfirmPassword = useState(true);

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthLoading) {
          isLoading.value = true;
        } else if (state is AuthAuthenticated) {
          isLoading.value = false;
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => MainPage(userId: state.user.id.toString()),
            ),
          );
        } else if (state is AuthError) {
          isLoading.value = false;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Name field (only for registration)
            if (!isLogin) ...[
              CustomTextField(
                controller: nameController,
                labelText: LocalizationService().translate('name'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return LocalizationService().translate('name_required');
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
            ],
            
            // Email field
            CustomTextField(
              controller: emailController,
              labelText: LocalizationService().translate('email'),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return LocalizationService().translate('email_required');
                }
                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                  return LocalizationService().translate('invalid_email');
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            // Password field
            CustomTextField(
              controller: passwordController,
              labelText: LocalizationService().translate('password'),
              obscureText: obscurePassword.value,
              suffixIcon: IconButton(
                icon: Icon(
                  obscurePassword.value ? Icons.visibility : Icons.visibility_off,
                ),
                onPressed: () {
                  obscurePassword.value = !obscurePassword.value;
                },
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return LocalizationService().translate('password_required');
                }
                if (value.length < 6) {
                  return LocalizationService().translate('password_too_short');
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            // Confirm Password field (only for registration)
            if (!isLogin) ...[
              CustomTextField(
                controller: confirmPasswordController,
                labelText: LocalizationService().translate('confirm_password'),
                obscureText: obscureConfirmPassword.value,
                suffixIcon: IconButton(
                  icon: Icon(
                    obscureConfirmPassword.value ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () {
                    obscureConfirmPassword.value = !obscureConfirmPassword.value;
                  },
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return LocalizationService().translate('password_required');
                  }
                  if (value != passwordController.text) {
                    return LocalizationService().translate('passwords_dont_match');
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
            ] else
              const SizedBox(height: 8),
            
            // Submit button
            CustomButton(
              text: isLogin 
                  ? LocalizationService().translate('sign_in')
                  : LocalizationService().translate('sign_up'),
              isLoading: isLoading.value,
              onPressed: () {
                print('Button pressed! formKey: $formKey');
                print('formKey.currentState: ${formKey.currentState}');
                
                // Debug form data
                print('Form data:');
                print('  Name: "${nameController.text}"');
                print('  Email: "${emailController.text}"');
                print('  Password: "${passwordController.text}"');
                print('  Confirm Password: "${confirmPasswordController.text}"');
                
                if (formKey.currentState!.validate()) {
                  print('Form validation passed!');
                  if (isLogin) {
                    print('Attempting login...');
                    context.read<AuthBloc>().add(
                      AuthLoginRequested(
                        emailController.text.trim(),
                        passwordController.text,
                      ),
                    );
                  } else {
                    print('Attempting registration...');
                    context.read<AuthBloc>().add(
                      AuthRegisterRequested(
                        nameController.text.trim(),
                        emailController.text.trim(),
                        passwordController.text,
                      ),
                    );
                  }
                } else {
                  print('Form validation failed!');
                }
              },
            ),
            const SizedBox(height: 16),
            
            // Toggle mode
            TextButton(
              onPressed: onToggleMode,
              child: Text(
                isLogin
                    ? LocalizationService().translate('dont_have_account')
                    : LocalizationService().translate('already_have_account'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

