import 'package:bloc/bloc.dart';

part 'refresh_otp_state.dart';

class RefreshOtpCubit extends Cubit<RefreshOtpState> {
  RefreshOtpCubit() : super(RefreshOtpInitial());

  void refreshOtp() {
    emit(RefreshOtpLoading());
  }
}
