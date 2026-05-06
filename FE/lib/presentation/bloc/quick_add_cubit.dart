import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/fixed_schedule.dart';
import '../../domain/usecases/fixed_schedule_usecases.dart';

abstract class QuickAddState {}

class QuickAddInitial extends QuickAddState {}

class QuickAddLoading extends QuickAddState {}

class QuickAddSuccess extends QuickAddState {}

class QuickAddError extends QuickAddState {
  final String message;
  QuickAddError(this.message);
}

class QuickAddCubit extends Cubit<QuickAddState> {
  final AddFixedSchedule addFixedSchedule;

  QuickAddCubit({required this.addFixedSchedule}) : super(QuickAddInitial());

  Future<void> submitSchedule({
    required int categoryId,
    required int dayOfWeek,
    required int startTimeMinutes,
    required int endTimeMinutes,
    String? location,
  }) async {
    emit(QuickAddLoading());
    try {
      final schedule = FixedSchedule(
        categoryId: categoryId,
        dayOfWeek: dayOfWeek,
        startTimeMinutes: startTimeMinutes,
        endTimeMinutes: endTimeMinutes,
        location: location,
      );
      await addFixedSchedule(schedule);
      emit(QuickAddSuccess());
    } catch (e) {
      emit(QuickAddError(e.toString()));
    }
  }
}
