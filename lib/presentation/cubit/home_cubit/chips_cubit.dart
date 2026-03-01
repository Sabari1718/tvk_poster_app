import 'package:flutter_bloc/flutter_bloc.dart';

class ChipsCubit extends Cubit<int?> {
  ChipsCubit() : super(99);

  void select(int? categoryId) => emit(categoryId);
  void clear() => emit(null);
}