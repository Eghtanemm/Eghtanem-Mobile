import 'package:egtanem_application/core/constants/constant.dart';
import 'package:egtanem_application/core/routing/extension.dart';
import 'package:egtanem_application/core/routing/routes.dart';
import 'package:egtanem_application/core/utilities/secure_storage.dart';
import 'package:egtanem_application/core/utilities/shared_pref.dart';
import 'package:egtanem_application/features/auth/presentation/manager/login_cubit/login_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:egtanem_application/features/auth/presentation/manager/login_cubit/login_cubit.dart';
import 'package:logger/logger.dart';
import '../../../../core/theme/app_images.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../manager/social_login_cubit/social_login_cubit.dart';
import '../manager/social_login_cubit/social_login_state.dart';
import '../widgets/social_login_buttons.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  LoginPageState createState() => LoginPageState();
}

class LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _rememberMe = false;

  final Logger _logger =
      Logger(printer: PrettyPrinter(colors: true, printEmojis: true));

  @override
  void initState() {
    super.initState();
    _loadRememberedCredentials();
  }

  Future<void> _loadRememberedCredentials() async {
    final rememberMe = await SharedPrefHelper.getBool(Constants.rememberMe);
    if (!rememberMe || !mounted) return;

    final credentials = await SecureStorage.getRememberedCredentials();
    if (!mounted || credentials == null) return;

    setState(() {
      _rememberMe = true;
      _emailController.text = credentials.email;
      _passwordController.text = credentials.password;
    });
  }

  Future<void> _persistRememberMePreference() async {
    if (_rememberMe) {
      await SecureStorage.saveRememberedCredentials(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      await SharedPrefHelper.setData(Constants.rememberMe, true);
    } else {
      await SecureStorage.clearRememberedCredentials();
      await SharedPrefHelper.setData(Constants.rememberMe, false);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _logger.i('LoginPage dependencies changed');
  }

  void _navigateToMainScreen() {
    _logger.i('Navigating to main screen');
    context.pushNamedAndRemoveUntil(
      Routes.navigationBarView,
      predicate: (route) => false,
    );
  }

  @override
  void dispose() {
    _logger.t('LoginPage disposed');
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _logger.d('Building LoginPage UI');
    return BlocListener<SocialLoginCubit, SocialLoginState>(
      listener: (context, state) {
        if (state is SocialLoginSuccess) {
          _navigateToMainScreen();
        } else if (state is SocialLoginError) {
          _showError(state.message);
        }
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: SafeArea(
          child: BlocConsumer<LoginCubit, LoginState>(
            listener: (context, state) async {
              _logger.d('Login state changed: ${state.runtimeType}');
              if (state is LoginLoading) {
                _logger.i('Login process started');
                setState(() => _isLoading = true);
              } else if (state is LoginSuccess) {
                _logger.i('Login successful');
                await _persistRememberMePreference();
                if (!mounted) return;
                setState(() => _isLoading = false);
                _navigateToMainScreen();
              } else if (state is LoginError) {
                _logger.e('Login failed: ${state.message}');
                setState(() => _isLoading = false);
                _showError(state.message);
              }
            },
            builder: (context, state) {
              return Stack(
                children: [
                  Positioned.fill(
                    child: Image.asset(
                      'assets/onboarding/onboarding_login.webp',
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.center,
                          end: Alignment.bottomCenter,
                          colors: [
                            const Color.fromARGB(160, 0, 0, 0),
                            Colors.black.withValues(alpha: 1),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SafeArea(
                    child: Center(
                      child: SingleChildScrollView(
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Opacity(
                                opacity: 0.5,
                                child: Image.asset(
                                  AppImages.logo,
                                  width: 0.65.sw,
                                  colorBlendMode: BlendMode.plus,
                                ),
                              ),
                              Text(
                                "اغتنم",
                                style: AppTextStyles.white24sbold(context),
                              ),
                              SizedBox(height: 30.h),
                              _buildEmailField(),
                              SizedBox(height: 16.h),
                              _buildPasswordField(),
                              _buildRememberMeRow(),
                              _buildLoginButton(),
                              SizedBox(height: 16.h),
                              const SocialLoginButtons(),
                              SizedBox(height: 16.h),
                              _buildRegisterButton(),
                              SizedBox(height: 90.h),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildRememberMeRow() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InkWell(
            onTap: () => setState(() => _rememberMe = !_rememberMe),
            borderRadius: BorderRadius.circular(8.r),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 2.h),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 15.w,
                    height: 15.w,
                    decoration: BoxDecoration(
                      color: _rememberMe
                          ? Theme.of(context).colorScheme.primary
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(4.r),
                      border: Border.all(
                        color: _rememberMe
                            ? Theme.of(context).colorScheme.primary
                            : Colors.white.withValues(alpha: 0.55),
                        width: 1,
                      ),
                    ),
                    child: _rememberMe
                        ? Icon(
                            Icons.check_rounded,
                            size: 10.sp,
                            color: Colors.white,
                          )
                        : null,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    'تذكرني',
                    style: AppTextStyles.white10s400w(context).copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),
          TextButton(
            onPressed: () => context.pushNamed(Routes.forgotPassword),
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'نسيت كلمة المرور؟',
              style: AppTextStyles.white12s400w(context).copyWith(
                color: Colors.white70,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showError(String message) {
    _logger.w('Showing error snackbar: $message');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Directionality(
            textDirection: TextDirection.rtl, child: Text(message)),
        backgroundColor: Colors.red.shade700,
      ),
    );
  }

  Widget _buildEmailField() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: TextFormField(
        controller: _emailController,
        keyboardType: TextInputType.emailAddress,
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
        style:
            AppTextStyles.white14s400w(context).copyWith(color: Colors.white),
        decoration: InputDecoration(
          hintText: 'أدخل بريدك الإلكتروني',
          hintTextDirection: TextDirection.rtl,
          hintStyle: AppTextStyles.white14s400w(context)
              .copyWith(color: Colors.white54),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
            borderSide:
                BorderSide(color: Theme.of(context).colorScheme.primary),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
            borderSide: const BorderSide(color: Colors.white),
          ),
          filled: true,
          fillColor: Colors.black.withValues(alpha: 0.3),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) return 'البريد الإلكتروني مطلوب';
          final emailRegex = RegExp(
            r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
          );
          return emailRegex.hasMatch(value) ? null : 'بريد إلكتروني غير صالح';
        },
      ),
    );
  }

  Widget _buildPasswordField() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: TextFormField(
        controller: _passwordController,
        obscureText: _obscurePassword,
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
        style:
            AppTextStyles.white14s400w(context).copyWith(color: Colors.white),
        decoration: InputDecoration(
          hintText: 'أدخل كلمة المرور',
          hintTextDirection: TextDirection.rtl,
          hintStyle: AppTextStyles.white14s400w(context)
              .copyWith(color: Colors.white54),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
            borderSide:
                BorderSide(color: Theme.of(context).colorScheme.primary),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
            borderSide: const BorderSide(color: Colors.white),
          ),
          filled: true,
          fillColor: Colors.black.withValues(alpha: 0.3),
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword ? Icons.visibility_off : Icons.visibility,
              color: Colors.white70,
            ),
            onPressed: () =>
                setState(() => _obscurePassword = !_obscurePassword),
          ),
        ),
        validator: (value) =>
            (value?.length ?? 0) < 8 ? '8 أحرف على الأقل' : null,
      ),
    );
  }

  Widget _buildLoginButton() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: SizedBox(
        width: double.infinity,
        height: 50.h,
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Colors.white))
            : ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    context.read<LoginCubit>().loginUser(
                          email: _emailController.text.trim(),
                          password: _passwordController.text,
                        );
                  }
                },
                child: Text(
                  "تسجيل الدخول",
                  style: AppTextStyles.white18sbold(context),
                ),
              ),
      ),
    );
  }

  Widget _buildRegisterButton() {
    return TextButton(
      onPressed: () => context.pushNamed(Routes.signUp),
      child: Text(
        "ليس لديك حساب؟ إنشاء حساب جديد",
        style:
            AppTextStyles.white14s400w(context).copyWith(color: Colors.white),
      ),
    );
  }
}
