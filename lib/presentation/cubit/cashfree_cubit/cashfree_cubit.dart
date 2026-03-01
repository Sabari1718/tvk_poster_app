import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

part 'cashfree_state.dart';

class CashfreeCubit extends Cubit<CashfreeState> {
  CashfreeCubit() : super(CashfreeInitial());
}
