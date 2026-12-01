import 'package:egtanem_application/features/auth/data/repositories/auth_repository.dart';
import 'package:egtanem_application/features/auth/presentation/manager/registration_cubit/registration_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import 'package:egtanem_application/core/errors/exceptions.dart';

class RegistrationCubit extends Cubit<RegistrationState> {
  RegistrationCubit(this._authRepository) : super(RegistrationInitial());

  final AuthRepository _authRepository;

  void register({
    required String name,
    required String email,
    required String password,
  }) async {
    emit(RegistrationLoading());
    try {
      await _authRepository.register(
          name: name, email: email, password: password);
      emit(RegistrationSuccess());
    } catch (error) {
      // The repository always rethrows AppException (see AuthRepositoryImpl),
      // so check that first. Without this, every failure fell through to the
      // default text below and users were told their account already existed.
      String errorMessage = "تعذر إنشاء الحساب. يرجى المحاولة مرة أخرى.";

      if (error is ValidationException &&
          (error.errors?.isNotEmpty ?? false)) {
        // Show what the backend actually rejected instead of a generic
        // "Validation error".
        errorMessage = error.errors!.values
            .map((value) => value is List ? value.join(' ') : value.toString())
            .join('\n');
      } else if (error is AppException) {
        errorMessage = error.message;
      } else if (error is DioException && error.response != null) {
        final responseData = error.response?.data;

        if (responseData is Map<String, dynamic> &&
            responseData.containsKey('message')) {
          final messageData = responseData['message'];

          if (messageData is List) {
            errorMessage = messageData.join("\n");
          } else if (messageData is String) {
            errorMessage = messageData;
          }
        } else if (error.response?.statusCode == 302) {
          errorMessage = "الحساب مسجل بالفعل. يرجى تسجيل الدخول.";
        } else if (error.response?.statusCode == 400 ||
            error.response?.statusCode == 409) {
          errorMessage = "هذا البريد الإلكتروني مستخدم بالفعل!";
        }
      }

      emit(RegistrationError(errorMessage));
    }
  }
}
