import 'package:flutter_bloc/flutter_bloc.dart';

class RegisterFormState {
  final String name;
  final String email;
  final String phone;
  final String password;
  final String role;
  final bool isPolitical;
  final String? categoryId;
  final String? categoryName;

  const RegisterFormState({
    this.name = '',
    this.email = '',
    this.phone = '',
    this.password = '',
    this.role = 'Business',
    this.isPolitical = false,
    this.categoryId,
    this.categoryName,
  });

  RegisterFormState copyWith({
    String? name,
    String? email,
    String? phone,
    String? password,
    String? role,
    bool? isPolitical,
    String? categoryId,
    String? categoryName,
  }) {
    return RegisterFormState(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      password: password ?? this.password,
      role: role ?? this.role,
      isPolitical: isPolitical ?? this.isPolitical,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
    );
  }
}

class RegisterFormCubit extends Cubit<RegisterFormState> {
  RegisterFormCubit() : super(const RegisterFormState());

  void updateName(String v) => emit(state.copyWith(name: v));
  void updateEmail(String v) => emit(state.copyWith(email: v));
  void updatePhone(String v) => emit(state.copyWith(phone: v));
  void updatePassword(String v) => emit(state.copyWith(password: v));

  void selectRole(String role) {
    final bool political = role == 'Political';
    emit(state.copyWith(
      role: role,
      isPolitical: political,
      categoryId: null,
      categoryName: null,
    ));
  }

  void selectCategory(String id, String name) {
    emit(state.copyWith(categoryId: id, categoryName: name));
  }

  void clearCategory() {
  emit(state.copyWith(
    categoryId: '',
    categoryName: '', // or '' if you prefer
  ));
}
}